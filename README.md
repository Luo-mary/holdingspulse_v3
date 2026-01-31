# HoldingsPulse

**Gemini 3 Global Hackathon 2026 Submission**

[![Gemini 3](https://img.shields.io/badge/Powered%20by-Gemini%203-4285F4?style=flat&logo=google&logoColor=white)](https://deepmind.google/technologies/gemini/)
[![Flutter](https://img.shields.io/badge/Flutter-3.16+-02569B?style=flat&logo=flutter&logoColor=white)](https://flutter.dev)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.109+-009688?style=flat&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com)

A cross-platform Flutter app (Web + iOS + Android) that tracks and summarizes portfolio/holdings changes of well-known investors and institutions, powered by **Gemini 3's multimodal AI capabilities**.

> **For Hackathon Judges**: See [HACKATHON.md](HACKATHON.md) for Gemini 3 integration details and submission information.

## Gemini 3 Features

| Feature | Endpoint | Description |
|---------|----------|-------------|
| **AI Summaries** | `/api/ai/investor-summary/{id}` | Structured text generation for holdings analysis |
| **Chart Analysis** | `/api/ai/analyze-chart` | Multimodal vision for financial chart insights |
| **Document OCR** | `/api/ai/analyze-document` | Extract data from SEC filings & reports |
| **Chart Comparison** | `/api/ai/compare-charts` | Multi-image analysis for portfolio changes |
| **Deep Analysis** | `/api/ai/deep-analysis/{id}` | Enhanced reasoning for pattern detection |

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           Flutter App (Web + iOS + Android)                  │
│                                                                              │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐          │
│  │   Auth   │ │Dashboard │ │Watchlist │ │ Investor │ │ Company  │          │
│  │  Module  │ │  Module  │ │  Module  │ │  Detail  │ │  Detail  │          │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘ └──────────┘          │
│                                                                              │
│  State: Riverpod │ Routing: go_router │ HTTP: Dio │ Storage: SharedPrefs   │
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
│  │  AuthService │ InvestorService │ DiffEngine │ AIService │ EmailSvc  │   │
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
│  - users       │  │  - sessions  │  │  - Gemini 3 (AI summaries+vision) │
│  - investors   │  │  - cache     │  │  - Stripe (payments)              │
│  - holdings    │  │  - job queue │  │  - SendGrid (emails)              │
│  - companies   │  │              │  │  - Alpha Vantage (market data)    │
│  - watchlists  │  │              │  │  - SEC EDGAR (13F filings)        │
│  - reports     │  │              │  │  - ARK Invest (holdings CSV)      │
└────────────────┘  └──────────────┘  └────────────────────────────────────┘
```
## LLM architecture
1. 持仓变化
2. 总结
3. 原因展示（基本面，情绪面，技术面，消息面）
4. 附加功能：现金储备，最近大事件
## Data Flow

```
                    ┌─────────────────────────────────────────┐
                    │           Data Ingestion Flow           │
                    └─────────────────────────────────────────┘

┌──────────────┐     ┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│  ARK Daily   │     │   13F SEC    │     │ Market Data  │     │   Company    │
│  Holdings    │     │   Filings    │     │    APIs      │     │   Profiles   │
└──────┬───────┘     └──────┬───────┘     └──────┬───────┘     └──────┬───────┘
       │                    │                    │                    │
       ▼                    ▼                    ▼                    ▼
┌──────────────────────────────────────────────────────────────────────────────┐
│                            Celery Workers                                     │
│                                                                               │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐         │
│  │ ARK Parser  │  │ 13F Parser  │  │ Price Fetch │  │Profile Fetch│         │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘         │
│         │                │                │                │                 │
│         ▼                ▼                ▼                ▼                 │
│  ┌─────────────────────────────────────────────────────────────────────┐    │
│  │                        Diff Engine                                   │    │
│  │  - Compare snapshots                                                 │    │
│  │  - Detect: New / Added / Reduced / Sold Out                         │    │
│  │  - Calculate: shares_delta, weight_delta, price_range               │    │
│  └──────────────────────────────┬──────────────────────────────────────┘    │
└─────────────────────────────────┼────────────────────────────────────────────┘
                                  │
                                  ▼
                    ┌─────────────────────────────────────────┐
                    │         AI Summary Generation           │
                    │                                         │
                    │  Input: Computed diffs + price ranges   │
                    │         + company profiles              │
                    │                                         │
                    │  Output: Structured JSON summary        │
                    │          with grounded insights         │
                    └──────────────────┬──────────────────────┘
                                       │
                                       ▼
                    ┌─────────────────────────────────────────┐
                    │           Notification Engine           │
                    │                                         │
                    │  - Check user watchlists                │
                    │  - Apply frequency preferences          │
                    │  - Queue email reports                  │
                    └─────────────────────────────────────────┘
```

## Tech Stack

### Backend (FastAPI + Python)
- **Framework**: FastAPI 0.109+
- **Database**: PostgreSQL 15+
- **Cache/Queue**: Redis 7+
- **Task Queue**: Celery 5.3+
- **ORM**: SQLAlchemy 2.0+
- **Migrations**: Alembic
- **Auth**: JWT (python-jose) + bcrypt
- **Payments**: Stripe Python SDK
- **Email**: SendGrid
- **AI**: Gemini 3 API (primary), OpenAI/Anthropic (fallback)
- **Market Data**: Alpha Vantage / Polygon

### Frontend (Flutter)
- **Framework**: Flutter 3.16+
- **State Management**: Riverpod 2.0+
- **Routing**: go_router
- **HTTP Client**: Dio
- **Storage**: shared_preferences, flutter_secure_storage
- **Charts**: fl_chart
- **Payments**: flutter_stripe

## Environment Variables

### Backend (.env)
```bash
# Database
DATABASE_URL=postgresql://user:password@localhost:5432/holdingspulse
REDIS_URL=redis://localhost:6379/0

# Auth
JWT_SECRET_KEY=your-super-secret-key-change-in-production
JWT_ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30

# AI APIs (Gemini 3 is primary)
GEMINI_API_KEY=your-gemini-api-key  # Required for Gemini 3 features
OPENAI_API_KEY=sk-...               # Optional fallback
ANTHROPIC_API_KEY=sk-ant-...        # Optional fallback

# Market Data APIs
ALPHA_VANTAGE_API_KEY=your-key
POLYGON_API_KEY=your-key

# Stripe
STRIPE_SECRET_KEY=sk_test_...
STRIPE_WEBHOOK_SECRET=whsec_...
STRIPE_PRICE_ID_PRO_MONTHLY=price_...
STRIPE_PRICE_ID_PRO_YEARLY=price_...

# SendGrid
SENDGRID_API_KEY=SG...
FROM_EMAIL=noreply@holdingspulse.com

# App
APP_URL=https://app.holdingspulse.com
API_URL=https://api.holdingspulse.com
```

### Flutter (.env)
```bash
API_BASE_URL=http://localhost:8000
STRIPE_PUBLISHABLE_KEY=pk_test_...
```

## Local Development Setup

### Prerequisites
- Python 3.11+
- PostgreSQL 15+
- Redis 7+
- Flutter 3.16+
- Node.js 18+ (for some tooling)

### Backend Setup

```bash
# Clone and navigate
cd stock_change_app/backend

# Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Setup database
createdb holdingspulse
alembic upgrade head

# Seed initial data
python scripts/seed_data.py

# Start Redis (in another terminal)
redis-server

# Start Celery worker (in another terminal)
celery -A app.worker worker --loglevel=info

# Start Celery beat scheduler (in another terminal)
celery -A app.worker beat --loglevel=info

# Start FastAPI server
uvicorn app.main:app --reload --port 8000
```

### Flutter Setup

```bash
# Navigate to frontend
cd stock_change_app/frontend

# Get dependencies
flutter pub get

# Run on web
flutter run -d chrome

# Run on iOS
flutter run -d ios

# Run on Android
flutter run -d android


# Run within Luo's MaC
xcrun simctl boot "iPhone 16 Pro"

open -a Simulator 


flutter run  
```

## API Documentation

Once the backend is running, visit:
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

## Testing

### Backend Tests
```bash
cd backend
pytest tests/ -v --cov=app
```

### Flutter Tests
```bash
cd frontend
flutter test
```

## Deployment

### Backend (Docker)
```bash
cd backend
docker-compose up -d
```

### Flutter Web
```bash
cd frontend
flutter build web --release
# Deploy build/web to your hosting (Vercel, Netlify, Firebase Hosting)
```

### Mobile Apps
```bash
# iOS
flutter build ios --release

# Android
flutter build appbundle --release
```

## MVP Roadmap (v2)

### Phase 2 Features
- [ ] Push notifications (FCM)
- [ ] More investors (Pershing Square, Tiger Global, etc.)
- [ ] In-app detailed reports with charts
- [ ] Export holdings to CSV/PDF
- [ ] Portfolio simulation ("What if I followed this investor?")
- [ ] Social features (share reports, comments)
- [ ] Dark mode

### Phase 3 Features
- [ ] Real-time price updates (WebSocket)
- [ ] Custom alerts (price targets, position size thresholds)
- [ ] Insider trading data integration
- [ ] Options activity tracking
- [ ] Multi-language support
- [ ] Native mobile app optimizations

## License

MIT License - See LICENSE file

## Disclaimer

**Not Financial Advice**: HoldingsPulse provides information about publicly disclosed holdings changes for educational purposes only. This is not investment advice. Past holdings do not indicate future positions. Always do your own research and consult a qualified financial advisor before making investment decisions.
