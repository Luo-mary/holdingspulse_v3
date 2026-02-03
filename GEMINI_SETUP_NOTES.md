# Gemini API 设置说明

## 修复内容 (2026-02-03)

### 1. API 调用方式修复

**问题**: 代码使用了不存在的 `genai.Client` API
**解决**: 改用 `google-generativeai==0.8.3` 的正确 API

```python
# 错误的写法 (google-genai 1.x 风格)
client = genai.Client(api_key=api_key)
response = client.models.generate_content(...)

# 正确的写法 (google-generativeai 0.8.x)
genai.configure(api_key=api_key)
model = genai.GenerativeModel(model_name="models/gemini-2.0-flash", ...)
response = model.generate_content(query)
```

### 2. 模型名称修复

**可用模型** (通过 `genai.list_models()` 确认):
- `models/gemini-2.0-flash` ✅ (当前使用)
- `models/gemini-2.5-flash`
- `models/gemini-3-flash-preview`

**注意**: 需要加 `models/` 前缀

### 3. Google Search Grounding 问题

**限制**: Gemini API 不支持同时使用:
- Google Search grounding (`tools="google_search_retrieval"`)
- JSON 输出模式 (`response_mime_type="application/json"`)

**当前方案**: 禁用 Google Search，依赖模型内置知识
**未来优化**: 可以考虑两步法:
1. 第一步: 不用 JSON 模式，用 Search grounding 搜集信息
2. 第二步: 用 JSON 模式生成结构化输出

### 4. API 配额限制

**错误**: `429 Resource exhausted`
**原因**: 免费/测试配额用完
**解决方案**:
- 等待配额恢复 (通常按小时或天重置)
- 升级到付费 API key
- 实现缓存机制减少调用次数

## 文件修改记录

### `backend/app/services/reasoning_demo.py`

修改点：
1. 移除 `from google.generativeai import types`
2. 修复 `call_gemini_6pillar()` 函数使用正确的 API
3. 使用 `models/gemini-2.0-flash` 模型
4. 移除 Google Search grounding (不兼容 JSON 模式)

## 测试验证

```bash
# 1. 列出可用模型
docker compose exec api python -c "
import google.generativeai as genai
import os
genai.configure(api_key=os.getenv('GEMINI_API_KEY'))
for m in genai.list_models():
    if 'generateContent' in m.supported_generation_methods:
        print(m.name)
"

# 2. 测试 API
docker compose exec api python test_company_rationale.py
```

## 预期输出

当 API 配额正常时，应该返回：

```json
{
  "company_overview": "公司简介...",
  "investor_activity_summary": "活动摘要...",
  "possible_rationales": [
    {
      "hypothesis": "[Industry & Competition] 行业分析...",
      "supporting_signals": [...],
      "evidence_ids": ["E1", "E2"],
      "confidence": "low"
    },
    // ... 其他 5 个 pillars
  ],
  "patterns_vs_history": "综合假设...",
  "evidence_panel": {
    "signals_used": [...],
    "unknowns": [...],
    "evidence_completeness": "sufficient",
    "should_auto_expand": false
  },
  "what_is_unknown": "未知事项...",
  "disclaimer": "免责声明..."
}
```

## 前端集成

前端代码已正确配置，会自动渲染 `evidence_panel` 数据:
- 位置: `frontend/lib/features/investors/presentation/pages/investor_detail_page.dart`
- 逻辑: 当 `evidence_panel` 不为 null 时显示 `EvidencePanel` 组件
- 数据来源: `/api/ai/company-rationale` endpoint

一旦后端正常返回 6-pillar 数据，前端会自动显示。

## 下一步优化建议

用户建议的优化方案：
1. **批量处理**: 检索投资者 → 查询 top5 持仓变化
2. **分别调用**: 每个持仓变化单独调用 Gemini (避免上下文过长)
3. **结果整合**: 将多个响应整合成一个 JSON

这样可以：
- 减少单次调用的 token 消耗
- 提高响应质量 (更聚焦的分析)
- 更好地利用 API 配额
