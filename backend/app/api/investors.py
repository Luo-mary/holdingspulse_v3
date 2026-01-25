"""
Investors API routes - Generic investor support.

This module supports ANY investor or institution, not limited to ARK or 13F filers.
The system abstracts over different public disclosure mechanisms.
"""
from datetime import date, timedelta
from uuid import UUID
from fastapi import APIRouter, HTTPException, status, Query
from sqlalchemy import select, func
from sqlalchemy.orm import selectinload

from app.api.deps import DB, OptionalUser
from app.models.investor import (
    Investor,
    DisclosureSource,
    StrategyNote,
    InvestorType,
    DisclosureSourceType,
    DataGranularity,
    TransparencyLabel,
    TransparencyScorer,
)
from app.models.holdings import HoldingsSnapshot, HoldingsChange, InvestorAction, HoldingRecord
from app.schemas.investor import (
    InvestorResponse,
    InvestorListResponse,
    InvestorDetailResponse,
    InvestorCardResponse,
    DisclosureSourceResponse,
    DisclosureSourceSummary,
    StrategyNoteResponse,
    InvestorFilterParams,
    TransparencyInfo,
    TransparencyScoreBreakdown,
    TransparencyLabelsResponse,
    TRANSPARENCY_DISCLAIMER,
    get_investor_type_info,
    get_disclosure_type_info,
    get_transparency_label_info,
)
from app.schemas.holdings import (
    HoldingsSnapshotResponse,
    HoldingsChangeResponse,
    InvestorActionResponse,
    HoldingsChangesListResponse,
    InvestorActionsListResponse,
    HoldingRecordResponse,
)
from app.services.disclosure import DisclosureService

router = APIRouter()
disclosure_service = DisclosureService()


# =============================================================================
# INVESTOR LISTING AND SEARCH
# =============================================================================

@router.get("", response_model=InvestorListResponse)
async def list_investors(
    db: DB,
    investor_type: InvestorType | None = None,
    disclosure_type: DisclosureSourceType | None = None,
    update_frequency: DataGranularity | None = None,
    min_confidence: int | None = None,
    featured_only: bool = False,
    search: str | None = None,
    skip: int = 0,
    limit: int = 50,
):
    """
    List all investors with filtering.
    
    Supports filtering by:
    - investor_type: ETF Manager, Hedge Fund, Individual, etc.
    - disclosure_type: ETF Holdings, SEC 13F, etc.
    - update_frequency: Daily, Quarterly, etc.
    - min_confidence: Minimum data confidence score (0-100)
    - featured_only: Only show featured investors
    - search: Search by name
    """
    query = (
        select(Investor)
        .options(selectinload(Investor.disclosure_sources))
        .where(Investor.is_active == True)
    )
    
    if investor_type:
        query = query.where(Investor.investor_type == investor_type)
    
    if update_frequency:
        query = query.where(Investor.expected_update_frequency == update_frequency)
    
    if min_confidence:
        query = query.where(Investor.data_confidence_score >= min_confidence)
    
    if featured_only:
        query = query.where(Investor.is_featured == True)
    
    if search:
        query = query.where(
            Investor.name.ilike(f"%{search}%") | 
            Investor.short_name.ilike(f"%{search}%")
        )
    
    # Filter by disclosure type (requires join)
    if disclosure_type:
        query = query.join(DisclosureSource).where(
            DisclosureSource.source_type == disclosure_type,
            DisclosureSource.is_primary == True,
        )
    
    # Count total
    count_query = select(func.count()).select_from(query.subquery())
    total = await db.scalar(count_query)
    
    # Get paginated results (featured first, then by name)
    query = (
        query
        .order_by(Investor.is_featured.desc(), Investor.name)
        .offset(skip)
        .limit(limit)
    )
    result = await db.execute(query)
    investors = result.scalars().unique().all()
    
    return InvestorListResponse(investors=investors, total=total)


@router.get("/types")
async def get_investor_types():
    """
    Get all supported investor types with descriptions.
    
    Helps users understand what kinds of investors can be monitored.
    """
    return {
        "types": get_investor_type_info(),
        "description": (
            "HoldingsPulse supports monitoring ANY notable investor or institution "
            "with public disclosure mechanisms. This includes but is not limited to "
            "ETF managers, hedge funds, pension funds, and individual investors."
        ),
    }


@router.get("/disclosure-types")
async def get_disclosure_types():
    """
    Get all supported disclosure types with descriptions.
    
    Helps users understand data availability and limitations.
    """
    return {
        "types": get_disclosure_type_info(),
        "description": (
            "Different investors have different disclosure mechanisms. "
            "The frequency, delay, and completeness of data varies by source type."
        ),
    }


@router.get("/transparency-info", response_model=TransparencyLabelsResponse)
async def get_transparency_info():
    """
    Get information about transparency scoring.
    
    IMPORTANT: Transparency reflects disclosure characteristics, NOT performance
    or investment quality. This score should NOT be used to rank investors.
    
    The transparency score (0-100) is computed from four components:
    - Disclosure Frequency (0-25)
    - Reporting Delay (0-25)
    - Data Granularity (0-25)
    - Source Reliability (0-25)
    """
    return TransparencyLabelsResponse(
        labels=get_transparency_label_info(),
    )


@router.get("/featured")
async def get_featured_investors(db: DB, limit: int = 10):
    """
    Get featured investors for homepage display.
    
    Returns a mix of different investor types to showcase diversity.
    """
    result = await db.execute(
        select(Investor)
        .options(selectinload(Investor.disclosure_sources))
        .where(Investor.is_active == True, Investor.is_featured == True)
        .order_by(Investor.name)
        .limit(limit)
    )
    investors = result.scalars().all()
    
    # Build card responses with disclosure summaries
    cards = []
    for investor in investors:
        primary = investor.get_primary_disclosure()
        primary_summary = None
        if primary:
            primary_summary = DisclosureSourceSummary(
                source_type=primary.source_type,
                source_name=primary.source_name,
                data_granularity=primary.data_granularity,
                known_limitations=primary.known_limitations or [],
            )
        
        cards.append(InvestorCardResponse(
            id=investor.id,
            name=investor.name,
            slug=investor.slug,
            short_name=investor.short_name,
            investor_type=investor.investor_type,
            update_frequency=investor.expected_update_frequency,
            data_confidence_score=investor.data_confidence_score,
            primary_disclosure=primary_summary,
            logo_url=investor.logo_url,
            is_featured=investor.is_featured,
            last_change_detected=investor.last_change_detected,
        ))
    
    return {"investors": cards}


# =============================================================================
# INVESTOR DETAILS
# =============================================================================

@router.get("/{investor_id}", response_model=InvestorDetailResponse)
async def get_investor(investor_id: UUID, db: DB):
    """
    Get detailed investor information.
    
    Returns:
    - Full investor profile
    - All disclosure sources with limitations
    - Data confidence indicators
    - Recent statistics
    """
    result = await db.execute(
        select(Investor)
        .options(selectinload(Investor.disclosure_sources))
        .where(Investor.id == investor_id, Investor.is_active == True)
    )
    investor = result.scalar_one_or_none()
    
    if not investor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Investor not found",
        )
    
    # Get additional stats
    snapshot_result = await db.execute(
        select(HoldingsSnapshot)
        .where(HoldingsSnapshot.investor_id == investor_id)
        .order_by(HoldingsSnapshot.snapshot_date.desc())
        .limit(1)
    )
    latest_snapshot = snapshot_result.scalar_one_or_none()
    
    # Changes count in last 30 days
    thirty_days_ago = date.today() - timedelta(days=30)
    changes_count = await db.scalar(
        select(func.count())
        .select_from(HoldingsChange)
        .where(
            HoldingsChange.investor_id == investor_id,
            HoldingsChange.to_date >= thirty_days_ago
        )
    )
    
    # Get primary disclosure info
    primary = investor.get_primary_disclosure()
    primary_disclosure_type = primary.source_type if primary else None
    
    # Build limitations summary
    limitations = []
    for source in investor.disclosure_sources:
        if source.known_limitations:
            limitations.extend(source.known_limitations)
    data_limitations_summary = "; ".join(set(limitations)) if limitations else None
    
    # Build disclosure source responses
    disclosure_responses = [
        DisclosureSourceResponse(
            id=s.id,
            source_type=s.source_type,
            source_name=s.source_name,
            is_primary=s.is_primary,
            data_granularity=s.data_granularity,
            reporting_delay_days=s.reporting_delay_days,
            available_fields=s.available_fields or [],
            known_limitations=s.known_limitations or [],
            is_active=s.is_active,
            last_fetch_at=s.last_fetch_at,
            last_fetch_success=s.last_fetch_success,
        )
        for s in investor.disclosure_sources
    ]
    
    return InvestorDetailResponse(
        id=investor.id,
        name=investor.name,
        slug=investor.slug,
        short_name=investor.short_name,
        description=investor.description,
        investor_type=investor.investor_type,
        expected_update_frequency=investor.expected_update_frequency,
        typical_reporting_delay_days=investor.typical_reporting_delay_days,
        supported_features=investor.supported_features or [],
        supported_alert_frequencies=investor.supported_alert_frequencies or [],
        logo_url=investor.logo_url,
        website_url=investor.website_url,
        aum_billions=investor.aum_billions,
        is_active=investor.is_active,
        is_featured=investor.is_featured,
        last_data_fetch=investor.last_data_fetch,
        last_change_detected=investor.last_change_detected,
        data_confidence_score=investor.data_confidence_score,
        disclosure_sources=disclosure_responses,
        total_holdings=latest_snapshot.total_positions if latest_snapshot else None,
        latest_snapshot_date=str(latest_snapshot.snapshot_date) if latest_snapshot else None,
        changes_count_30d=changes_count or 0,
        primary_disclosure_type=primary_disclosure_type,
        data_limitations_summary=data_limitations_summary,
    )


@router.get("/{investor_id}/disclosure-info")
async def get_investor_disclosure_info(investor_id: UUID, db: DB):
    """
    Get detailed disclosure information for an investor.
    
    Provides transparency about:
    - What disclosure sources are available
    - How often updates are expected
    - What kind of insights can be generated
    - Known limitations of the data
    """
    result = await db.execute(
        select(Investor)
        .options(selectinload(Investor.disclosure_sources))
        .where(Investor.id == investor_id, Investor.is_active == True)
    )
    investor = result.scalar_one_or_none()
    
    if not investor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Investor not found",
        )
    
    return disclosure_service.get_disclosure_summary(investor)


@router.get("/{investor_id}/transparency", response_model=TransparencyInfo)
async def get_investor_transparency(investor_id: UUID, db: DB):
    """
    Get detailed transparency information for an investor.
    
    IMPORTANT DISCLAIMER:
    Transparency reflects disclosure characteristics, NOT performance or quality.
    This score should NOT be used to rank investors or imply investment quality.
    
    Returns:
    - Transparency score (0-100)
    - Label (High/Medium/Low)
    - Explanation of the score
    - Score breakdown by component
    """
    result = await db.execute(
        select(Investor)
        .where(Investor.id == investor_id, Investor.is_active == True)
    )
    investor = result.scalar_one_or_none()
    
    if not investor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Investor not found",
        )
    
    # Compute score breakdown
    frequency_score = TransparencyScorer.FREQUENCY_SCORES.get(
        investor.expected_update_frequency, 5
    )
    delay_score = TransparencyScorer.compute_delay_score(
        investor.typical_reporting_delay_days
    )
    granularity_score = TransparencyScorer.GRANULARITY_LEVEL_SCORES.get(
        investor.data_granularity_level, 15
    )
    reliability_score = TransparencyScorer.RELIABILITY_SCORES.get(
        investor.source_reliability, 15
    )
    
    total_score = investor.transparency_score or (
        frequency_score + delay_score + granularity_score + reliability_score
    )
    label = investor.transparency_label or TransparencyLabel.MEDIUM
    explanation = investor.transparency_explanation or ""
    
    breakdown = TransparencyScoreBreakdown(
        frequency_score=frequency_score,
        delay_score=delay_score,
        granularity_score=granularity_score,
        reliability_score=reliability_score,
        total_score=total_score,
        frequency_explanation=f"Disclosure frequency: {investor.expected_update_frequency.value}",
        delay_explanation=f"Typical reporting delay: {investor.typical_reporting_delay_days or 0} days",
        granularity_explanation=f"Data granularity: {investor.data_granularity_level.value if investor.data_granularity_level else 'position_level'}",
        reliability_explanation=f"Source reliability: {investor.source_reliability.value if investor.source_reliability else 'official_regulatory'}",
    )
    
    return TransparencyInfo(
        score=total_score,
        label=label,
        label_description=TransparencyScorer.get_label_description(label),
        explanation=explanation,
        breakdown=breakdown,
    )


# =============================================================================
# HOLDINGS AND CHANGES
# =============================================================================

@router.get("/{investor_id}/holdings", response_model=HoldingsSnapshotResponse)
async def get_investor_holdings(
    investor_id: UUID,
    db: DB,
    snapshot_date: date | None = None,
):
    """Get investor's current or historical holdings."""
    query = (
        select(HoldingsSnapshot)
        .options(selectinload(HoldingsSnapshot.records))
        .where(HoldingsSnapshot.investor_id == investor_id)
    )
    
    if snapshot_date:
        query = query.where(HoldingsSnapshot.snapshot_date == snapshot_date)
    else:
        query = query.order_by(HoldingsSnapshot.snapshot_date.desc())
    
    query = query.limit(1)
    result = await db.execute(query)
    snapshot = result.scalar_one_or_none()
    
    if not snapshot:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Holdings snapshot not found",
        )
    
    return snapshot


@router.get("/{investor_id}/holdings/dates")
async def get_holdings_dates(investor_id: UUID, db: DB):
    """Get available holdings snapshot dates."""
    result = await db.execute(
        select(HoldingsSnapshot.snapshot_date, HoldingsSnapshot.filing_date)
        .where(HoldingsSnapshot.investor_id == investor_id)
        .order_by(HoldingsSnapshot.snapshot_date.desc())
        .limit(100)
    )
    dates = result.all()
    
    return {
        "dates": [
            {
                "snapshot_date": str(d.snapshot_date),
                "filing_date": str(d.filing_date) if d.filing_date else None,
            }
            for d in dates
        ]
    }


@router.get("/{investor_id}/changes", response_model=HoldingsChangesListResponse)
async def get_investor_changes(
    investor_id: UUID,
    db: DB,
    from_date: date | None = None,
    to_date: date | None = None,
    change_type: str | None = None,
    ticker: str | None = None,
    sector: str | None = None,
    sort_by: str = "to_date",
    sort_order: str = "desc",
    skip: int = 0,
    limit: int = 50,
):
    """Get investor's holdings changes with filtering."""
    query = select(HoldingsChange).where(HoldingsChange.investor_id == investor_id)
    
    if from_date:
        query = query.where(HoldingsChange.to_date >= from_date)
    if to_date:
        query = query.where(HoldingsChange.to_date <= to_date)
    if change_type:
        query = query.where(HoldingsChange.change_type == change_type)
    if ticker:
        query = query.where(HoldingsChange.ticker.ilike(f"%{ticker}%"))
    
    # Count total
    count_query = select(func.count()).select_from(query.subquery())
    total = await db.scalar(count_query)
    
    # Sort
    sort_column = getattr(HoldingsChange, sort_by, HoldingsChange.to_date)
    if sort_order == "desc":
        query = query.order_by(sort_column.desc())
    else:
        query = query.order_by(sort_column.asc())
    
    query = query.offset(skip).limit(limit)
    result = await db.execute(query)
    changes = result.scalars().all()
    
    return HoldingsChangesListResponse(
        changes=changes,
        total=total,
        from_date=from_date,
        to_date=to_date,
    )


@router.get("/{investor_id}/trades", response_model=InvestorActionsListResponse)
async def get_investor_trades(
    investor_id: UUID,
    db: DB,
    from_date: date | None = None,
    to_date: date | None = None,
    action_type: str | None = None,
    ticker: str | None = None,
    fund_name: str | None = None,
    skip: int = 0,
    limit: int = 50,
):
    """
    Get investor's trades (primarily for daily disclosures like ARK).
    
    Note: This endpoint is most useful for investors with daily disclosure.
    For quarterly 13F filers, use /changes instead.
    """
    # Check if investor supports trade history
    investor_result = await db.execute(
        select(Investor).where(Investor.id == investor_id)
    )
    investor = investor_result.scalar_one_or_none()
    
    if investor and "trade_history" not in (investor.supported_features or []):
        # Return empty with note
        return InvestorActionsListResponse(
            actions=[],
            total=0,
            from_date=from_date,
            to_date=to_date,
            note="Trade-level detail not available for this investor's disclosure type.",
        )
    
    query = select(InvestorAction).where(InvestorAction.investor_id == investor_id)
    
    if from_date:
        query = query.where(InvestorAction.trade_date >= from_date)
    if to_date:
        query = query.where(InvestorAction.trade_date <= to_date)
    if action_type:
        query = query.where(InvestorAction.action_type == action_type)
    if ticker:
        query = query.where(InvestorAction.ticker.ilike(f"%{ticker}%"))
    if fund_name:
        query = query.where(InvestorAction.fund_name.ilike(f"%{fund_name}%"))
    
    # Count total
    count_query = select(func.count()).select_from(query.subquery())
    total = await db.scalar(count_query)
    
    query = query.order_by(InvestorAction.trade_date.desc()).offset(skip).limit(limit)
    result = await db.execute(query)
    actions = result.scalars().all()
    
    return InvestorActionsListResponse(
        actions=actions,
        total=total,
        from_date=from_date,
        to_date=to_date,
    )


# =============================================================================
# STRATEGY NOTES AND SUMMARY
# =============================================================================

@router.get("/{investor_id}/strategy-notes", response_model=list[StrategyNoteResponse])
async def get_strategy_notes(investor_id: UUID, db: DB):
    """Get curated strategy notes for an investor."""
    result = await db.execute(
        select(StrategyNote)
        .where(StrategyNote.investor_id == investor_id, StrategyNote.is_active == True)
        .order_by(StrategyNote.source_date.desc())
    )
    return result.scalars().all()


@router.get("/{investor_id}/summary")
async def get_investor_summary(
    investor_id: UUID,
    db: DB,
    days: int = Query(default=30, le=365),
):
    """
    Get summary statistics for an investor.
    
    Adapts to disclosure type - shows appropriate metrics based on data availability.
    """
    # Get investor for context
    investor_result = await db.execute(
        select(Investor)
        .options(selectinload(Investor.disclosure_sources))
        .where(Investor.id == investor_id)
    )
    investor = investor_result.scalar_one_or_none()
    
    if not investor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Investor not found",
        )
    
    start_date = date.today() - timedelta(days=days)
    
    # Get changes stats
    changes_result = await db.execute(
        select(
            HoldingsChange.change_type,
            func.count().label("count"),
        )
        .where(
            HoldingsChange.investor_id == investor_id,
            HoldingsChange.to_date >= start_date,
        )
        .group_by(HoldingsChange.change_type)
    )
    changes_by_type = {str(r.change_type.value): r.count for r in changes_result.all()}
    
    # Get top buys
    top_buys = await db.execute(
        select(HoldingsChange)
        .where(
            HoldingsChange.investor_id == investor_id,
            HoldingsChange.to_date >= start_date,
            HoldingsChange.change_type.in_(["new", "added"]),
        )
        .order_by(HoldingsChange.value_delta.desc().nullslast())
        .limit(5)
    )
    
    # Get top sells
    top_sells = await db.execute(
        select(HoldingsChange)
        .where(
            HoldingsChange.investor_id == investor_id,
            HoldingsChange.to_date >= start_date,
            HoldingsChange.change_type.in_(["reduced", "sold_out"]),
        )
        .order_by(HoldingsChange.value_delta.asc().nullslast())
        .limit(5)
    )
    
    # Get disclosure context
    disclosure_summary = disclosure_service.get_disclosure_summary(investor)
    
    # Get transparency info
    transparency_label = investor.transparency_label.value if investor.transparency_label else "medium"
    transparency_score = investor.transparency_score or 50
    
    return {
        "period_days": days,
        "investor_type": investor.investor_type.value,
        "disclosure_context": disclosure_summary,
        # Transparency info (NOT a performance indicator)
        "transparency": {
            "score": transparency_score,
            "label": transparency_label,
            "disclaimer": TRANSPARENCY_DISCLAIMER,
        },
        "changes_by_type": changes_by_type,
        "top_buys": [HoldingsChangeResponse.model_validate(c) for c in top_buys.scalars().all()],
        "top_sells": [HoldingsChangeResponse.model_validate(c) for c in top_sells.scalars().all()],
        "data_note": (
            f"Data from {disclosure_summary.get('primary_disclosure', 'public disclosure')}. "
            f"Updates typically {disclosure_summary.get('update_frequency', 'periodically')}. "
            f"Transparency: {transparency_label}."
        ),
    }
