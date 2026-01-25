"""Reports API routes."""
from datetime import date, datetime
from uuid import UUID
from fastapi import APIRouter, HTTPException, status
from sqlalchemy import select, func

from app.api.deps import DB, CurrentUser
from app.models.report import Report, ReportType
from app.schemas.report import ReportResponse, ReportListResponse

router = APIRouter()


@router.get("", response_model=ReportListResponse)
async def list_reports(
    user: CurrentUser,
    db: DB,
    report_type: ReportType | None = None,
    investor_id: UUID | None = None,
    unread_only: bool = False,
    skip: int = 0,
    limit: int = 20,
):
    """List user's reports."""
    query = select(Report).where(Report.user_id == user.id)
    
    if report_type:
        query = query.where(Report.report_type == report_type)
    
    if investor_id:
        query = query.where(Report.investor_id == investor_id)
    
    if unread_only:
        query = query.where(Report.is_read == False)
    
    # Count total
    count_query = select(func.count()).select_from(query.subquery())
    total = await db.scalar(count_query)
    
    # Get paginated results
    query = query.order_by(Report.created_at.desc()).offset(skip).limit(limit)
    result = await db.execute(query)
    reports = result.scalars().all()
    
    return ReportListResponse(reports=reports, total=total)


@router.get("/unread-count")
async def get_unread_count(user: CurrentUser, db: DB):
    """Get count of unread reports."""
    count = await db.scalar(
        select(func.count())
        .select_from(Report)
        .where(Report.user_id == user.id, Report.is_read == False)
    )
    return {"unread_count": count or 0}


@router.get("/{report_id}", response_model=ReportResponse)
async def get_report(report_id: UUID, user: CurrentUser, db: DB):
    """Get a specific report."""
    result = await db.execute(
        select(Report).where(Report.id == report_id, Report.user_id == user.id)
    )
    report = result.scalar_one_or_none()
    
    if not report:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Report not found",
        )
    
    # Mark as read
    if not report.is_read:
        report.is_read = True
        report.read_at = datetime.utcnow()
        await db.commit()
        await db.refresh(report)
    
    return report


@router.post("/{report_id}/mark-read")
async def mark_report_read(report_id: UUID, user: CurrentUser, db: DB):
    """Mark a report as read."""
    result = await db.execute(
        select(Report).where(Report.id == report_id, Report.user_id == user.id)
    )
    report = result.scalar_one_or_none()
    
    if not report:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Report not found",
        )
    
    report.is_read = True
    report.read_at = datetime.utcnow()
    await db.commit()
    
    return {"message": "Report marked as read"}


@router.post("/mark-all-read")
async def mark_all_reports_read(user: CurrentUser, db: DB):
    """Mark all reports as read."""
    result = await db.execute(
        select(Report).where(Report.user_id == user.id, Report.is_read == False)
    )
    reports = result.scalars().all()
    
    now = datetime.utcnow()
    for report in reports:
        report.is_read = True
        report.read_at = now
    
    await db.commit()
    
    return {"message": f"Marked {len(reports)} reports as read"}


@router.delete("/{report_id}")
async def delete_report(report_id: UUID, user: CurrentUser, db: DB):
    """Delete a report."""
    result = await db.execute(
        select(Report).where(Report.id == report_id, Report.user_id == user.id)
    )
    report = result.scalar_one_or_none()
    
    if not report:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Report not found",
        )
    
    await db.delete(report)
    await db.commit()
    
    return {"message": "Report deleted"}
