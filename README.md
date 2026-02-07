# WhyTheyBuy

<p align="center">
  <img src="docs/logo.png" alt="WhyTheyBuy Logo" width="120" />
</p>

<p align="center">
  <strong>Understand Why Top Investors Make Their Moves</strong>
</p>

<p align="center">
  <a href="https://deepmind.google/technologies/gemini/"><img src="https://img.shields.io/badge/Powered%20by-Gemini%203-4285F4?style=flat&logo=google&logoColor=white" alt="Gemini 3"></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.16+-02569B?style=flat&logo=flutter&logoColor=white" alt="Flutter"></a>
  <a href="https://fastapi.tiangolo.com"><img src="https://img.shields.io/badge/FastAPI-0.109+-009688?style=flat&logo=fastapi&logoColor=white" alt="FastAPI"></a>
  <a href="https://www.postgresql.org/"><img src="https://img.shields.io/badge/PostgreSQL-15+-336791?style=flat&logo=postgresql&logoColor=white" alt="PostgreSQL"></a>
</p>

<p align="center">
  <a href="#features">Features</a> •
  <a href="#quick-start">Quick Start</a> •
  <a href="#architecture">Architecture</a> •
  <a href="#api-documentation">API Docs</a> •
  <a href="#deployment">Deployment</a>
</p>

---

**WhyTheyBuy** is a cross-platform application that tracks institutional investor holdings and provides AI-powered analysis explaining *why* top investors buy, sell, or hold specific positions. Built with Flutter (Web + iOS + Android) and FastAPI, powered by **Gemini 3's multimodal AI capabilities**.

## Features

### Core Capabilities

| Feature | Description |
|---------|-------------|
| **Investor Tracking** | Monitor ANY investor type: ETF managers, hedge funds, individuals, pension funds |
| **Holdings Changes** | Automatic detection of NEW, ADDED, REDUCED, and SOLD_OUT positions |
| **6-Pillar AI Reasoning** | Deep analysis across Fundamental, News, Market, Technical, Bull vs Bear, and Risk perspectives |
| **Multi-Agent Analysis** | Sequential AI agents build on each other's insights for comprehensive understanding |
| **Real-Time Data** | Daily ETF holdings, quarterly 13F filings, market prices |
| **Watchlist & Alerts** | Track your favorite investors with customizable notifications |

### AI-Powered Analysis (Gemini 3)

| Capability | Endpoint | Description |
|------------|----------|-------------|
| **Holdings Summary** | `/api/ai/investor-summary/{id}` | AI-generated overview of portfolio changes |
| **6-Pillar Reasoning** | `/api/ai/reasoning-demo` | Comprehensive multi-perspective analysis with Google Search |
| **Chart Analysis** | `/api/ai/analyze-chart` | Multimodal vision for financial chart interpretation |
| **Document OCR** | `/api/ai/analyze-document` | Extract data from SEC filings & reports |
| **Chart Comparison** | `/api/ai/compare-charts` | Multi-image portfolio change analysis |
| **Deep Analysis** | `/api/ai/deep-analysis/{id}` | Enhanced reasoning for pattern detection |

### Subscription Tiers

| Feature | FREE | PRO | PRO+ |
|---------|------|-----|------|
| Tracked Investors | 2 (incl. default) | 10 | 50 |
| AI Reasoning Access | Top 5 transactions | Unlimited | Unlimited |
| Email Digests | Weekly | Daily | Real-time |
| Disclosure Sources | Limited | Full | Full |
| API Rate Limit | 100/hour | 1,000/hour | Unlimited |

### Internationalization

Fully localized in 6 languages:
- English (en)
- Chinese Simplified (zh)
- Spanish (es)
- French (fr)
- Japanese (ja)
- Korean (ko)

---

## Quick Start

### Using Docker (Recommended)

```bash
# Clone the repository
git clone https://github.com/yourusername/whytheybuy.git
cd whytheybuy/backend

# Start all services
docker compose up -d

# Seed sample data
docker compose exec -T api python scripts/seed_data.py

# Access the API
open http://localhost:8000/docs
```

### Services Started

| Service | URL | Description |
|---------|-----|-------------|
| API | http://localhost:8000 | FastAPI backend |
| Swagger Docs | http://localhost:8000/docs | Interactive API documentation |
| PostgreSQL | localhost:5432 | Database |
| Redis | localhost:6379 | Cache & job queue |

### Default Database Credentials

```
Host: localhost:5432
Database: whytheybuy
Username: postgres
Password: postgres
```

### Register a User

```bash
curl -X POST "http://localhost:8000/api/auth/register" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "SecurePass123!",
    "name": "Your Name"
  }'
```

---

## Architecture

### System Overview

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                     Flutter App (Web + iOS + Android)                        │
│                                                                              │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐          │
│  │   Auth   │ │   Home   │ │Watchlist │ │ Investor │ │ Settings │          │
│  │  Module  │ │ Dashboard│ │  Module  │ │  Detail  │ │  Module  │          │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘ └──────────┘          │
│                                                                              │
│  State: Riverpod │ Routing: go_router │ HTTP: Dio │ i18n: intl             │
└───────────────────────────────┬─────────────────────────────────────────────┘
                                │ HTTPS / REST API
                                ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                            FastAPI Backend                                   │
│                                                                              │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                         API Layer (REST)                             │   │
│  │  /auth  /users  /investors  /watchlist  /companies  /ai  /payments  │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                                                              │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                       Service Layer                                  │   │
│  │  AuthService │ DisclosureAdapters │ DiffEngine │ AIService │ Email  │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                                                              │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                     Background Jobs (Celery)                         │   │
│  │  ARK Ingestion │ 13F Ingestion │ Market Data │ Email Digest          │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
└────────┬──────────────────┬──────────────────┬──────────────────────────────┘
         │                  │                  │
         ▼                  ▼                  ▼
┌────────────────┐  ┌──────────────┐  ┌────────────────────────────────────┐
│   PostgreSQL   │  │    Redis     │  │        External Services           │
│                │  │              │  │                                    │
│  - users       │  │  - sessions  │  │  - Gemini 3 (AI analysis)          │
│  - investors   │  │  - cache     │  │  - Google Search (context)         │
│  - holdings    │  │  - job queue │  │  - Stripe (payments)               │
│  - companies   │  │              │  │  - SendGrid (emails)               │
│  - watchlists  │  │              │  │  - Alpha Vantage (market data)     │
│  - reports     │  │              │  │  - SEC EDGAR (13F filings)         │
│  - reasoning   │  │              │  │  - ARK Invest (holdings CSV)       │
└────────────────┘  └──────────────┘  └────────────────────────────────────┘
```

### 6-Pillar AI Reasoning Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                      Multi-Agent Reasoning Pipeline                          │
└─────────────────────────────────────────────────────────────────────────────┘

  Input: Holdings Change (ticker, shares_delta, change_type)
           │
           ▼
┌──────────────────┐    ┌──────────────────┐    ┌──────────────────┐
│   1. FUNDAMENTAL │───▶│   2. NEWS        │───▶│   3. MARKET      │
│                  │    │   SENTIMENT      │    │   CONTEXT        │
│  • P/E, Revenue  │    │  • Recent news   │    │  • Sector trends │
│  • Debt ratios   │    │  • Analyst views │    │  • Peer analysis │
│  • Growth rates  │    │  • Social buzz   │    │  • Macro factors │
└──────────────────┘    └──────────────────┘    └──────────────────┘
           │                     │                      │
           └─────────────────────┼──────────────────────┘
                                 ▼
┌──────────────────┐    ┌──────────────────┐    ┌──────────────────┐
│   4. TECHNICAL   │◀───│   5. BULL vs     │◀───│   6. RISK        │
│                  │    │      BEAR        │    │   ASSESSMENT     │
│  • Price action  │    │  • Bull thesis   │    │  • Risk factors  │
│  • Volume trends │    │  • Bear thesis   │    │  • Risk level    │
│  • Key levels    │    │  • Final verdict │    │  • Mitigations   │
└──────────────────┘    └──────────────────┘    └──────────────────┘
           │                     │                      │
           └─────────────────────┼──────────────────────┘
                                 ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                         Final Analysis Output                                │
│                                                                              │
│  • 6 Perspective Cards with key insights                                    │
│  • Evidence sources with clickable links                                    │
│  • Confidence levels (HIGH / MEDIUM / LOW)                                  │
│  • "What We Don't Know" section                                             │
│  • Compliance disclaimers                                                   │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Pluggable Disclosure Framework

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                       Disclosure Adapter Registry                            │
└─────────────────────────────────────────────────────────────────────────────┘

┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐
│  ETF Holdings    │  │   SEC 13F        │  │   N-PORT         │
│  Adapter         │  │   Adapter        │  │   Adapter        │
│                  │  │                  │  │                  │
│  • ARK CSVs      │  │  • EDGAR XML     │  │  • Mutual funds  │
│  • Daily updates │  │  • Quarterly     │  │  • Monthly       │
│  • High accuracy │  │  • 45-day delay  │  │  • Full holdings │
└────────┬─────────┘  └────────┬─────────┘  └────────┬─────────┘
         │                     │                     │
         └─────────────────────┼─────────────────────┘
                               ▼
              ┌────────────────────────────────┐
              │     NormalizedDisclosure       │
              │                                │
              │  • ticker, company_name        │
              │  • shares, market_value        │
              │  • weight_percent              │
              │  • sector                      │
              └────────────────────────────────┘
```

---

## Project Structure

### Backend (`backend/`)

```
backend/
├── app/
│   ├── api/                    # REST API endpoints
│   │   ├── auth.py            # Authentication & registration
│   │   ├── investors.py       # Investor listings & holdings
│   │   ├── companies.py       # Company profiles & prices
│   │   ├── ai.py              # AI analysis endpoints
│   │   ├── watchlist.py       # User watchlist management
│   │   ├── payments.py        # Stripe integration
│   │   └── users.py           # User profile management
│   ├── models/                 # SQLAlchemy ORM models
│   │   ├── investor.py        # Investor & DisclosureSource
│   │   ├── holdings.py        # Snapshots, Records, Changes
│   │   ├── company.py         # Company & MarketPrice
│   │   ├── user.py            # User & UserEmail
│   │   ├── subscription.py    # Subscription tiers
│   │   ├── watchlist.py       # Watchlist & items
│   │   └── reasoning.py       # AI reasoning pillars
│   ├── schemas/                # Pydantic request/response models
│   ├── services/               # Business logic
│   │   ├── ai.py              # Gemini 3 integration (2000+ lines)
│   │   ├── reasoning_demo.py  # 6-pillar reasoning
│   │   ├── disclosure.py      # Pluggable adapter framework
│   │   ├── diff.py            # Holdings change detection
│   │   ├── entitlements.py    # Subscription access control
│   │   ├── market_data.py     # Price data fetching
│   │   └── email.py           # SendGrid integration
│   ├── tasks/                  # Celery background jobs
│   │   ├── ingestion.py       # ARK & 13F data ingestion
│   │   ├── notifications.py   # Email digest delivery
│   │   └── market_data.py     # Price refresh jobs
│   ├── config.py              # Pydantic settings
│   ├── database.py            # SQLAlchemy async engine
│   ├── main.py                # FastAPI app initialization
│   └── worker.py              # Celery configuration
├── alembic/                    # Database migrations
├── scripts/
│   └── seed_data.py           # Sample data seeding
├── tests/                      # Pytest test suite
├── docker-compose.yml          # Full stack Docker setup
├── Dockerfile                  # API container
└── requirements.txt            # Python dependencies
```

### Frontend (`frontend/`)

```
frontend/
├── lib/
│   ├── core/                   # Shared infrastructure
│   │   ├── router/            # go_router navigation
│   │   ├── network/           # Dio HTTP client
│   │   ├── theme/             # Material Design theming
│   │   ├── providers/         # Global Riverpod providers
│   │   └── widgets/           # Reusable components
│   │       ├── transparency_badge.dart
│   │       ├── upgrade_prompt.dart
│   │       └── disclaimer_block.dart
│   ├── features/               # Feature modules
│   │   ├── auth/              # Login, register, password reset
│   │   ├── home/              # Dashboard, tracked investors
│   │   │   ├── presentation/
│   │   │   │   ├── pages/home_page.dart
│   │   │   │   └── widgets/
│   │   │   │       ├── tracked_investors.dart
│   │   │   │       └── recommended_investors.dart
│   │   │   └── providers/
│   │   ├── investors/         # Investor detail, AI reasoning
│   │   │   ├── presentation/
│   │   │   │   ├── pages/investor_detail_page.dart
│   │   │   │   └── widgets/
│   │   │   │       ├── multi_agent_reasoning_sheet.dart
│   │   │   │       └── reasoning_perspective_card.dart
│   │   │   └── providers/
│   │   ├── subscription/      # Tier management
│   │   ├── settings/          # User preferences
│   │   └── landing/           # Landing page
│   ├── l10n/                   # Internationalization
│   │   ├── app_en.arb         # English strings
│   │   ├── app_zh.arb         # Chinese strings
│   │   ├── app_es.arb         # Spanish strings
│   │   ├── app_fr.arb         # French strings
│   │   ├── app_ja.arb         # Japanese strings
│   │   └── app_ko.arb         # Korean strings
│   └── main.dart              # App entry point
├── pubspec.yaml                # Flutter dependencies
└── test/                       # Widget & unit tests
```

---

## API Documentation

### Authentication

```http
POST /api/auth/register
POST /api/auth/login
POST /api/auth/refresh
POST /api/auth/password-reset/request
GET  /api/auth/me
```

### Investors

```http
GET  /api/investors                           # List investors (with filters)
GET  /api/investors/featured                  # Featured investors only
GET  /api/investors/{id}                      # Investor details
GET  /api/investors/{id}/holdings             # Current holdings + sector allocation
GET  /api/investors/{id}/holdings/ai-analysis # AI analysis for top holdings
GET  /api/investors/{id}/changes              # Holdings changes history
GET  /api/investors/{id}/trades               # Individual trades (ETF-specific)
GET  /api/investors/{id}/summary              # AI-generated summary
GET  /api/investors/{id}/disclosure-info      # Disclosure source details
```

### AI Analysis

```http
GET  /api/ai/investor-summary/{id}            # Holdings change summary
POST /api/ai/company-rationale                # Why investor holds a stock
POST /api/ai/reasoning-demo                   # 6-pillar reasoning with search
POST /api/ai/analyze-chart                    # Multimodal chart analysis
POST /api/ai/analyze-document                 # Document understanding
POST /api/ai/compare-charts                   # Multi-image comparison
GET  /api/ai/deep-analysis/{id}               # Enhanced pattern detection
```

### Watchlist

```http
GET    /api/watchlist                         # Get user's watchlist
POST   /api/watchlist/items                   # Add investor to watchlist
DELETE /api/watchlist/items/{id}              # Remove from watchlist
```

### Subscriptions

```http
GET  /api/payments/subscription-status        # Current subscription
POST /api/payments/create-payment-intent      # Create Stripe payment
POST /api/payments/upgrade-to-pro             # Upgrade subscription
POST /api/payments/webhook                    # Stripe webhook handler
```

### Example: Get Holdings with AI Analysis

```bash
# Get investor holdings with sector allocation
curl -X GET "http://localhost:8000/api/investors/{investor_id}/holdings" \
  -H "Authorization: Bearer {token}"

# Response
{
  "id": "uuid",
  "investor_id": "uuid",
  "snapshot_date": "2026-02-06",
  "total_positions": 45,
  "total_value": "125000000000.00",
  "records": [...],
  "sector_allocation": [
    {"sector": "Technology", "weight_percent": 35.2, "num_positions": 12},
    {"sector": "Healthcare", "weight_percent": 18.5, "num_positions": 8}
  ],
  "top_changes": [
    {
      "ticker": "NVDA",
      "change_type": "added",
      "shares_delta": "500000",
      "value_delta": "45000000.00"
    }
  ]
}
```

---

## Environment Variables

### Backend (`.env`)

```bash
# Database
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/whytheybuy
REDIS_URL=redis://localhost:6379/0

# Authentication
JWT_SECRET_KEY=your-super-secret-key-change-in-production
JWT_ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30

# AI (Gemini 3 is primary)
GEMINI_API_KEY=your-gemini-api-key          # Required
AI_PROVIDER=gemini
AI_MODEL=gemini-3-flash-preview  #gemini-2.0-flash
OPENAI_API_KEY=sk-...                        # Optional fallback
ANTHROPIC_API_KEY=sk-ant-...                 # Optional fallback

# Market Data
ALPHA_VANTAGE_API_KEY=your-key               # Optional
FINNHUB_API_KEY=your-key                     # Optional

# Stripe Payments
STRIPE_SECRET_KEY=sk_test_...                # Optional
STRIPE_WEBHOOK_SECRET=whsec_...              # Optional
STRIPE_PRICE_ID_PRO_MONTHLY=price_...        # Optional
STRIPE_PRICE_ID_PRO_YEARLY=price_...         # Optional

# Email
SENDGRID_API_KEY=SG...                       # Optional
FROM_EMAIL=noreply@whytheybuy.com

# App URLs
APP_URL=https://app.whytheybuy.com
API_URL=https://api.whytheybuy.com
```

### Frontend (`.env`)

```bash
API_BASE_URL=http://localhost:8000
STRIPE_PUBLISHABLE_KEY=pk_test_...
```

---

## Local Development

### Prerequisites

- Python 3.11+
- PostgreSQL 15+
- Redis 7+
- Flutter 3.16+

### Backend Setup

```bash
cd backend

# Create virtual environment
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Setup database
createdb whytheybuy
alembic upgrade head

# Seed data
python scripts/seed_data.py

# Start services (in separate terminals)
redis-server
celery -A app.worker worker --loglevel=info
celery -A app.worker beat --loglevel=info
uvicorn app.main:app --reload --port 8000
```

### Frontend Setup

```bash
cd frontend

# Get dependencies
flutter pub get

# Generate code (Riverpod, JSON serialization)
dart run build_runner build --delete-conflicting-outputs

# Run on web
flutter run -d chrome

# Run on iOS/Android
flutter run -d ios
flutter run -d android
```

---

## Testing

### Backend Tests

```bash
cd backend

# Run all tests with coverage
pytest tests/ -v --cov=app

# Run specific test file
pytest tests/test_ai.py -v

# Generate HTML coverage report
pytest tests/ --cov=app --cov-report=html
```

### Frontend Tests

```bash
cd frontend
flutter test
```

---

## Deployment

### Docker (Recommended)

```bash
cd backend
docker compose up -d --build
```

### Flutter Web

```bash
cd frontend
flutter build web --release
# Deploy build/web to Vercel, Netlify, or Firebase Hosting
```

### Mobile Apps

```bash
# iOS
flutter build ios --release

# Android
flutter build appbundle --release
```

---

## Background Tasks Schedule

| Task | Schedule | Description |
|------|----------|-------------|
| ARK Holdings Ingestion | Daily 23:00 UTC | Download and process ARK ETF holdings |
| 13F Filing Check | Daily 08:00 UTC | Check SEC EDGAR for new filings |
| Daily Digest | Daily 07:00 UTC | Send daily email digests to PRO users |
| Weekly Digest | Sunday 08:00 UTC | Send weekly email digests to FREE users |
| Company Profiles Refresh | Sunday 06:00 UTC | Update company metadata |

---

## Key Features Deep Dive

### Transparency Scoring

Each investor has a **transparency score (0-100)** based on:
- Disclosure frequency (daily = high, annual = low)
- Reporting delay (real-time = high, 45-day delay = low)
- Data completeness (full holdings = high, top 10 only = low)

### Confidence Levels

AI analysis includes confidence indicators:
- **HIGH**: Extensive data sources, well-supported insights
- **MEDIUM**: Moderate data coverage, fair approximation
- **LOW**: Limited data, speculative analysis

Users can tap confidence badges for detailed explanations.

### Compliance-First AI

All AI outputs include:
- Mandatory disclaimers ("Not financial advice")
- Hypothetical framing ("may indicate", "could suggest")
- Evidence tracking with source links
- "What We Don't Know" sections
- Confidence capped appropriately based on data quality

---

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## License

MIT License - See [LICENSE](LICENSE) file

---

## Disclaimer

**Not Financial Advice**: WhyTheyBuy provides information about publicly disclosed holdings changes for educational purposes only. This is not investment advice. Past holdings do not indicate future positions. Always do your own research and consult a qualified financial advisor before making investment decisions.

---

<p align="center">
  Built with passion for democratizing institutional investment insights
</p>
