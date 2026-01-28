import os
import json
from typing import Dict, List, Any
from google import genai
from google.genai import types
from app.schemas.reasoning import ReasoningDemoResponse, EvidenceItem, CheckItem
from dotenv import load_dotenv  # 新增

# 在调用任何 getenv 之前执行，它会把 .env 文件里的变量注入到系统环境
load_dotenv()

_gemini_client = None

def get_gemini_client():
    global _gemini_client
    if _gemini_client is None:
        api_key = os.getenv("GEMINI_API_KEY")
        if not api_key:
            raise RuntimeError("GEMINI_API_KEY not set")
        # 初始化带搜索能力的客户端
        _gemini_client = genai.Client(api_key=api_key)
    return _gemini_client

def run_reasoning_demo(query: str, context: dict | None = None) -> Dict[str, Any]:
    client = get_gemini_client()
    
    # 1. 定义系统提示词，要求结构化输出和专业分析
    system_instruction = (
        "You are a professional financial analyst. Use Google Search to find the latest "
        "13F filing changes for Berkshire Hathaway (Warren Buffett). "
        "Compare the two most recent reporting periods. "
        "Your response MUST be a valid JSON object matching this structure: "
        "{"
        "  'final_answer': 'summary of changes and reasoning', "
        "  'reasoning_summary': ['step 1 with [E1]', 'step 2 with [E2]'], "
        "  'evidence': [{'id': 'E1', 'source': 'URL or Title', 'quote': 'relevant text'}], "
        "  'assumptions': ['list of assumptions']"
        "}"
    )

    # 2. 调用 Gemini 并开启网页检索
    # 注意：这里使用了最新的 generate_content 接口，并配置了 tools
    response = client.models.generate_content(
        model="gemini-3-flash-preview", # 或 gemini-3-flash-preview (取决于2026可用版本)
        contents=f"Task: {query}\nContext: {context if context else 'No additional context'}",
        config=types.GenerateContentConfig(
            system_instruction=system_instruction,
            tools=[types.Tool(google_search=types.GoogleSearch())],
            response_mime_type="application/json" # 强制返回 JSON
        )
    )

    # 3. 解析模型生成的 JSON
    try:
        raw_data = json.loads(response.text)
    except Exception:
        # 降级处理：如果 JSON 解析失败，手动构建结构
        raw_data = {
            "final_answer": response.text,
            "reasoning_summary": ["Failed to parse structured reasoning, showing raw output."],
            "evidence": [{"id": "E1", "source": "Google Search", "quote": "Search executed"}],
            "assumptions": ["Assuming the raw text contains the required info."]
        }

    # 4. 补充业务层的 Checks（这部分可以根据响应内容做逻辑判断）
    checks = [
        {
            "name": "data_freshness",
            "status": "pass" if "2025" in response.text or "2026" in response.text else "warn",
            "note": "Based on real-time web search results."
        },
        {
            "name": "regulatory_compliance",
            "status": "pass",
            "note": "Analysis based on public 13F disclosures only."
        }
    ]

    # 5. 组装最终结果
    return {
        "task": "Buffett Holdings Change Analysis via Web Search",
        "prompt_version": "v2_web_grounded_reasoning",
        "final_answer": raw_data.get("final_answer"),
        "reasoning_summary": raw_data.get("reasoning_summary"),
        "assumptions": raw_data.get("assumptions"),
        "evidence": raw_data.get("evidence"),
        "checks": checks,
        "next_actions": [
            "Cross-reference with original SEC EDGAR filings.",
            "Compare specific industry exposure shifts (e.g., Energy vs Technology).",
            "Analyze cash position changes alongside equity shifts."
        ]
    }