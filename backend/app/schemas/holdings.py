"""Holdings schemas."""
from datetime import datetime, date
from decimal import Decimal
from uuid import UUID
from pydantic import BaseModel

from app.models.holdings import ChangeType, ActionType


class HoldingRecordResponse(BaseModel):
    """Individual holding record response."""
    id: UUID
    ticker: str
    company_name: str | None
    cusip: str | None
    shares: Decimal | None
    market_value: Decimal | None
    weight_percent: Decimal | None
    share_price: Decimal | None
    
    class Config:
        from_attributes = True


class SectorAllocationResponse(BaseModel):
    """Sector allocation breakdown."""
    sector: str
    weight_percent: float
    num_positions: int


class HoldingsChangeResponse(BaseModel):
    """Holdings change response."""
    id: UUID
    investor_id: UUID
    ticker: str
    company_name: str | None
    change_type: ChangeType
    from_date: date
    to_date: date
    shares_before: Decimal | None
    shares_after: Decimal | None
    shares_delta: Decimal | None
    shares_delta_percent: Decimal | None
    weight_before: Decimal | None
    weight_after: Decimal | None
    weight_delta: Decimal | None
    value_before: Decimal | None
    value_after: Decimal | None
    value_delta: Decimal | None
    price_range_low: Decimal | None
    price_range_high: Decimal | None
    
    class Config:
        from_attributes = True


class HoldingsSnapshotResponse(BaseModel):
    """Holdings snapshot response."""
    id: UUID
    investor_id: UUID
    snapshot_date: date
    filing_date: date | None
    period_end_date: date | None
    total_positions: int
    total_value: Decimal | None
    records: list[HoldingRecordResponse] | None = None
    sector_allocation: list[SectorAllocationResponse] | None = None
    top_changes: list[HoldingsChangeResponse] | None = None
    
    class Config:
        from_attributes = True


class InvestorActionResponse(BaseModel):
    """Investor action/trade response."""
    id: UUID
    investor_id: UUID
    action_type: ActionType
    ticker: str
    company_name: str | None
    trade_date: date
    shares: Decimal | None
    estimated_value: Decimal | None
    weight_percent: Decimal | None
    price_range_low: Decimal | None
    price_range_high: Decimal | None
    fund_name: str | None
    
    class Config:
        from_attributes = True


class HoldingsChangesListResponse(BaseModel):
    """Holdings changes list response."""
    changes: list[HoldingsChangeResponse]
    total: int
    from_date: date | None
    to_date: date | None


class InvestorActionsListResponse(BaseModel):
    """Investor actions list response."""
    actions: list[InvestorActionResponse]
    total: int
    from_date: date | None
    to_date: date | None
    # Note for 13F filers - trade data not available
    note: str | None = None