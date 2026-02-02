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
GEMINI_API_KEY=AIzaSyDY8AIxdYq2sAg5iARmFW_kXrdqHoRJS6Q  # Required for Gemini 3 features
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

## Quick Start with Docker 🐳

The fastest way to get started is using Docker Compose:

```bash
# Navigate to backend directory
cd backend

# Start all services (PostgreSQL, Redis, API, Celery Worker, Celery Beat)
docker compose up -d

# Check service status
docker compose ps

# View logs
docker compose logs -f api
```

### Default Credentials & Access

**Database (PostgreSQL)**
- Host: `localhost:5432`
- Database: `holdingspulse`
- Username: `postgres`
- Password: `postgres`
- Connection String: `postgresql://postgres:postgres@localhost:5432/holdingspulse`

**API Service**
- API URL: http://localhost:8000
- Swagger Docs: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

**Redis**
- Host: `localhost:6379`
- No password required (development mode)

**User Registration**
- No default users are created
- Register via API: `POST http://localhost:8000/api/auth/register`
- Or use Swagger UI: http://localhost:8000/docs#/auth/register_api_auth_register_post

Example registration:
```bash
curl -X POST "http://localhost:8000/api/auth/register" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "Test123456!",
    "name": "Test User"
  }'
```

### Seed Sample Data

After starting Docker services, seed the database with example investors and sample holdings:

```bash
# Run seed script in Docker container (includes investors + sample holdings)
docker compose exec -T api python scripts/seed_data.py
```

Or locally (requires local Python environment):
```bash
# Make sure you have Python dependencies installed locally
pip install -r requirements.txt

# Run seed script
python scripts/seed_data.py
```

This creates:
- **10 Featured Investors**: ARK Innovation ETF, Berkshire Hathaway, Bridgewater Associates, Renaissance Technologies, Soros Fund Management, Duquesne Family Office, Fidelity Contrafund, CalPERS, Pershing Square, and ARK Genomics ETF
- **Sample Holdings**: Realistic portfolio data for demonstration (Berkshire: 5 holdings, ARK: 4 holdings, Pershing Square: 3 holdings)
- **Holdings Changes**: Position delta tracking (new positions, increased/decreased holdings)
- **AI Analysis**: LLM-generated rationale for holdings including fundamental, technical, sentiment, and news-based factors

After seeding, you can:
1. Register a user via the UI: http://localhost:3000
2. Log in and explore the dashboard
3. Click on any featured investor to see their holdings with complete portfolio analysis

### API Endpoints for Portfolio Analysis

The backend provides comprehensive REST APIs for portfolio data and AI analysis:

#### Holdings Endpoints

**Get Investor Holdings with Sector Allocation**
```bash
GET /api/investors/{investor_id}/holdings
```
Returns:
- Holdings snapshot with all positions
- **Sector allocation breakdown** (weight % per sector)
- **Top 5 position changes** (shares_delta, value_delta, change_type)
- Total portfolio value and position count

Example response includes:
```json
{
  "id": "915c951a-a28c-4665-8738-671e4872dd93",
  "investor_id": "43a04be5-b1b7-4f09-bbb2-c09634c67e21",
  "snapshot_date": "2026-02-02",
  "total_positions": 5,
  "total_value": "900000000000.00",
  "records": [
    {
      "ticker": "BAC",
      "company_name": "Bank of America",
      "market_value": "45200000000.00",
      "weight_percent": 5.02
    }
  ],
  "sector_allocation": [
    {
      "sector": "Financials",
      "weight_percent": 8.33,
      "num_positions": 2
    },
    {
      "sector": "Technology",
      "weight_percent": 3.33,
      "num_positions": 1
    }
  ],
  "top_changes": [
    {
      "ticker": "BAC",
      "company_name": "Bank of America",
      "change_type": "added",
      "shares_delta": "23191881",
      "weight_delta": 0.02,
      "value_delta": "1200000000.00"
    }
  ]
}
```

#### AI Analysis Endpoints

**Get AI-Generated Holdings Analysis**
```bash
GET /api/investors/{investor_id}/holdings/ai-analysis?limit=5
```
Returns: AI reports for top 5 holdings with:
- **Sector classification**
- **Multi-perspective rationale**:
  - `fundamental`: Competitive advantages, business model analysis
  - `technical`: Price momentum and technical levels
  - `sentiment`: Institutional positioning and analyst views
  - `news`: Recent catalysts and market events
- **Risk factors**: Specific risks for the holding/sector
- **Confidence score** (0-1): Model confidence in the analysis

Example AI analysis response:
```json
{
  "investor_id": "43a04be5-b1b7-4f09-bbb2-c09634c67e21",
  "reports": [
    {
      "ticker": "BAC",
      "analysis": {
        "company": "Bank of America",
        "sector": "Financials",
        "current_weight": 5.02,
        "holding_date": "2026-02-02",
        "rationale": {
          "fundamental": "Bank of America demonstrates strong competitive moat and recurring revenue model in Financials.",
          "technical": "Stock exhibits healthy price momentum with support at key technical levels.",
          "sentiment": "Institutional positioning remains constructive; analyst coverage is positive.",
          "news": "Recent catalysts in Financials support thesis for sustained growth."
        },
        "risk_factors": [
          "Financials sector cyclicality",
          "Regulatory environment changes",
          "Valuation compression risk"
        ],
        "confidence_score": 0.85
      },
      "generated_at": "2026-02-02T23:31:03.990467"
    }
  ]
}
```

**Other Investor Endpoints**
- `GET /api/investors` - List all investors with search/filter
- `GET /api/investors/{investor_id}` - Get investor details
- `GET /api/investors/{investor_id}/transparency-score` - Get transparency rating
- `GET /api/investors/{investor_id}/holdings/dates` - Get historical snapshot dates
- `GET /api/investors/{investor_id}/portfolio-overview` - Get portfolio summary

### Docker Commands Reference

```bash
# Stop all services
docker compose down

# Stop and remove all data (including database volumes)
docker compose down -v

# Rebuild containers after code changes
docker compose up -d --build

# View logs for specific service
docker compose logs -f celery_worker

# Access database directly
docker compose exec db psql -U postgres -d holdingspulse

# Restart a specific service
docker compose restart api
```

## Local Development Setup (Without Docker)

### Prerequisites
- Python 3.11+
- PostgreSQL 15+
- Redis 7+
- Flutter 3.16+
- Node.js 18+ (for some tooling)

### Backend Setup

```bash
# Clone and navigate
cd backend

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

## Important Notes & Troubleshooting

### Environment Variables
- Create a `.env` file in the `backend` directory for local development
- Docker Compose uses environment variables defined directly in `docker-compose.yml`
- **Required for AI features**: Set `GEMINI_API_KEY` in your `.env` file
- **Optional APIs**: `OPENAI_API_KEY`, `ANTHROPIC_API_KEY` (fallbacks)

### Database Tables
- Tables are **auto-created** when the FastAPI app starts (see `app/main.py`)
- No need to run migrations manually for Docker setup
- For production, use Alembic migrations: `alembic upgrade head`

### Missing Dependencies
If you encounter `ImportError: cannot import name 'greenlet'`:
```bash
pip install greenlet
```

### Port Conflicts
If ports 5432, 6379, or 8000 are already in use:
```bash
# Check what's using the port
lsof -i :5432
lsof -i :6379
lsof -i :8000

# Stop conflicting services or modify ports in docker-compose.yml
```

### Common Issues
1. **Celery worker/beat not starting**: Check that imports are correct in `app/tasks/ingestion.py`
2. **Database connection errors**: Ensure PostgreSQL container is healthy: `docker compose ps`
3. **Redis connection errors**: Ensure Redis container is running: `docker compose logs redis`

## Testing

### Backend Tests
```bash
cd backend

# Install test dependencies (including greenlet)
pip install -r requirements.txt

# Run all tests
pytest tests/ -v --cov=app

# Run specific test file
pytest tests/test_ai.py -v

# Run with coverage report
pytest tests/ --cov=app --cov-report=html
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
docker compose up -d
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
