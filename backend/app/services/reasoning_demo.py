import os
import json
import re
from typing import Dict, List, Any
from google import genai
from google.genai import types
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

def clean_json_text(text: str) -> str:
    """
    Extracts JSON from Markdown wrappers and attempts to repair 
    truncated structures (missing closing braces/brackets).
    """
    # 1. Try to find the first { and last }
    start_idx = text.find('{')
    if start_idx == -1:
        return text.strip()
    
    # Check if there is a closing brace. If not, we take till the end.
    end_idx = text.rfind('}')
    if end_idx == -1:
        # Truncated case
        cleaned = text[start_idx:]
    else:
        cleaned = text[start_idx : end_idx + 1]

    # 2. Strip Markdown markers
    cleaned = re.sub(r'```json\s*', '', cleaned)
    cleaned = re.sub(r'```', '', cleaned)
    cleaned = cleaned.strip()

    # 3. Structural Repair Logic
    open_braces = cleaned.count('{')
    close_braces = cleaned.count('}')
    open_brackets = cleaned.count('[')
    close_brackets = cleaned.count(']')

    # Close missing structures in reverse order (LIFO)
    if open_brackets > close_brackets:
        cleaned += ']' * (open_brackets - close_brackets)
    if open_braces > close_braces:
        cleaned += '}' * (open_braces - close_braces)
        
    return cleaned

def run_reasoning_demo(query: str, context: dict | None = None) -> Dict[str, Any]:
    api_key = os.getenv("GEMINI_API_KEY")
    if not api_key:
        raise RuntimeError("GEMINI_API_KEY is not set.")
    
    client = genai.Client(api_key=api_key)
    # Initialize response as None to avoid NameError in except block
    response = None 

    system_instruction = (
        "You are an expert Institutional Investment Strategist. Return ONLY a valid JSON object.\n"
        "Identify the TOP 3 position changes and MUST provide a 6-pillar analysis for each.\n"
        "PILLARS: industry_competition, product_sales, fundamentals, reputation_papers, technical_analysis, synthesis.\n\n"
        "CONSTRAINTS:\n"
        "1. Be concise: Max 60 words per pillar.\n"
        # "2. Grounding: You MUST cite evidence using markers like [E1], [E2] and populate the 'evidence' array.\n" # because of context length limit, comment out for test purpose
        # "3. Evidence: Include full URLs and keep 'quote' snippets under 100 characters."
        "2. Your entire response MUST be wrapped in a single root object { ... }"
    )


    try:
        response = client.models.generate_content(
            model="gemini-3-flash-preview", 
            contents=f"Analyze portfolio changes for: {query}",
            config=types.GenerateContentConfig(
                system_instruction=system_instruction,
                tools=[types.Tool(google_search=types.GoogleSearch())],
                response_mime_type="application/json",
                max_output_tokens=6000,
                temperature=0.2
            )
        )

        print("\n--- [DEBUG] RAW LLM OUTPUT ---")
        print(response.text)
        
        cleaned_json = clean_json_text(response.text)
        raw_data_tmp = json.loads(cleaned_json)

        # --- Adaptive Parsing Logic ---
        # If Gemini returns an array [...] instead of an object {...}
        if isinstance(raw_data_tmp, list):
            raw_data = {
                "institution_name": "Detected Entity",
                "reporting_periods": "Latest Filings",
                "analyses": raw_data_tmp,
                "evidence": []
            }
        else:
            raw_data = raw_data_tmp

        # Ensure evidence is aggregated if nested inside analyses
        if not raw_data.get("evidence") and raw_data.get("analyses"):
            for item in raw_data["analyses"]:
                if "evidence" in item:
                    raw_data.setdefault("evidence", []).extend(item["evidence"])

        # Build final_answer for easier preview
        stock_analyses = raw_data.get("analyses", [])
        report = f"## Analysis Report: {raw_data.get('institution_name')}\n\n"
        
        for stock in stock_analyses:
            ticker = stock.get('ticker', 'N/A')
            # Handle nested or flat analysis structure
            detail = stock.get('analysis', stock) 
            report += f"### {ticker} ({stock.get('change_target', 'Change')})\n"
            report += f"- **Competition**: {detail.get('industry_competition')}\n"
            report += f"- **Fundamentals**: {detail.get('fundamentals')}\n"
            report += f"- **Synthesis**: {detail.get('synthesis')}\n\n---\n"

        raw_data["final_answer"] = report

    except Exception as e:
        error_msg = str(e)
        # Safely capture raw text if response exists
        raw_output = response.text if response else "No response generated"
        print(f"❌ Error: {error_msg}")
        
        raw_data = {
            "error": "PARSING_OR_TIMEOUT_ERROR",
            "details": error_msg,
            "final_answer": f"System Error: {error_msg}. Check console for details.",
            "analyses": [],
            "evidence": [],
            "raw_debug": raw_output[:500] 
        }

    return {
        "task": "Institutional Portfolio Analysis",
        "prompt_version": "v7_adaptive_json",
        "institution_name": raw_data.get("institution_name", "N/A"),
        "reporting_periods": raw_data.get("reporting_periods", "N/A"),
        "analyses": raw_data.get("analyses", []),
        "final_answer": raw_data.get("final_answer", ""),
        "evidence": raw_data.get("evidence", []),
        "checks": [{"name": "json_integrity", "status": "pass" if "error" not in raw_data else "fail", "note": str(e) if "error" in raw_data else "OK"}],
        "next_actions": ["Review source data"]
    }
    """
    Runs the multi-pillar institutional reasoning engine.
    Uses Gemini-3-Flash with Google Search grounding.
    """
    api_key = os.getenv("GEMINI_API_KEY")
    if not api_key:
        raise RuntimeError("GEMINI_API_KEY is not set in environment variables.")
    
    client = genai.Client(api_key=api_key)
    
    # System Instruction for strict output control
    system_instruction = (
        "You are an expert Institutional Investment Strategist. Return ONLY a valid JSON object.\n"
        "Identify the TOP 3 position changes and provide a 6-pillar analysis for each.\n"
        "PILLARS: industry_competition, product_sales, fundamentals, reputation_papers, technical_analysis, synthesis.\n\n"
        "CONSTRAINTS:\n"
        "1. Be concise: Max 60 words per pillar.\n"
        "2. Grounding: You MUST cite evidence using markers like [E1], [E2] and populate the 'evidence' array.\n"
        "3. Language: Content must be in Chinese, but JSON keys must be in English.\n"
        "4. Evidence: Include full URLs and keep 'quote' snippets under 100 characters."
        "5. Your entire response MUST be wrapped in a single root object { ... }"
    )

    try:
        cleaned_json = clean_json_text(response.text)
        raw_data_tmp = json.loads(cleaned_json)

        # --- 核心修复：兼容列表格式 ---
        if isinstance(raw_data_tmp, list):
            # 如果 Gemini 调皮直接给了一个数组，我们手动把它包装进标准字典
            raw_data = {
                "institution_name": "Berkshire Hathaway (Detected)",
                "reporting_periods": "Latest 13F Filings",
                "analyses": raw_data_tmp,
                "evidence": [] # 从数组中提取所有 evidence
            }
            # 汇总所有的 evidence 方便前端展示
            for item in raw_data_tmp:
                if "evidence" in item:
                    raw_data["evidence"].extend(item["evidence"])
        else:
            raw_data = raw_data_tmp

        # --- 现有的 For Loop 逻辑 ---
        stock_analyses = raw_data.get("analyses", [])
        detailed_report = f"## 机构分析报告: {raw_data.get('institution_name')}\n\n"
        
        for stock in stock_analyses:
            # 兼容 Gemini 可能使用的不同 Key 名 (action 或 change_target)
            ticker = stock.get('ticker', 'N/A')
            action = stock.get('action') or stock.get('change_target') or "持仓变动"
            
            # 提取内部的 analysis 对象 (兼容你 DEBUG 日志中的嵌套结构)
            inner_analysis = stock.get('analysis', stock) 
            
            detailed_report += f"### 🔍 {ticker} ({action})\n"
            detailed_report += f"- **行业竞争**: {inner_analysis.get('industry_competition')}\n"
            detailed_report += f"- **产品销售**: {inner_analysis.get('product_sales')}\n"
            detailed_report += f"- **财务基本面**: {inner_analysis.get('fundamentals')}\n"
            detailed_report += f"- **风评/研究**: {inner_analysis.get('reputation_papers')}\n"
            detailed_report += f"- **技术分析**: {inner_analysis.get('technical_analysis')}\n"
            detailed_report += f"- **逻辑总结**: *{inner_analysis.get('synthesis')}*\n\n"
            detailed_report += "---\n"

        raw_data["final_answer"] = detailed_report

    except Exception as e:
        print(f"❌ Critical Error in run_reasoning_demo: {str(e)}")
        # Comprehensive fallback to satisfy Pydantic schemas
        raw_data = {
            "error": "PROCESSING_OR_PARSING_FAILED",
            "details": str(e),
            "institution_name": "Error Recovery",
            "reporting_periods": "N/A",
            "analyses": [],
            "final_answer": f"Analysis failed. Error: {str(e)}. Check console for raw output.",
            "evidence": [],
            "checks": [{"name": "json_integrity", "status": "fail", "note": str(e)}]
        }

    # Final enforcement of the schema
    return {
        "task": "Institutional Portfolio Analysis",
        "prompt_version": "v6_stable_json",
        "institution_name": raw_data.get("institution_name", "N/A"),
        "reporting_periods": raw_data.get("reporting_periods", "N/A"),
        "analyses": raw_data.get("analyses", []),
        "final_answer": raw_data.get("final_answer", ""),
        "evidence": raw_data.get("evidence", []),
        "checks": raw_data.get("checks", [{"name": "json_integrity", "status": "pass", "note": "Successfully parsed"}]),
        "next_actions": ["Verify data against original SEC 13F filings"]
    }