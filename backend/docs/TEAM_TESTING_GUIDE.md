# Team Testing Guide - Gemini 6-Pillar Analysis

## 📦 已提交内容

**Branch**: `llm_reasoning_final`  
**Commit**: `22b2e29 - Fix Gemini API integration for 6-pillar reasoning analysis`

### 核心修复
- ✅ Gemini API 调用方式修正
- ✅ 模型名称: `models/gemini-2.0-flash`
- ✅ 移除与 JSON 模式冲突的 Google Search grounding
- ✅ 添加 mock endpoint 用于前端测试
- ✅ 完整的 6-pillar 分析返回

---

## 🚀 团队成员测试步骤

### 1. 拉取最新代码

```bash
git fetch origin
git checkout llm_reasoning_final
git pull origin llm_reasoning_final
```

### 2. 配置环境变量

确保 `backend/.env` 文件包含：

```bash
GEMINI_API_KEY='你的付费API密钥'
```

**重要**: 需要使用付费 Gemini API key，免费配额不足以支持生产测试。

### 3. 启动后端服务

```bash
cd backend
docker compose up -d
```

等待服务启动（约10秒），检查状态：

```bash
docker compose logs api --tail 20
```

确认看到：`INFO: Application startup complete.`

### 4. 测试后端 API

运行测试脚本验证 Gemini 集成：

```bash
docker compose exec api python test_company_rationale.py
```

**预期输出**:
```
Status Code: 200
✓ possible_rationales: 6 items
✓ evidence_panel: present
✓ Pillars count: 6
```

### 5. 测试前端显示

```bash
cd ../frontend
flutter run -d chrome
```

**测试流程**:
1. 登录/注册账号
2. 导航到 **Holdings Changes** 部分
3. 点击任一持仓变化（如 Berkshire Hathaway → OXY）
4. 查看 **Evidence** 卡片背面

**预期显示**:
- ✅ 6个pillar的详细分析
- ✅ Evidence Panel 显示信号来源
- ✅ 未知事项和免责声明
- ✅ 综合假设 (Synthesis)

---

## 🧪 可用的测试数据

数据库中已有的投资者：
- `berkshire-hathaway` (Berkshire Hathaway Inc.)
- `ark-arkk` (ARK Innovation ETF)
- `ark-arkg` (ARK Genomic Revolution ETF)

持仓变化示例：
- OXY (Occidental Petroleum)
- TSLA (Tesla)
- BAC (Bank of America)
- KO (Coca-Cola)

---

## 📊 API 端点

### 生产端点
```
POST /api/ai/company-rationale
Body: {"investor_id": "berkshire-hathaway", "ticker": "OXY"}
```

### Mock 测试端点（无需 Gemini API）
```
POST /api/ai/company-rationale-mock
Body: {"investor_id": "test", "ticker": "AAPL"}
```

Mock 端点返回完整的模拟数据，可用于：
- 前端 UI 测试
- 无 API key 环境测试
- 快速验证数据结构

---

## 🔍 验证清单

### 后端验证
- [ ] Docker 容器正常启动
- [ ] `/api/ai/company-rationale` 返回 200
- [ ] 响应包含 6 个 possible_rationales
- [ ] evidence_panel 不为 null
- [ ] signals_used 数组有内容
- [ ] 无 Gemini API 错误日志

### 前端验证
- [ ] Holdings Changes 页面正常加载
- [ ] 点击 Evidence 可翻转卡片
- [ ] 显示 6-pillar 分析内容
- [ ] Evidence Panel 组件渲染正确
- [ ] 免责声明正确显示

---

## 🐛 常见问题排查

### 问题 1: "429 Resource exhausted"
**原因**: API 配额用完  
**解决**: 使用付费 API key 或等待配额重置

### 问题 2: "404 models/gemini-x not found"
**原因**: 模型名称错误  
**解决**: 确认使用 `models/gemini-2.0-flash`

### 问题 3: "Search Grounding can't be used with JSON mode"
**原因**: 代码未更新  
**解决**: 确认拉取了最新代码（commit 22b2e29）

### 问题 4: Frontend 显示 "AI reasoning unavailable"
**原因**: 后端返回空数据  
**解决**: 
1. 检查后端日志: `docker compose logs api --tail 50`
2. 测试 API: `docker compose exec api python test_company_rationale.py`
3. 验证 GEMINI_API_KEY 配置

---

## 📝 技术说明

### API 限制
- ❌ Google Search grounding 与 JSON 输出模式**不兼容**
- ✅ 模型必须包含 `models/` 前缀
- ✅ 使用 `genai.GenerativeModel` 而非 `genai.Client`

### SDK 版本
- `google-generativeai==0.8.3` (已安装)
- 兼容 `genai.configure()` 和 `GenerativeModel()` API

---

## 📞 遇到问题？

1. 查看 `GEMINI_SETUP_NOTES.md` 详细故障排查
2. 检查 Docker 日志: `docker compose logs api --tail 100`
3. 运行测试脚本: `test_company_rationale.py`
4. 联系团队讨论

---

## 🎯 下一步计划

1. ✅ **当前**: 团队测试验证
2. 🔄 **优化**: 实现批量处理 top5 持仓变化
3. 🚀 **部署**: 生产环境配置

---

**Happy Testing!** 🚀
