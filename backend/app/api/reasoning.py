from fastapi import APIRouter
from app.schemas.reasoning import ReasoningDemoRequest, ReasoningDemoResponse
from app.services.reasoning_demo import run_reasoning_demo

router = APIRouter(prefix="/api/reasoning", tags=["Reasoning"])


@router.post("/demo", response_model=ReasoningDemoResponse)
def reasoning_demo(req: ReasoningDemoRequest):
    return run_reasoning_demo(query=req.query, context=req.context)
