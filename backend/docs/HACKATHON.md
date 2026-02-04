# Gemini 3 Hackathon Submission

## Project: HoldingsPulse

**AI-Powered Institutional Holdings Tracker**

---

## Gemini Integration Description (~200 words)

HoldingsPulse leverages **Gemini 3's multimodal and enhanced reasoning capabilities** to democratize institutional investment analysis.

**Core Gemini 3 Features Used:**

1. **Structured Text Generation**: Gemini 3 powers our compliance-aware AI summaries, generating evidence-based analysis of investor holdings changes with strict adherence to financial regulations. The model produces structured JSON responses with mandatory disclaimers and confidence tracking.

2. **Multimodal Vision Analysis**: We use Gemini 3's vision capabilities to analyze financial charts and SEC filing documents. Users can upload portfolio allocation charts, price graphs, or 13F filing screenshots, and Gemini 3 extracts key observations, patterns, and data points—making visual financial data accessible to retail investors.

3. **Multi-Image Comparison**: Gemini 3's ability to process multiple images simultaneously enables our portfolio comparison feature, where users can compare before/after holdings or different investor allocations side-by-side.

4. **Enhanced Reasoning**: For deep analysis, we leverage Gemini 3's reasoning capabilities to perform multi-step pattern detection, identifying thematic connections across holdings, sector concentration trends, and cross-position correlations.

Gemini 3 is central to every AI feature, transforming raw disclosure data into actionable insights while maintaining strict compliance with financial information regulations.

---

## Submission Checklist

- [x] Text description of Gemini integration (~200 words above)
- [ ] Public project link / AI Studio demo
- [ ] Public code repository URL
- [ ] ~3-minute demonstration video

## Project Links

- **Repository**: [Add GitHub URL]
- **Live Demo**: [Add demo URL]
- **Video**: [Add YouTube/Vimeo URL]

---

## Quick Start

### Prerequisites
- Python 3.11+
- Flutter 3.16+
- PostgreSQL 15+
- Redis 7+
- Gemini API Key

### Backend Setup

```bash
cd backend

# Create virtual environment
python -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Configure environment
cp .env.example .env
# Edit .env and add your GEMINI_API_KEY

# Start server
uvicorn app.main:app --reload --port 8000
```

### Frontend Setup

```bash
cd frontend
flutter pub get
flutter run -d chrome
```

### Environment Variables

```env
# Required for Gemini 3 features
GEMINI_API_KEY=your_gemini_api_key_here

# Optional fallbacks
OPENAI_API_KEY=optional
ANTHROPIC_API_KEY=optional
```

---

## Gemini 3 API Endpoints

| Endpoint | Feature | Description |
|----------|---------|-------------|
| `GET /api/ai/investor-summary/{id}` | Text Generation | AI-powered holdings summary |
| `POST /api/ai/analyze-chart` | Multimodal Vision | Analyze financial charts |
| `POST /api/ai/analyze-document` | Document Understanding | Extract data from filings |
| `POST /api/ai/compare-charts` | Multi-Image Analysis | Compare portfolio visualizations |
| `GET /api/ai/deep-analysis/{id}` | Enhanced Reasoning | Multi-step pattern analysis |
| `GET /api/ai/gemini-capabilities` | Documentation | List Gemini features used |

---

## Judging Criteria Alignment

### Technical Execution (40%)
- Full Gemini 3 API integration with text, vision, and reasoning features
- Production-ready FastAPI backend with async operations
- Cross-platform Flutter frontend (Web + iOS + Android)
- Evidence-tracking AI system ensuring output verifiability

### Innovation/Wow Factor (30%)
- **Multimodal financial analysis**: First-of-its-kind visual SEC filing analysis
- **Compliance-first AI**: Built-in regulatory safeguards
- **Evidence transparency**: Every AI insight traceable to source data
- **Democratization**: Institutional-grade analysis for retail investors

### Potential Impact (20%)
- Addresses information asymmetry in financial markets
- Makes complex disclosure data accessible to everyone
- Reduces barrier to understanding institutional investment activity
- Promotes financial literacy through AI-assisted explanation

### Presentation/Demo (10%)
- Clean, professional UI with dark theme
- Clear problem statement and solution demonstration
- Comprehensive API documentation
- Well-structured codebase

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    HoldingsPulse                            │
├─────────────────────────────────────────────────────────────┤
│  Flutter App (Web/iOS/Android)                              │
│  ├── Dashboard with real-time updates                       │
│  ├── Investor detail pages with AI summaries                │
│  └── Chart upload for visual analysis                       │
├─────────────────────────────────────────────────────────────┤
│  FastAPI Backend                                            │
│  ├── /api/ai/* - Gemini 3 powered endpoints                │
│  ├── /api/investors/* - Holdings data                       │
│  └── /api/companies/* - Company profiles                    │
├─────────────────────────────────────────────────────────────┤
│  Gemini 3 AI Layer                                         │
│  ├── Text Generation (structured summaries)                 │
│  ├── Vision Analysis (charts, documents)                    │
│  ├── Multi-Image Comparison                                 │
│  └── Enhanced Reasoning (pattern detection)                 │
├─────────────────────────────────────────────────────────────┤
│  Data Layer                                                 │
│  ├── PostgreSQL (holdings, users, reports)                  │
│  ├── Redis (caching, real-time)                            │
│  └── External APIs (SEC EDGAR, market data)                 │
└─────────────────────────────────────────────────────────────┘
```

---

## Compliance & Safety

HoldingsPulse is built with compliance at its core:

- **No Investment Advice**: All outputs clearly state they are informational only
- **Evidence-Based**: AI responses must reference provided signals
- **Confidence Capping**: Never claims "high" confidence
- **Forbidden Phrases**: Auto-rejects advisory language
- **Mandatory Disclaimers**: Every response includes legal disclaimers

---

## License

MIT License - See LICENSE file for details.

---

## Contact

Built for the Gemini 3 Global Hackathon 2026

Team: [Your Team Name]
