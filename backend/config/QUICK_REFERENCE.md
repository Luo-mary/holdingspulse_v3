# Configuration Quick Reference

## How Configuration Works Now

### 3-Layer System

```
┌─────────────────────────────────────────────────────┐
│  Layer 3: Environment Variables (Highest Priority)  │
│  - Overrides everything                             │
│  - Secrets from .env file                           │
│  - GCP Secret Manager (production)                  │
└─────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────┐
│  Layer 2: Environment-Specific YAML                 │
│  - config/local.yaml                                │
│  - config/test.yaml                                 │
│  - config/production.yaml                           │
└─────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────┐
│  Layer 1: AI Configuration YAML (Base)              │
│  - config/ai.yaml (shared across all environments)  │
└─────────────────────────────────────────────────────┘
```

## What Goes Where?

### ❌ DO NOT PUT IN YAML FILES
- API keys
- Passwords
- JWT secrets
- Any sensitive data

### ✅ PUT IN YAML FILES
- Database host/port/name
- Redis host/port
- Feature flags
- Rate limits
- Model configurations
- Application settings

### 🔐 PUT IN .env FILE
- All secrets and API keys
- Environment overrides

## File Purposes

| File | Purpose | Contains |
|------|---------|----------|
| `config/ai.yaml` | AI settings | Provider configs, models, features |
| `config/local.yaml` | Local dev | Local DB/Redis, debug settings |
| `config/test.yaml` | Staging | GCP test resources |
| `config/production.yaml` | Production | GCP prod resources, security |
| `.env` | Secrets | API keys, passwords, JWT secret |
| `.env.example` | Template | Example of what .env should contain |

## Common Scenarios

### Local Development with Docker

1. **Copy .env.example to .env**
   ```bash
   cp .env.example .env
   ```

2. **Add your secrets to .env**
   ```bash
   JWT_SECRET_KEY=your-secret
   GEMINI_API_KEY=your-key
   ```

3. **Start services**
   ```bash
   docker-compose up
   ```

**What happens:**
- `APP_ENV=local` is set in docker-compose.yml
- Loads `config/local.yaml` for settings
- Loads `config/ai.yaml` for AI config
- Loads `.env` for secrets
- Overrides DATABASE_URL and REDIS_URL for Docker networking

### Local Development without Docker

1. **Set environment**
   ```bash
   export APP_ENV=local
   ```

2. **Create .env with secrets**
   ```bash
   JWT_SECRET_KEY=your-secret
   GEMINI_API_KEY=your-key
   DATABASE_URL=postgresql://postgres:postgres@localhost:5432/holdingspulse
   REDIS_URL=redis://localhost:6379/0
   ```

3. **Run application**
   ```bash
   uvicorn app.main:app --reload
   ```

### GCP Test Environment

1. **Set environment variable**
   ```bash
   export APP_ENV=test
   ```

2. **Secrets in GCP Secret Manager**
   - `jwt_secret_key`
   - `gemini_api_key`
   - `database_password`

3. **Deploy**
   ```bash
   gcloud run deploy --set-env-vars APP_ENV=test
   ```

**What happens:**
- Loads `config/test.yaml`
- Loads `config/ai.yaml`
- Fetches secrets from Secret Manager
- Uses Cloud SQL and Memorystore

### GCP Production

Same as test, but:
```bash
export APP_ENV=production
```
Loads `config/production.yaml` with production settings.

## Accessing Configuration in Code

```python
from app.config import settings

# Current environment
print(settings.environment)  # "local", "test", or "production"

# Database
db = settings.db
print(db.host)      # From YAML
print(db.port)      # From YAML
print(db.url)       # Computed property

# Redis
redis = settings.redis
print(redis.url)    # Computed property

# AI
ai = settings.ai
print(ai.provider)         # From ai.yaml
print(ai.gemini_model)     # From ai.yaml
print(ai.rate_limit_per_minute)  # From ai.yaml

# Secrets (from environment)
print(settings.gemini_api_key)
print(settings.jwt_secret_key)
```

## Environment Variable Overrides

You can override any YAML setting with environment variables:

```bash
# Override database host
export DATABASE_HOST=custom-host

# Override AI provider
export AI_PROVIDER=openai

# Override rate limit
export RATE_LIMIT_REQUESTS_PER_MINUTE=100
```

## Docker Compose Specifics

The `docker-compose.yml` file:

1. **Sets `APP_ENV=local`** automatically
2. **Loads `.env`** for secrets
3. **Overrides** DATABASE_URL and REDIS_URL for Docker networking
4. **Mounts** `./config` directory as read-only

This means:
- ✅ You still need `.env` for secrets
- ✅ Settings come from `config/local.yaml`
- ✅ Database/Redis URLs are overridden for Docker

## Troubleshooting

### "Config file not found"
- Ensure `config/` directory exists
- Check that `config/{environment}.yaml` exists
- Verify `APP_ENV` is set correctly

### "Secret not found"
- Check `.env` file exists and has the secret
- For GCP, verify secret exists in Secret Manager
- Ensure service account has access

### "Wrong environment loaded"
- Check `APP_ENV` environment variable
- Default is `local` if not set
- In docker-compose, it's set automatically

### "Database connection failed"
- In Docker: Use `db` as hostname (not `localhost`)
- Outside Docker: Use `localhost`
- Check DATABASE_URL override if needed

## Migration from Old System

If you have old code using settings directly:

**Before:**
```python
from app.config import settings
print(settings.database_url)
```

**After:**
```python
from app.config import settings
print(settings.db.url)  # Now a property
```

## Best Practices

1. ✅ **Never commit `.env`** to git
2. ✅ **Keep `.env.example` updated** as template
3. ✅ **Use YAML for structure**, env vars for secrets
4. ✅ **Document changes** in config/README.md
5. ✅ **Test locally** before deploying to GCP
6. ✅ **Use Secret Manager** in production
7. ✅ **Set APP_ENV** explicitly in deployments
