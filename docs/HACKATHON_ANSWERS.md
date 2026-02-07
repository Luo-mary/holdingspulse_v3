# WhyTheyBuy — Hackathon Submission

**Gemini 3 Global Hackathon 2026**

---

## Inspiration

WhyTheyBuy was inspired by a simple gap in modern markets: visibility is high, but understanding is low.

As investing becomes increasingly light-asset and information-driven, more retail investors can observe public disclosures, portfolio changes, and market moves. But the reasoning behind those decisions remains hard to interpret. While professional investors often rely on dedicated research workflows and expensive tooling, most individuals are left with fragmented information and little context. 

This gap between visibility and comprehension motivates our project. WhyTheyBuy aims to **democratize investment understanding**: not by enabling copy-trading, but by turning portfolio changes into an educational, evidence-based reasoning experience that helps users build critical thinking rather than blindly following “smart money”.


---

## What it does

WhyTheyBuy is a reasoning-first application that explains **why** portfolio positions may have changed, rather than predicting what to buy or sell. It leverages **Google Gemini 3** for advanced reasoning, multimodal understanding, and low-latency inference within a constrained explanation workflow. It works by transforming observed portfolio changes into a structured reasoning workflow, grounded in public information and constrained by explicit explanation rules.

**Key capabilities:**

1. Reasoning-first, not chat-first
  Focuses on post-hoc explanations instead of predictions, signals, or investment advice.

2. Multimodal evidence selection & distillation 
  Filters and constrains reasoning to relevant public evidence to reduce noise and hallucinations. Designed to incorporate multiple data modalities when available, such as earnings-call snippets, slides, or charts, to enrich contextual explanations.

3. Research-informed design  
  Adopts a role-based, multi-agent reasoning structure inspired by recent top-tier academic work (e.g., *TradingAgents* by MIT researchers), adapted for explanation and education rather than trading execution.

**WhyTheyBuy** is a cross-platform app (Web + iOS + Android) that:

### 1. Tracks Holdings Changes
Monitors and summarizes portfolio changes of famous investors like Warren Buffett, Cathie Wood (ARK), Renaissance Technologies, and more. Changes are categorized as:
  - **NEW**  New positions initiated
  - **ADDED**  Increased existing positions
  - **REDUCED**  Decreased existing positions
  - **SOLD OUT**  Completely exited positions

### 2. Explains the "Why" (6-PILLAR framework)

Rather than producing a flat summary, WhyTheyBuy generates explanations through a **structured, sequential reasoning process**.

Each explanation is built step by step, where later perspectives must explicitly reference and build upon earlier findings, ensuring internal consistency and reducing hallucination.

The reasoning follows a constrained, role-based workflow:

- **Fundamental foundation**  
  Starts from financial reality: valuation metrics, earnings, margins, balance-sheet strength, and historical comparisons based on public filings and earnings reports.

- **News & sentiment context**  
  Incorporates recent news coverage and market sentiment, explicitly grounding interpretations in cited sources and identified themes.

- **Market context**  
  Analyzes sector performance, peer behavior, and macro conditions, referencing both fundamentals and news sentiment rather than treating them in isolation.

- **Technical observation (non-predictive)**  
  Examines price action, volume, and technical indicators strictly as observational signals, explicitly linked back to fundamentals and news context—never as forward-looking advice.

- **Bull vs. Bear synthesis**  
  Presents balanced arguments on both sides, where each point must trace back to specific findings from prior steps, avoiding one-sided narratives.

- **Risk assessment (descriptive, not prescriptive)**  
  Concludes with a synthesized risk view that aggregates concerns across all perspectives, clearly stating uncertainty and avoiding any recommendation or action guidance.

This layered structure allows users to see **how explanations are formed**, not just the final conclusion—turning portfolio changes into an interpretable learning experience rather than a trading signal.


### 3. Visual Financial Analysis
Uses Gemini 3's vision capabilities to analyze uploaded financial charts, SEC filings, and documents — extracting insights from visual data.

### 4. Transparency Scoring
Every investor gets a transparency score (0-100) based on disclosure frequency, reporting delay, data granularity, and source reliability.
This score is descriptive and informational, not a quality judgment or investment recommendation.

### 5. Personalized Watchlists & Alerts
Users can follow their favorite investors and receive email notifications on holdings changes.

The goal is not to guide actions, but to make complex investment decisions interpretable—shifting users from reaction to understanding.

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

At the AI layer, we implement a sequential multi-agent prompting workflow (six role-based perspectives) to enforce structure, cross-reference consistency, and compliance constraints.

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

Below we summarize key engineering and research-oriented challenges, framed as constraints, trade-offs, and reliability considerations.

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

We built WhyTheyBuy intentionally **within the Google ecosystem**, using Gemini 3 as the core reasoning engine and grounding explanations in public, verifiable sources. Our goal is to reproduce the structure of top-tier institutional research workflows, turning portfolio-change observations into a transparent, evidence-linked reasoning process that helps users learn faster and with more context.

Beyond technical execution, we focused on product value: reducing the time-to-understanding for disclosed holdings changes while keeping explanations compliant, balanced, and explicit about uncertainty.

### Key Achievements

1. **Institutional-Grade Analysis, Democratized** — By leveraging Gemini 3's advanced reasoning capabilities, we replicate the analytical workflows used by top-tier investment agencies and research firms. What traditionally requires teams of analysts, expensive data terminals, and days of research can now be generated in seconds. This dramatically **reduces analysis time and complexity** while providing valuable, evidence-based insights that serve as a credible reference for individual investors and smaller institutions alike.

2. **Full Gemini 3 Multimodal Integration** — We leverage text generation, vision analysis, multi-image comparison, AND enhanced reasoning — demonstrating the full breadth of Gemini 3's capabilities in a production fintech application.

3. **6-Pillar Institutional Reasoning Framework** — Our AI analyzes investments like a professional analyst, covering fundamentals, news & sentiment, market context, technical observation, bull vs. bear synthesis, and risk assessment — mirroring the structured approach used by institutional research teams.

4. **Generic Investor Framework** — Our system supports ANY investor type (ETFs, hedge funds, family offices, pension funds, individuals) through a pluggable adapter architecture, making it scalable across diverse disclosure sources.

5. **Cross-Platform Excellence** — One Flutter codebase powers Web, iOS, and Android with a consistent, premium experience, ensuring accessibility across all devices.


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

### Reference

## Design Inspiration & References

Our multi-agent reasoning workflow is inspired by:
Yijia Xiao, Edward Sun, Di Luo, Wei Wang, “TradingAgents: Multi-Agents LLM Financial Trading Framework”, arXiv:2412.20138.

Our project focuses on *post-hoc, evidence-grounded reasoning* and user education rather than generating trading signals or executing trades.

---

*WhyTheyBuy: Transparently understand investor behavior — don't blindly copy trades.*
