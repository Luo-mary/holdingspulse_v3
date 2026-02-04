# Implementation: /api/ai/reasoning-demo Endpoint

## 完成总结

### ✅ 已实现的内容

#### 1. 核心函数 `run_reasoning_demo()`
- **文件**: [backend/app/services/reasoning_demo.py](backend/app/services/reasoning_demo.py) 第 360-445 行
- **功能**: 同步 Gemini 3 Flash 推理引擎
- **输入**: investor_name, ticker, company_name, change_type, activity_summary
- **输出**: 符合 AICompanyRationaleResponse 的字典

#### 2. POST 端点 `/api/ai/reasoning-demo`
- **文件**: [backend/app/api/ai.py](backend/app/api/ai.py) 第 620-732 行
- **方法**: POST
- **请求体**: AICompanyRationaleRequest (investor_id + ticker)
- **响应**: AICompanyRationaleResponse (6 柱分析)

#### 3. 代码变更清单
- ✅ reasoning_demo.py: 添加 run_reasoning_demo() 函数
- ✅ ai.py: 添加 imports (json, logging, run_reasoning_demo)
- ✅ ai.py: 添加 logger 实例
- ✅ ai.py: 添加 /reasoning-demo 端点
- ✅ ai.py: 更新 /gemini-capabilities 端点文档

### 📋 6 柱支撑分析结构

```json
{
  "company_overview": "公司简介",
  "industry_competition": "行业竞争态势 (max 80 words)",
  "product_sales": "产品与销售 (max 80 words)",
  "fundamentals": "基本面数据 (max 80 words)",
  "reputation_papers": "研究与声誉 (max 80 words)",
  "technical_analysis": "技术面分析 (max 80 words)",
  "synthesis": "综合假设 (max 100 words)",
  "evidence": [
    {"id": "E1", "url": "https://...", "quote": "evidence quote"}
  ]
}
```

### 🔒 符合性框架

✅ **强制实施**:
- 所有分析作为假设呈现（"可能"而非"确定"）
- 明确列出未知事项
- 包含强制免责声明
- 信心等级不超过 "medium"
- 证据来源追踪

✅ **禁止内容**:
- "你应该买入/卖出"
- 价格预测
- 投资建议
- 个人化推荐

### 🧪 测试方式

```bash
# cURL 示例
curl -X POST http://localhost:8000/api/ai/reasoning-demo \
  -H "Content-Type: application/json" \
  -d '{"investor_id":"investor-uuid","ticker":"AAPL"}'

# 预期状态码: 200
# 预期响应: AICompanyRationaleResponse JSON
```

### ⚙️ 环境配置

必需:
- `GEMINI_API_KEY` 环境变量
- Google Generative AI Python SDK

### 📊 与 /company-rationale 的区别

| 特性 | /company-rationale | /reasoning-demo |
|------|-------------------|-----------------|
| 执行 | 异步 | 同步 |
| 用途 | 生产 | 演示 |
| 数据库 | 必需 | 可选 |
| 备用 | ai.py逻辑 | 仅Gemini |

### 🔍 错误处理

- 503: GEMINI_API_KEY 未配置
- 500: Gemini API 失败或 JSON 解析错误

