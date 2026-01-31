from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field
from typing import Optional, Dict, Any
from app.services.reasoning_demo import run_reasoning_demo

router = APIRouter()

class ReasoningRequest(BaseModel):
    """
    Schema for the institutional reasoning request.
    """
    query: str = Field(
        ..., 
        example="Analyze the latest portfolio changes of Berkshire Hathaway",
        description="The natural language instruction for the investment analysis."
    )
    context: Optional[Dict[str, Any]] = Field(
        default=None, 
        description="Optional metadata or additional context for the reasoning engine."
    )

@router.post("/analyze")
async def analyze_holdings(request_data: ReasoningRequest):
    """
    Institutional Portfolio Analysis Endpoint:
    Returns a structured JSON response containing 6-pillar investment reasoning 
    grounded by real-time search data.
    """
    try:
        # Execute business logic to retrieve the structured analysis
        result = run_reasoning_demo(request_data.query, request_data.context)
        
        # FastAPI automatically serializes the dict into a JSON response
        return result

    except Exception as e:
        # Expose internal errors during the MVP stage for easier debugging
        raise HTTPException(
            status_code=500, 
            detail=f"LLM Reasoning Engine Error: {str(e)}"
        )