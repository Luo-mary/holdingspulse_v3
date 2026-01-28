import os
import json
import re
from typing import Dict, List, Any
from google import genai
from google.genai import types
from dotenv import load_dotenv
from app.schemas.reasoning import ReasoningDemoResponse, EvidenceItem, CheckItem

# 加载环境变量
load_dotenv()

_gemini_client = None

def get_gemini_client():
    global _gemini_client
    if _gemini_client is None:
        api_key = os.getenv("GEMINI_API_KEY")
        if not api_key:
            raise RuntimeError("GEMINI_API_KEY not set")
        _gemini_client = genai.Client(api_key=api_key)
    return _gemini_client

def clean_json_text(text: str) -> str:
    """清理 Gemini 可能返回的 Markdown 代码块标记"""
    text = re.sub(r'```json\s*', '', text)
    text = re.sub(r'```', '', text)
    return text.strip()

def run_reasoning_demo(query: str, context: dict | None = None) -> Dict[str, Any]:
    client = get_gemini_client()
    
    # 1. 深度投研系统指令：要求对每个标的进行 6 维度分析
    system_instruction = (
        "You are a Senior Equity Research Analyst. Analyze Berkshire Hathaway's portfolio changes based on the user query. "
        "For EACH relevant stock, provide a 6-pillar analysis: "
        "1) Market Competition, 2) Product/Sales, 3) Fundamentals, 4) Sentiment/Papers, 5) Technicals, 6) Synthesis. "
        "Your response MUST be a valid JSON object with the following structure: "
        "{"
        "  'final_answer': 'Executive summary of the overall portfolio moves', "
        "  'analyses': ["
        "    {"
        "      'ticker': 'STOCK_SYMBOL', "
        "      'market_competition': '...', 'products_sales': '...', 'fundamentals': '...', "
        "      'sentiment': '...', 'technicals': '...', 'synthesis': '...'"
        "    }"
        "  ], "
        "  'reasoning_summary': ['Key macro takeaway 1', 'Key macro takeaway 2'], "
        "  'evidence': [{'id': 'E1', 'source': 'Source Title/URL', 'quote': 'Relevant snippet'}]"
        "}"
    )

    user_input = (
        f"Query: {query}\n\n"
        "Please identify the most significant changes (buys/sells) and search for 2025/2026 data. "
        "Ground each analysis pillar in the search evidence."
    )

    # 2. 调用模型（带搜索工具）
    response = client.models.generate_content(
        model="gemini-3-flash-preview", 
        contents=user_input,
        config=types.GenerateContentConfig(
            system_instruction=system_instruction,
            tools=[types.Tool(google_search=types.GoogleSearch())],
            response_mime_type="application/json",
            max_output_tokens=2500 # 增加 Token 以容纳多标的分析
        )
    )

    # 3. 灵活解析逻辑
    try:
        clean_text = clean_json_text(response.text)
        raw_data = json.loads(clean_text)
        
        # 兼容性处理：如果 Gemini 直接返回了数组 [{}, {}]
        if isinstance(raw_data, list):
            raw_data = {
                "analyses": raw_data,
                "final_answer": f"Completed analysis for {len(raw_data)} stock(s).",
                "reasoning_summary": [item.get('synthesis', 'No synthesis')[:100] for item in raw_data]
            }
        
        # 如果 analyses 存在，我们将详细内容拼接进 final_answer 方便前端展示
        if "analyses" in raw_data and isinstance(raw_data["analyses"], list):
            detailed_report = raw_data.get("final_answer", "") + "\n\n"
            for analysis in raw_data["analyses"]:
                ticker = analysis.get("ticker", "Unknown")
                detailed_report += f"### 📊 Ticker: {ticker}\n"
                detailed_report += f"* **Competition:** {analysis.get('market_competition', 'N/A')}\n"
                detailed_report += f"* **Sales:** {analysis.get('products_sales', 'N/A')}\n"
                detailed_report += f"* **Finance:** {analysis.get('fundamentals', 'N/A')}\n"
                detailed_report += f"* **Sentiment:** {analysis.get('sentiment', 'N/A')}\n"
                detailed_report += f"* **Technical:** {analysis.get('technicals', 'N/A')}\n"
                detailed_report += f"**💡 Verdict:** {analysis.get('synthesis', 'N/A')}\n\n"
            raw_data["final_answer"] = detailed_report

    except Exception as e:
        print(f"Parsing failed: {e}")
        raw_data = {
            "final_answer": f"Partial Data: {response.text[:1000]}...",
            "reasoning_summary": ["Failed to extract structured data."],
            "evidence": [{"id": "ERR", "source": "Parser", "quote": str(e)}]
        }

    # 4. 组装并返回 (严格遵守 ReasoningDemoResponse Schema)
    return {
        "task": "Multi-Stock Investment Reasoning",
        "prompt_version": "v3_multi_ticker",
        "final_answer": raw_data.get("final_answer", "No analysis result"),
        "reasoning_summary": raw_data.get("reasoning_summary", []),
        "assumptions": raw_data.get("assumptions", ["Analysis reflects reported data as of 2026."]),
        "evidence": raw_data.get("evidence", []),
        "checks": [
            {
                "name": "coverage_check",
                "status": "pass" if raw_data.get("analyses") else "warn",
                "note": f"Found {len(raw_data.get('analyses', []))} stock analyses."
            },
            {
                "name": "grounding_check",
                "status": "pass" if raw_data.get("evidence") else "warn",
                "note": "Evidence links are provided via web search."
            }
        ],
        "next_actions": [
            "Review full 13F filing list.",
            "Set price alerts for technical support levels.",
            "Compare results with consensus analyst ratings."
        ]
    }