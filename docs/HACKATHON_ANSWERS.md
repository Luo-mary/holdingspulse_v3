# WhyTheyBuy — Hackathon Submission

**Gemini 3 Global Hackathon 2026**

---

## Inspiration

The inspiration for WhyTheyBuy came from a fundamental problem in financial markets: **information asymmetry**. While institutional investors and professionals have systematic tools (like Bloomberg terminals costing $20K+/year) to track what prominent investors are buying and selling, retail investors are left in the dark.

大公司有很强的市场调研和分析能力。散户没有。所以散户很难跟上大公司的步伐。我们想让散户也能跟上大公司的步伐。

We asked ourselves: *What if every investor could transparently understand why notable institutions and investors make the decisions they do?* The vision is to **democratize investment understanding** — not to enable copy-trading, but to educate and inform. We wanted to help people develop critical thinking about investment data rather than blindly following the "smart money."

**The most important part of long-term investment is not about timing — it's about going in the right direction.**

---

## What it does

WhyTheyBuy is a platform focused on **education for long-term investment strategy** by reasoning the holding changes of "smart money" using Gemini 3 LLM — which combines deep searching capability, deep reasoning capability, multi-modal analysis, and real-time data processing.

加粗，并且给出例子deep searching capability, deep reasoning capability, multi-modal analysis, and real-time data processing.

**WhyTheyBuy** is a cross-platform app (Web + iOS + Android) that:

### 1. Tracks Holdings Changes
Monitors and summarizes portfolio changes of famous investors like Warren Buffett, Cathie Wood (ARK), Renaissance Technologies, and more. Changes are categorized as:
- **NEW** — New positions initiated
- **ADDED** — Increased existing positions
- **REDUCED** — Decreased existing positions
- **SOLD OUT** — Completely exited positions

### 2. Explains the "Why"
Using Gemini 3's multimodal AI, we analyze holdings changes and provide hypothetical explanations across four dimensions:
- **Fundamental** — Business model, competitive advantages
- **Technical** — Price momentum, support levels
- **Sentiment** — Institutional positioning, analyst views
- **News** — Recent catalysts, market events

给出6 pillar：
查看read me
我们做这个项目是fill market gap

### 3. Visual Financial Analysis
Uses Gemini 3's vision capabilities to analyze uploaded financial charts, SEC filings, and documents — extracting insights from visual data.

### 4. Transparency Scoring
Every investor gets a transparency score (0-100) based on disclosure frequency, reporting delay, data granularity, and source reliability.

### 5. Personalized Watchlists & Alerts
Users can follow their favorite investors and receive email notifications on holdings changes.

---

## How we built it

### Tech Stack

| Layer | Technology |
|-------|------------|
| **Frontend** | Flutter 3.16+ (cross-platform for Web, iOS, Android) |
| **State Management** | Riverpod • go_router • Dio • fl_chart |
| **Backend** | FastAPI (Python 3.11+) |
| **Database** | PostgreSQL 15+ • Redis 7+ (Cache/Queue) • Celery (Tasks) |
| **ORM & Auth** | SQLAlchemy 2.0 • JWT + bcrypt • Stripe (Payments) |
| **AI Core** | Gemini 3 API (primary) |

添加multi-agent 名词

**Gemini 3 Capabilities Used:**
- Structured text generation for compliance-aware summaries
- Multimodal vision for chart/document analysis
- Multi-image comparison for portfolio before/after analysis
- Enhanced reasoning for pattern detection

### Architecture

We built a **pluggable adapter framework** that normalizes data from multiple disclosure sources:

- **ETF Holdings** — Daily CSV from ARK
- **SEC 13F Filings** — Quarterly via EDGAR
- **N-PORT Filings** — Mutual funds
- **Custom Adapters** — Extensible for new sources

**Data Flow:** `Ingestion → Diff Engine → AI Summary Generation → Notification Engine`

---

把这个弄得更加学术一点

## Challenges we ran into

### 1. Compliance-First AI Design
Financial regulations require extreme care. We had to engineer prompts that:
- Never give investment advice
- Use hypothetical language only ("may", "could", "based on disclosed filings")
- Cap confidence levels (never claim "high" confidence)
- Reject forbidden advisory phrases
- Include mandatory disclaimers in every response

### 2. Multi-Source Data Normalization
Different disclosure types (ETF daily vs. 13F quarterly) have vastly different formats, frequencies, and completeness. Building a generic framework that handles all these elegantly was complex.

### 3. Fine-Tuning Reasoning Quality
Gemini 3's reasoning capability is solid, but achieving consistent, high-quality outputs required significant prompt engineering:
- Ensuring hypothetical framing in every response
- Balancing detail with conciseness
- Capping confidence appropriately
- Validating evidence traceability in outputs
- Handling edge cases gracefully

---

## Accomplishments that we're proud of

我只用google的生态
我们完全模仿了top -level 投资机构的工作和分析模式，我们探索AI去模仿顶级机构的研究方式。AI是否能够替代普通投资机构研究者。商业价值。添加数据。缩短了分析时间。


1. **Full Gemini 3 Multimodal Integration** — We leverage text generation, vision analysis, multi-image comparison, AND enhanced reasoning — demonstrating the full breadth of Gemini 3's capabilities.

2. **6-Pillar Institutional Reasoning Framework** — Our AI analyzes investments like a professional analyst, covering industry, product, fundamentals, sentiment, technicals, and synthesis.

3. **Generic Investor Framework** — Our system supports ANY investor type (ETFs, hedge funds, family offices, pension funds, individuals) through a pluggable adapter architecture.

4. **Cross-Platform Excellence** — One Flutter codebase powers Web, iOS, and Android with a consistent, premium experience.

前端和后端都是ready

5. **Production-Ready Backend** — Fully containerized with Docker Compose, complete with Celery workers, background job scheduling, and email notifications.

---

## What we learned

1. **Compliance drives innovation** — Constraints around financial advice forced us to build a more transparent, evidence-based AI system than we originally planned.

2. **Gemini 3's vision capabilities are game-changing** — Being able to analyze SEC filing screenshots and financial charts opens entirely new use cases in fintech.

3. **Transparency builds trust** — Users appreciate knowing *why* data might be limited rather than receiving overconfident predictions.

4. **Multi-modal AI requires careful orchestration** — Combining text, vision, and reasoning capabilities in a single user flow requires thoughtful architecture.

5. **The 6-pillar framework is universally applicable** — Breaking down investment analysis into structured dimensions makes AI outputs more understandable and verifiable.

---

## What's next for WhyTheyBuy

### Near-Term (Months 1-6)
- Push notifications (FCM) for real-time alerts
- Dark mode
- Expanded investor coverage (100+ institutions)

### Medium-Term (Months 7-12)
- Real-time price updates via WebSocket
- Custom alerts (price targets, position size thresholds)
- Social features (share reports, comments)
- Better multi-language support

### Long-Term Vision
- Become the world's leading **investor holdings transparency platform**
- Open API platform for developers
- Community-driven research and discussions
- International market expansion (EU, Asia)

---

*WhyTheyBuy: Transparently understand investor behavior — don't blindly copy trades.*
