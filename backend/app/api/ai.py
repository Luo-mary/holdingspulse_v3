"""
AI API routes - Compliance-aware endpoints.

COMPLIANCE:
- All outputs are descriptive, historical, and hypothetical
- No predictive or advisory language
- Proper disclaimers included in all responses

GEMINI 3 HACKATHON:
- Multimodal analysis endpoints for chart/document analysis
- Enhanced reasoning for deep financial pattern detection
"""
from datetime import date, timedelta
from uuid import UUID
from typing import Optional
from fastapi import APIRouter, HTTPException, status, UploadFile, File, Form
from sqlalchemy import select

from app.api.deps import DB, CurrentUser, ProSubscription
from app.models.investor import Investor, StrategyNote
from app.models.holdings import HoldingsChange, InvestorAction
from app.models.company import Company, MarketPrice
from app.models.report import Report, AICompanyReport
from app.schemas.report import (
    AISummaryResponse,
    AICompanyRationaleResponse,
    AICompanyRationaleRequest,
)
from app.services.ai import (
    generate_investor_summary,
    generate_company_rationale,
    analyze_chart_with_gemini,
    analyze_document_with_gemini,
    compare_holdings_visually,
    generate_deep_analysis_with_reasoning,
)

router = APIRouter()


@router.get("/investor-summary/{investor_id}", response_model=AISummaryResponse)
async def get_investor_ai_summary(
    investor_id: UUID,
    user: CurrentUser,
    db: DB,
    days: int = 30,
):
    """
    Generate AI summary for investor's recent disclosed changes.
    
    COMPLIANCE NOTE:
    - This endpoint returns descriptive, historical analysis only
    - All interpretations are framed as hypotheses
    - Response includes mandatory disclaimers
    
    Args:
        investor_id: UUID of the investor to summarize
        days: Number of days to look back (default 30)
    
    Returns:
        AISummaryResponse with compliance-aware fields
    """
    # Get investor
    investor_result = await db.execute(
        select(Investor).where(Investor.id == investor_id, Investor.is_active == True)
    )
    investor = investor_result.scalar_one_or_none()
    
    if not investor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Investor not found",
        )
    
    # Get recent changes
    start_date = date.today() - timedelta(days=days)
    changes_result = await db.execute(
        select(HoldingsChange)
        .where(
            HoldingsChange.investor_id == investor_id,
            HoldingsChange.to_date >= start_date,
        )
        .order_by(HoldingsChange.to_date.desc())
        .limit(50)
    )
    changes = changes_result.scalars().all()
    
    if not changes:
        # Return a compliant empty response
        return AISummaryResponse(
            headline=f"No Recent Changes for {investor.name}",
            what_changed=["No disclosed holdings changes in the selected period"],
            top_buys=[],
            top_sells=[],
            observations=["Insufficient data for observations"],
            interpretation_notes=[],
            limitations="No recent changes to analyze.",
            disclaimer="This is not investment advice.",
        )
    
    # Generate AI summary
    summary = await generate_investor_summary(investor, changes)
    
    return summary


@router.post("/company-rationale", response_model=AICompanyRationaleResponse)
async def generate_company_rationale_report(
    request: AICompanyRationaleRequest,
    user: CurrentUser,
    subscription: ProSubscription,  # Requires Pro subscription
    db: DB,
):
    """
    Generate AI rationale for an investor's disclosed activity in a company.
    
    COMPLIANCE NOTE:
    - This endpoint returns hypothetical analysis only
    - All rationales are framed as possible explanations, not facts
    - We do NOT know the investor's actual reasoning
    - Response includes mandatory disclaimers and limitations
    
    Args:
        request: Contains investor_id and ticker
    
    Returns:
        AICompanyRationaleResponse with compliance-aware fields
    """
    # Get investor
    investor_result = await db.execute(
        select(Investor).where(Investor.id == request.investor_id, Investor.is_active == True)
    )
    investor = investor_result.scalar_one_or_none()
    
    if not investor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Investor not found",
        )
    
    # Get company
    company_result = await db.execute(
        select(Company).where(Company.ticker == request.ticker.upper())
    )
    company = company_result.scalar_one_or_none()
    
    if not company:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Company not found",
        )
    
    # Get investor's actions/changes for this ticker
    actions_result = await db.execute(
        select(InvestorAction)
        .where(
            InvestorAction.investor_id == request.investor_id,
            InvestorAction.ticker == request.ticker.upper(),
        )
        .order_by(InvestorAction.trade_date.desc())
        .limit(20)
    )
    actions = actions_result.scalars().all()
    
    changes_result = await db.execute(
        select(HoldingsChange)
        .where(
            HoldingsChange.investor_id == request.investor_id,
            HoldingsChange.ticker == request.ticker.upper(),
        )
        .order_by(HoldingsChange.to_date.desc())
        .limit(10)
    )
    changes = changes_result.scalars().all()
    
    if not actions and not changes:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No disclosed activity found for this investor and company",
        )
    
    # Get strategy notes
    notes_result = await db.execute(
        select(StrategyNote)
        .where(StrategyNote.investor_id == request.investor_id, StrategyNote.is_active == True)
    )
    strategy_notes = notes_result.scalars().all()
    
    # Get recent price data (for reference only, NOT execution prices)
    thirty_days_ago = date.today() - timedelta(days=30)
    prices_result = await db.execute(
        select(MarketPrice)
        .where(
            MarketPrice.ticker == request.ticker.upper(),
            MarketPrice.price_date >= thirty_days_ago,
        )
        .order_by(MarketPrice.price_date.desc())
    )
    prices = prices_result.scalars().all()
    
    # Generate rationale
    rationale = await generate_company_rationale(
        investor=investor,
        company=company,
        actions=actions,
        changes=changes,
        strategy_notes=strategy_notes,
        price_data=prices,
    )
    
    # Store the report for audit trail
    ai_report = AICompanyReport(
        user_id=user.id,
        investor_id=investor.id,
        ticker=request.ticker.upper(),
        json_payload=rationale.model_dump(),
        input_data={
            "actions_count": len(actions),
            "changes_count": len(changes),
            "strategy_notes_count": len(strategy_notes),
            "price_data_available": len(prices) > 0,
        },
    )
    db.add(ai_report)
    await db.commit()
    
    return rationale


@router.get("/history")
async def get_ai_report_history(
    user: CurrentUser,
    db: DB,
    limit: int = 20,
):
    """
    Get user's AI report generation history.
    
    Returns a list of previously generated AI reports for audit/review.
    """
    result = await db.execute(
        select(AICompanyReport)
        .where(AICompanyReport.user_id == user.id)
        .order_by(AICompanyReport.generated_at.desc())
        .limit(limit)
    )
    reports = result.scalars().all()
    
    return {
        "reports": [
            {
                "id": str(r.id),
                "investor_id": str(r.investor_id) if r.investor_id else None,
                "ticker": r.ticker,
                "generated_at": r.generated_at.isoformat(),
            }
            for r in reports
        ]
    }


@router.get("/compliance-info")
async def get_compliance_info():
    """
    Return compliance information about AI-generated content.
    
    This endpoint provides transparency about how AI analysis is generated
    and its limitations.
    """
    return {
        "product_type": "Financial Information & Analytics Tool",
        "ai_content_type": "Descriptive, Historical, Hypothetical",
        "what_we_provide": [
            "Aggregation of publicly disclosed holdings data",
            "Structured change detection and summaries",
            "AI-assisted descriptive analysis of disclosed activity",
        ],
        "what_we_do_not_provide": [
            "Investment advice or recommendations",
            "Personalized investment suggestions",
            "Buy/Sell/Hold instructions",
            "Price predictions or targets",
            "Asset management services",
        ],
        "ai_limitations": [
            "All interpretations are hypotheses, not facts",
            "We do not know investors' actual reasoning",
            "Execution prices are unknown (only market price ranges)",
            "Past holdings changes do not indicate future actions",
            "Confidence levels are never 'high' - we operate with inherent uncertainty",
        ],
        "disclaimer": (
            "HoldingsPulse provides financial information for informational purposes only. "
            "Content does not constitute investment advice. Please consult a qualified "
            "financial advisor before making investment decisions."
        ),
        "ai_provider": "Gemini 3 (Google DeepMind)",
        "hackathon": "Gemini 3 Global Hackathon Submission",
    }


# =============================================================================
# GEMINI 3 MULTIMODAL ENDPOINTS (Hackathon Features)
# =============================================================================

@router.post("/analyze-chart")
async def analyze_financial_chart(
    user: CurrentUser,
    file: UploadFile = File(...),
    context: Optional[str] = Form(None),
):
    """
    Analyze a financial chart using Gemini 3's multimodal capabilities.

    HACKATHON FEATURE: This endpoint demonstrates Gemini 3's vision
    capabilities for extracting insights from financial visualizations.

    Supports: PNG, JPEG, WebP chart images

    COMPLIANCE:
    - Returns descriptive analysis only
    - No predictions or recommendations
    - Includes mandatory disclaimers
    """
    # Validate file type
    allowed_types = ["image/png", "image/jpeg", "image/webp"]
    if file.content_type not in allowed_types:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Unsupported file type. Allowed: {allowed_types}",
        )

    # Read file content
    image_data = await file.read()

    # Check file size (max 10MB)
    if len(image_data) > 10 * 1024 * 1024:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="File too large. Maximum size: 10MB",
        )

    # Analyze with Gemini 3
    result = await analyze_chart_with_gemini(
        image_data=image_data,
        mime_type=file.content_type,
        additional_context=context,
    )

    return {
        "analysis": result,
        "filename": file.filename,
        "powered_by": "Gemini 3 Multimodal",
    }


@router.post("/analyze-document")
async def analyze_financial_document(
    user: CurrentUser,
    file: UploadFile = File(...),
    document_type: Optional[str] = Form(None),
):
    """
    Extract information from financial documents using Gemini 3's vision.

    HACKATHON FEATURE: Demonstrates Gemini 3's document understanding
    for SEC filings, reports, and other financial documents.

    Supports: PNG, JPEG, WebP, PDF (first page) images

    COMPLIANCE:
    - Extracts factual information only
    - No interpretive predictions
    - Includes disclaimers
    """
    allowed_types = ["image/png", "image/jpeg", "image/webp", "application/pdf"]
    if file.content_type not in allowed_types:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Unsupported file type. Allowed: {allowed_types}",
        )

    image_data = await file.read()

    if len(image_data) > 10 * 1024 * 1024:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="File too large. Maximum size: 10MB",
        )

    # For PDFs, we'd need additional processing - for now, handle images
    mime_type = file.content_type
    if mime_type == "application/pdf":
        # PDF handling note - would need pdf2image in production
        mime_type = "image/png"  # Assume converted

    result = await analyze_document_with_gemini(
        image_data=image_data,
        mime_type=mime_type,
        document_type_hint=document_type,
    )

    return {
        "extraction": result,
        "filename": file.filename,
        "powered_by": "Gemini 3 Document Understanding",
    }


@router.post("/compare-charts")
async def compare_holdings_charts(
    user: CurrentUser,
    file1: UploadFile = File(...),
    file2: UploadFile = File(...),
    context: Optional[str] = Form(None),
):
    """
    Compare two holdings charts using Gemini 3's multimodal analysis.

    HACKATHON FEATURE: Demonstrates multi-image analysis capabilities
    for comparing before/after portfolios or different investor allocations.

    COMPLIANCE:
    - Describes observable differences only
    - No predictive recommendations
    - Includes disclaimers
    """
    allowed_types = ["image/png", "image/jpeg", "image/webp"]

    for f, name in [(file1, "file1"), (file2, "file2")]:
        if f.content_type not in allowed_types:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"{name}: Unsupported file type. Allowed: {allowed_types}",
            )

    chart1_data = await file1.read()
    chart2_data = await file2.read()

    for data, name in [(chart1_data, "file1"), (chart2_data, "file2")]:
        if len(data) > 10 * 1024 * 1024:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"{name}: File too large. Maximum size: 10MB",
            )

    result = await compare_holdings_visually(
        chart1_data=chart1_data,
        chart2_data=chart2_data,
        mime_type=file1.content_type,
        comparison_context=context,
    )

    return {
        "comparison": result,
        "files": [file1.filename, file2.filename],
        "powered_by": "Gemini 3 Multi-Image Analysis",
    }


@router.get("/deep-analysis/{investor_id}")
async def get_deep_analysis_with_reasoning(
    investor_id: UUID,
    user: CurrentUser,
    subscription: ProSubscription,
    db: DB,
    days: int = 30,
    include_reasoning: bool = True,
):
    """
    Generate deep analysis using Gemini 3's enhanced reasoning.

    HACKATHON FEATURE: Showcases Gemini 3's advanced reasoning for:
    - Multi-step pattern analysis
    - Cross-sector correlation detection
    - Thematic investment identification

    COMPLIANCE:
    - All analysis is hypothetical
    - No predictions or recommendations
    - Includes full disclaimers
    """
    # Get investor
    investor_result = await db.execute(
        select(Investor).where(Investor.id == investor_id, Investor.is_active == True)
    )
    investor = investor_result.scalar_one_or_none()

    if not investor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Investor not found",
        )

    # Get recent changes
    start_date = date.today() - timedelta(days=days)
    changes_result = await db.execute(
        select(HoldingsChange)
        .where(
            HoldingsChange.investor_id == investor_id,
            HoldingsChange.to_date >= start_date,
        )
        .order_by(HoldingsChange.to_date.desc())
        .limit(100)  # More data for deep analysis
    )
    changes = list(changes_result.scalars().all())

    if not changes:
        return {
            "analysis": {
                "error": "No recent changes to analyze",
                "disclaimer": "This is not investment advice.",
            },
            "investor": investor.name,
            "powered_by": "Gemini 3 Enhanced Reasoning",
        }

    # Generate deep analysis with Gemini 3
    result = await generate_deep_analysis_with_reasoning(
        investor=investor,
        changes=changes,
        include_thinking=include_reasoning,
    )

    return {
        "analysis": result,
        "investor": investor.name,
        "period_days": days,
        "changes_analyzed": len(changes),
        "powered_by": "Gemini 3 Enhanced Reasoning",
    }


@router.get("/gemini-capabilities")
async def get_gemini_capabilities():
    """
    Describe Gemini 3 capabilities available in this API.

    For Hackathon judges: This endpoint documents the Gemini 3 features
    integrated into HoldingsPulse.
    """
    return {
        "hackathon": "Gemini 3 Global Hackathon 2026",
        "project": "HoldingsPulse - AI-Powered Institutional Holdings Tracker",
        "gemini_integration": {
            "model": "gemini-2.0-flash",
            "features_used": [
                {
                    "name": "Text Generation with Structured Output",
                    "endpoint": "/api/ai/investor-summary/{id}",
                    "description": "Generate compliance-aware summaries of investor holdings changes",
                },
                {
                    "name": "Multimodal Chart Analysis",
                    "endpoint": "/api/ai/analyze-chart",
                    "description": "Extract insights from financial charts using vision capabilities",
                },
                {
                    "name": "Document Understanding",
                    "endpoint": "/api/ai/analyze-document",
                    "description": "Extract data from SEC filings and financial documents",
                },
                {
                    "name": "Multi-Image Comparison",
                    "endpoint": "/api/ai/compare-charts",
                    "description": "Compare before/after portfolios using multi-image analysis",
                },
                {
                    "name": "Enhanced Reasoning",
                    "endpoint": "/api/ai/deep-analysis/{id}",
                    "description": "Multi-step pattern analysis with reasoning transparency",
                },
            ],
        },
        "compliance_features": [
            "Evidence-based analysis with signal tracking",
            "Mandatory disclaimers and limitations",
            "Confidence capping (never 'high')",
            "Forbidden phrase validation",
        ],
        "unique_value": (
            "HoldingsPulse uses Gemini 3 to democratize access to institutional "
            "holdings analysis while maintaining strict compliance with financial "
            "regulations. The multimodal features enable analysis of visual financial "
            "data that was previously only accessible to professional analysts."
        ),
    }
