# HoldingsPulse Architecture Documentation

## System Overview

HoldingsPulse is a cross-platform app for monitoring and understanding the disclosed holdings of **ANY notable investor or institution** - not limited to specific types like ARK ETFs or 13F filers.

### Core Abstraction

The system is built around a pluggable framework:

```
Investor Entity + Disclosure Sources + Update Frequency + Interpretation Rules
```

This allows monitoring:
- ETF Managers (ARK, Invesco, etc.) → Daily holdings disclosure
- Hedge Funds (Bridgewater, Renaissance) → Quarterly 13F filings
- Individual Investors (Buffett, Icahn) → 13F + Letters
- Family Offices (Soros, Duquesne) → 13F filings
- Mutual Funds (Fidelity, T. Rowe) → N-PORT filings
- Pension Funds (CalPERS) → 13F filings
- Any other entity with public disclosures

## System Architecture

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              Client Layer                                        │
│                                                                                  │
│  ┌───────────────────┐  ┌───────────────────┐  ┌───────────────────┐           │
│  │   Flutter Web     │  │   Flutter iOS     │  │  Flutter Android  │           │
│  │   (Browser)       │  │   (App Store)     │  │  (Play Store)     │           │
│  └─────────┬─────────┘  └─────────┬─────────┘  └─────────┬─────────┘           │
│            │                      │                      │                      │
│            └──────────────────────┴──────────────────────┘                      │
│                                   │                                              │
│                                   │ HTTPS                                        │
└───────────────────────────────────┼──────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              API Gateway / CDN                                   │
│                        (Cloudflare / AWS CloudFront)                            │
└───────────────────────────────────┬──────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              Application Layer                                   │
│                                                                                  │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                         FastAPI Backend                                  │   │
│  │                                                                          │   │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐  │   │
│  │  │   Auth   │  │ Investors│  │Companies │  │    AI    │  │ Payments │  │   │
│  │  │  Routes  │  │  Routes  │  │  Routes  │  │  Routes  │  │  Routes  │  │   │
│  │  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────┬─────┘  │   │
│  │       │             │             │             │             │         │   │
│  │  ┌────┴─────────────┴─────────────┴─────────────┴─────────────┴────┐   │   │
│  │  │                        Service Layer                             │   │   │
│  │  │  AuthService │ DisclosureService │ AIService │ EmailService     │   │   │
│  │  └──────────────────────────────────────────────────────────────────┘   │   │
│  │                                                                          │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                  │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                   Disclosure Adapter Framework                           │   │
│  │                                                                          │   │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐│   │
│  │  │ETF Holdings  │  │   SEC 13F    │  │   N-PORT     │  │   Custom     ││   │
│  │  │  Adapter     │  │   Adapter    │  │   Adapter    │  │   Adapters   ││   │
│  │  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘│   │
│  │                                                                          │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                  │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                        Background Workers (Celery)                       │   │
│  │                                                                          │   │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐│   │
│  │  │ Disclosure   │  │    Diff      │  │ Notifications│  │ Market Data  ││   │
│  │  │  Ingestion   │  │   Engine     │  │   Sender     │  │   Fetcher    ││   │
│  │  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘│   │
│  │                                                                          │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                  │
└───────────────────────────────────┬──────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              Data Layer                                          │
│                                                                                  │
│  ┌────────────────────┐  ┌────────────────────┐  ┌────────────────────┐        │
│  │     PostgreSQL     │  │       Redis        │  │    File Storage    │        │
│  │                    │  │                    │  │    (S3/GCS)        │        │
│  │  - users           │  │  - session cache   │  │                    │        │
│  │  - investors       │  │  - rate limiting   │  │  - CSV backups     │        │
│  │  - disclosure_     │  │  - job queue       │  │  - report exports  │        │
│  │    sources         │  │  - price cache     │  │                    │        │
│  │  - holdings        │  │                    │  │                    │        │
│  │  - companies       │  │                    │  │                    │        │
│  └────────────────────┘  └────────────────────┘  └────────────────────┘        │
│                                                                                  │
└─────────────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────────────┐
│                           External Services                                      │
│                                                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐        │
│  │   OpenAI /   │  │    Stripe    │  │   SendGrid   │  │ Alpha Vantage│        │
│  │   Claude     │  │  (Payments)  │  │   (Email)    │  │ (Prices)     │        │
│  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘        │
│                                                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐                           │
│  │  SEC EDGAR   │  │  ARK Invest  │  │   Finnhub    │                           │
│  │  (13F Data)  │  │  (Holdings)  │  │  (Profiles)  │                           │
│  └──────────────┘  └──────────────┘  └──────────────┘                           │
│                                                                                  │
└─────────────────────────────────────────────────────────────────────────────────┘
```

## Generic Investor Framework

### Investor Entity Model

```python
Investor:
  - id
  - display_name
  - investor_type          # ETF Manager, Hedge Fund, Individual, etc.
  - expected_update_frequency
  - typical_reporting_delay_days
  - data_confidence_score  # 0-100, based on data quality
  - supported_features[]   # holdings_diff, trade_history, ai_summary, etc.
  - supported_alert_frequencies[]
  - disclosure_sources[]   # One or more disclosure mechanisms
```

### Disclosure Mechanism Abstraction

Each disclosure mechanism defines:
- `source_type`: ETF_HOLDINGS, SEC_13F, N-PORT, ANNUAL_LETTER, etc.
- `data_granularity`: daily, weekly, monthly, quarterly, annual, irregular
- `available_fields`: shares, value, weight, trade_date, etc.
- `known_limitations`: displayed clearly in UI

```python
DisclosureSource:
  - id
  - investor_id
  - source_type
  - source_name
  - is_primary
  - data_granularity
  - reporting_delay_days
  - source_config          # JSON: URLs, CIK numbers, etc.
  - available_fields[]
  - known_limitations[]
  - fetch_schedule
```

### Pluggable Adapter System

```
┌─────────────────────────────────────────────────────────────────┐
│                    DisclosureService                             │
│                                                                  │
│  fetch_disclosure(source) ────► AdapterRegistry ────► Adapter   │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
                                       │
                    ┌──────────────────┼──────────────────┐
                    │                  │                  │
                    ▼                  ▼                  ▼
        ┌────────────────┐  ┌────────────────┐  ┌────────────────┐
        │ ETFHoldings    │  │ SEC13F         │  │ CustomAdapter  │
        │ Adapter        │  │ Adapter        │  │ (extensible)   │
        │                │  │                │  │                │
        │ - fetch CSV    │  │ - fetch EDGAR  │  │ - custom logic │
        │ - parse        │  │ - parse XML    │  │                │
        │ - normalize    │  │ - normalize    │  │                │
        └────────────────┘  └────────────────┘  └────────────────┘
```

All adapters normalize data to a common `NormalizedDisclosure` schema.

### AI Adaptation by Disclosure Type

The AI service adapts its analysis based on:
- **Data frequency**: Daily → short-term summaries; Quarterly → structural changes
- **Confidence levels**: Adjusted based on data completeness
- **Limitations**: Explicitly referenced in output

```
Daily ETF Data → "medium" confidence, short-term patterns
Quarterly 13F  → "low" confidence only, note delayed data
Annual Letters → Event-based, contextual analysis
```

## Data Model

### Entity Relationship Diagram

```
┌──────────────────┐       ┌──────────────────┐
│    investors     │       │ disclosure_      │
├──────────────────┤       │   sources        │
│ id (PK)          │──────<├──────────────────┤
│ name             │       │ id (PK)          │
│ investor_type    │       │ investor_id (FK) │
│ update_frequency │       │ source_type      │
│ data_confidence  │       │ data_granularity │
│ supported_       │       │ known_limitations│
│   features[]     │       │ source_config    │
└──────────────────┘       └──────────────────┘

┌──────────────────┐       ┌──────────────────┐       ┌──────────────────┐
│    users         │       │  watchlists      │       │ watchlist_items  │
├──────────────────┤       ├──────────────────┤       ├──────────────────┤
│ id (PK)          │──────<│ id (PK)          │──────<│ id (PK)          │
│ email            │       │ user_id (FK)     │       │ watchlist_id (FK)│
│ password         │       │ name             │       │ investor_id (FK) │
│ subscription_    │       │ is_default       │       │ alert_frequency  │
│   status         │       └──────────────────┘       └──────────────────┘
└──────────────────┘

┌──────────────────┐     ┌──────────────────┐     ┌──────────────────┐
│holdings_snapshots│     │  holding_records │     │ holdings_changes │
├──────────────────┤     ├──────────────────┤     ├──────────────────┤
│ id (PK)          │────>│ id (PK)          │     │ id (PK)          │
│ investor_id (FK) │     │ snapshot_id (FK) │     │ investor_id (FK) │
│ snapshot_date    │     │ ticker           │     │ ticker           │
│ disclosure_      │     │ company_name     │     │ change_type      │
│   source_type    │     │ shares           │     │ shares_delta     │
│ total_positions  │     │ market_value     │     │ price_range_*    │
└──────────────────┘     └──────────────────┘     └──────────────────┘

┌──────────────────┐     ┌──────────────────┐     ┌──────────────────┐
│    companies     │     │  market_prices   │     │  strategy_notes  │
├──────────────────┤     ├──────────────────┤     ├──────────────────┤
│ id (PK)          │     │ id (PK)          │     │ id (PK)          │
│ ticker           │     │ ticker           │     │ investor_id (FK) │
│ name             │     │ price_date       │     │ snippet_id       │
│ sector           │     │ open/high/low/   │     │ text             │
│ industry         │     │   close          │     │ source_url       │
└──────────────────┘     └──────────────────┘     └──────────────────┘
```

## API Endpoints

### Investors (Generic Support)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/investors | List all investors (filterable) |
| GET | /api/investors/types | Get investor types with descriptions |
| GET | /api/investors/disclosure-types | Get disclosure types with limitations |
| GET | /api/investors/featured | Get featured investors |
| GET | /api/investors/{id} | Get investor details with disclosure info |
| GET | /api/investors/{id}/disclosure-info | Get detailed disclosure information |
| GET | /api/investors/{id}/holdings | Get current holdings |
| GET | /api/investors/{id}/changes | Get holdings changes |
| GET | /api/investors/{id}/trades | Get trades (if supported) |
| GET | /api/investors/{id}/summary | Get summary with data context |

### Authentication
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | /api/auth/register | Register new user |
| POST | /api/auth/login | Login and get tokens |
| POST | /api/auth/refresh | Refresh access token |
| POST | /api/auth/password-reset/request | Request password reset |
| GET | /api/auth/me | Get current user |

### Companies
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/companies/{ticker} | Get company profile |
| GET | /api/companies/{ticker}/price | Get price history |
| GET | /api/companies/{ticker}/investor-activity | Get investor activity |

### AI
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/ai/investor-summary/{id} | Get AI summary (adapts to disclosure type) |
| POST | /api/ai/company-rationale | Generate rationale (with limitations) |

### Watchlist
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/watchlist | Get user's watchlist |
| POST | /api/watchlist/items | Add to watchlist |
| DELETE | /api/watchlist/items/{id} | Remove from watchlist |

## UI Requirements

### Investor Profile Display

Each investor card/page must show:
- **Investor type**: ETF Manager, Hedge Fund, etc.
- **Disclosure mechanisms**: What sources are available
- **Typical reporting delay**: e.g., "45 days (13F)"
- **Data confidence indicator**: High/Medium/Low based on frequency
- **Known limitations**: Clearly stated

### Non-Goals (Important)

The product does NOT:
- Rank investors by performance
- Suggest "best investors to follow"
- Promote copy-trading behavior

The focus is on **understanding disclosures**, not emulating strategies.

## Adding New Investor Types

To add a new investor or disclosure type:

1. **Create adapter** (if new source type):
   ```python
   class NewDisclosureAdapter(DisclosureAdapter):
       source_type = DisclosureSourceType.NEW_TYPE
       
       async def fetch_raw_data(self) -> Any:
           # Fetch from source
           
       async def parse_and_normalize(self, raw_data) -> NormalizedDisclosure:
           # Parse and return normalized holdings
   ```

2. **Register adapter**:
   ```python
   AdapterRegistry.register(DisclosureSourceType.NEW_TYPE, NewDisclosureAdapter)
   ```

3. **Add seed data**:
   ```python
   {
       "name": "New Investor",
       "investor_type": InvestorType.HEDGE_FUND,
       "disclosure_sources": [{
           "source_type": DisclosureSourceType.NEW_TYPE,
           "known_limitations": ["..."],
       }]
   }
   ```

## Security & Compliance

1. **Data Transparency**: Always show data source and limitations
2. **AI Disclaimers**: All AI outputs include "Not financial advice"
3. **No Performance Claims**: We describe holdings, not recommend strategies
4. **API Security**: Rate limiting, JWT auth, input validation

## Deployment

- **Backend**: Railway, Render, or AWS ECS
- **Database**: Managed PostgreSQL
- **Redis**: Managed Redis (job queue, caching)
- **Flutter Web**: Vercel, Netlify, or Firebase Hosting
- **Mobile**: App Store / Play Store
