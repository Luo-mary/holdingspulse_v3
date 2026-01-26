from pydantic import BaseModel, Field
from typing import Any, Dict, List, Optional


class ReasoningDemoRequest(BaseModel):
    query: str = Field(..., description="User query / task")
    context: Optional[Dict[str, Any]] = Field(default=None, description="Optional context payload")
    system_prompt_id: str = Field(default="system_v1", description="Prompt template ID (future use)")
    temperature: float = Field(default=0.2, ge=0.0, le=2.0)


class CheckItem(BaseModel):
    name: str
    status: str  # pass|warn|fail
    note: str


class EvidenceItem(BaseModel):
    source: str  # user_query|context
    quote: str


class ReasoningDemoResponse(BaseModel):
    task: str
    final_answer: str
    reasoning_summary: List[str]
    assumptions: List[str]
    evidence: List[EvidenceItem]
    checks: List[CheckItem]
    next_actions: List[str]
