from typing import Any, Dict, Optional
from app.schemas.reasoning import ReasoningDemoResponse, EvidenceItem, CheckItem


def run_reasoning_demo(query: str, context: Optional[Dict[str, Any]] = None) -> ReasoningDemoResponse:
    context = context or {}

    return ReasoningDemoResponse(
        task="reasoning_demo",
        final_answer=(
            "这是一个可展示的推理输出示例（mock）。下一步我们会把它替换成真实 LLM 调用，"
            "并且让输出严格 JSON 化，方便前端直接渲染。"
        ),
        reasoning_summary=[
            "识别用户目标：需要一个可迭代的 reasoning/prompt 调试接口。",
            "选择最小依赖路径：不依赖 DB/Celery，先确保 API 形态稳定。",
            "定义稳定的输出 schema，避免前端/评委看到随机格式。",
            "将 query 与 context 分离，方便做 evidence 引用与审计。",
            "预留 system_prompt_id / temperature，后续接 LLM 时无需改接口协议。"
        ],
        assumptions=[
            "当前阶段以 demo 为主，暂不需要数据库写入。",
            "reasoning 以可公开的推理摘要呈现，不输出私密链路思维。"
        ],
        evidence=[
            EvidenceItem(source="user_query", quote=query[:180]),
            EvidenceItem(source="context", quote=str(list(context.keys()))[:180] if context else "context is empty")
        ],
        checks=[
            CheckItem(name="schema_stability", status="pass", note="Response conforms to fixed schema."),
            CheckItem(name="dependency_minimal", status="pass", note="No DB/Celery dependency."),
            CheckItem(name="hallucination_risk", status="warn", note="Mock output; not calling external sources yet.")
        ],
        next_actions=[
            "接入真实 LLM 调用（OpenAI/Vertex/Gemini），并加入超时/重试。",
            "把 system prompt 放入 prompts/ 目录，支持热更新与版本管理。",
            "加入 runs.jsonl 日志，便于对比不同 prompt 版本效果。"
        ],
    )
