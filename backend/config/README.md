# Configuration Directory

This directory contains YAML configuration files for different environments and services.

## Structure

```
config/
├── ai.yaml           # AI provider settings (shared across all environments)
├── local.yaml        # Local development configuration
├── test.yaml         # Test/staging environment (GCP)
├── production.yaml   # Production environment (GCP)
└── README.md         # This file
```

## Environment Selection

Set the `APP_ENV` environment variable to select the configuration:

```bash
# Local development (default)
export APP_ENV=local

# Test/staging
export APP_ENV=test

# Production
export APP_ENV=production
```

## Configuration Priority

Settings are loaded in this order (later overrides earlier):

1. **YAML files** (`config/{environment}.yaml`, `config/ai.yaml`)
2. **Environment variables** (override YAML values)
3. **GCP Secret Manager** (production secrets)

## File Descriptions

### `ai.yaml`
AI provider configuration shared across all environments:
- Provider selection (Gemini, OpenAI, Anthropic)
- Model settings and parameters
- Feature flags
- Rate limits
- Prompt configuration

### `local.yaml`
Local development settings:
- Debug mode enabled
- Local database and Redis
- Permissive CORS
- Verbose logging

### `test.yaml`
Test/staging environment in GCP:
- Cloud SQL connection
- Memorystore Redis
- Secret Manager integration
- Test Stripe keys

### `production.yaml`
Production environment in GCP:
- High availability Cloud SQL
- Production Memorystore
- Strict security settings
- Live Stripe keys
- CDN and monitoring enabled

## Secrets Management

### Local Development
Secrets are stored in `.env` file (gitignored):
```bash
GEMINI_API_KEY=your-key-here
JWT_SECRET_KEY=your-secret-here
```

### GCP (Test/Production)
Secrets are stored in **GCP Secret Manager**:
- `jwt_secret_key`
- `database_password`
- `gemini_api_key`
- `stripe_secret_key`
- etc.

Access secrets programmatically:
```python
from google.cloud import secretmanager

client = secretmanager.SecretManagerServiceClient()
secret_name = f"projects/{project_id}/secrets/{secret_id}/versions/latest"
response = client.access_secret_version(request={"name": secret_name})
secret_value = response.payload.data.decode("UTF-8")
```

## Usage in Code

```python
from app.config import settings

# Access settings
print(settings.environment)  # "local", "test", or "production"
print(settings.app_name)

# Database config
db_config = settings.db
print(db_config.url)  # Full connection string

# Redis config
redis_config = settings.redis
print(redis_config.url)

# AI config
ai_config = settings.ai
print(ai_config.provider)  # "gemini"
print(ai_config.gemini_model)  # "gemini-2.0-flash"
```

## GCP Deployment

### Cloud Run / App Engine
Set environment variable in deployment:
```bash
gcloud run deploy holdingspulse-api \
  --set-env-vars APP_ENV=production
```

### Kubernetes
Set in deployment manifest:
```yaml
env:
  - name: APP_ENV
    value: "production"
```

## Adding New Settings

1. Add to appropriate YAML file(s)
2. Update `Settings` class in `app/config.py`
3. Document in this README

## Security Notes

- ✅ **NEVER** commit `.env` files
- ✅ **NEVER** commit secrets in YAML files
- ✅ Use Secret Manager for production secrets
- ✅ Use environment variables for sensitive data
- ✅ YAML files contain structure, not secrets
