# Testing /api/ai/reasoning-demo Endpoint

## Overview
The `/api/ai/reasoning-demo` endpoint has been implemented to provide synchronous 6-pillar reasoning analysis using Gemini 3's capabilities.

## Implementation Details

### 1. Core Function: `run_reasoning_demo()` in `reasoning_demo.py`

**Location**: [backend/app/services/reasoning_demo.py](backend/app/services/reasoning_demo.py#L360)

**Function Signature**:
```python
def run_reasoning_demo(
    investor_name: str,
    ticker: str,
    company_name: str,
    change_type: str,
    activity_summary: str,
) -> dict:
```

**Key Features**:
- Synchronous (blocking) execution - suitable for demos and testing
- Uses Gemini 3 Flash with Google Search grounding
- Returns 6-pillar analysis JSON structure
- Includes compliance disclaimers and limitations
- Maps output to AICompanyRationaleResponse format

**6 Pillars Analyzed**:
1. `industry_competition` - Industry landscape and competitive positioning
2. `product_sales` - Product pipeline, revenue drivers, sales trends
3. `fundamentals` - Key financial metrics (P/E, revenue growth, margins)
4. `reputation_papers` - Recent analyst coverage and market sentiment
5. `technical_analysis` - Recent price action and volume trends
6. `synthesis` - Overall hypothesis for the investor's action

### 2. API Endpoint: `/api/ai/reasoning-demo` in `ai.py`

**Location**: [backend/app/api/ai.py](backend/app/api/ai.py#L620)

**Endpoint Details**:
- **Method**: POST
- **Route**: `/api/ai/reasoning-demo`
- **Request Body**: `AICompanyRationaleRequest`
  - `investor_id`: UUID or slug of the investor
  - `ticker`: Stock ticker symbol
- **Response**: `dict` (compatible with `AICompanyRationaleResponse`)

**Features**:
- Async endpoint that calls sync `run_reasoning_demo()` function
- Attempts to load real data from database if available
- Falls back to demo mode if database lookup fails
- Comprehensive error handling with appropriate HTTP status codes
- Includes logging for debugging

**Error Handling**:
- `503 SERVICE_UNAVAILABLE`: GEMINI_API_KEY not configured
- `500 INTERNAL_SERVER_ERROR`: Reasoning engine failure or JSON parsing error

### 3. Changes Made

#### File: `backend/app/services/reasoning_demo.py`
- Added `run_reasoning_demo()` function (lines 360-445)
- Implements synchronous Gemini 3 API call
- Handles JSON cleaning and response normalization
- Maps to compliant response format

#### File: `backend/app/api/ai.py`
- Added import: `run_reasoning_demo` from services
- Added import: `json`, `logging` modules
- Added logger instance
- Added POST endpoint `/api/ai/reasoning-demo` (lines 620-732)
- Updated `/api/ai/gemini-capabilities` to document new endpoint

## Testing Instructions

### 1. Prerequisites
- GEMINI_API_KEY environment variable must be set
- Backend server must be running

### 2. Basic Test Call
```bash
curl -X POST http://localhost:8000/api/ai/reasoning-demo \
  -H "Content-Type: application/json" \
  -d '{
    "investor_id": "some-investor-uuid-or-slug",
    "ticker": "AAPL"
  }'
```

### 3. Expected Response Format
```json
{
  "company_overview": "...",
  "investor_activity_summary": "...",
  "possible_rationales": [
    {
      "hypothesis": "[Industry & Competition] ...",
      "supporting_signals": ["..."],
      "evidence_ids": ["E1", "E2"],
      "confidence": "low"
    }
  ],
  "patterns_vs_history": "...",
  "evidence_panel": {
    "signals_used": [...],
    "unknowns": [...],
    "evidence_completeness": "sufficient|limited",
    "should_auto_expand": false
  },
  "what_is_unknown": "...",
  "disclaimer": "..."
}
```

## Compliance Notes

The endpoint ensures:
- ✅ All analysis is framed as **hypothetical**
- ✅ No investment advice or recommendations
- ✅ Evidence-based reasoning with signal tracking
- ✅ Mandatory disclaimers and limitations included
- ✅ Unknowns explicitly listed (execution prices, investor reasoning, future intentions)
- ✅ Standard compliance unknowns injected

## Production Considerations

- This endpoint provides **synchronous** execution - suitable for demos but consider async version (`/company-rationale`) for production
- Error handling is comprehensive with detailed logging
- Database lookup failures gracefully degrade to demo mode
- Timeout considerations: Gemini API calls may take several seconds

## Differences from `/api/ai/company-rationale`

| Feature | `/company-rationale` | `/reasoning-demo` |
|---------|-------------------|-------------------|
| Execution | Async (non-blocking) | Sync (blocking) |
| Use Case | Production | Demo/Testing |
| DB Lookup | Required | Optional |
| Response Time | Variable | Longer (blocks) |
| Error Handling | Fallback to ai.py logic | Gemini only |

