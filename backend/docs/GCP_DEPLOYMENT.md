# GCP Deployment Guide

This guide covers deploying HoldingsPulse to Google Cloud Platform with proper configuration management.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                      Google Cloud Platform                   │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────┐      ┌──────────────┐                     │
│  │  Cloud Run   │      │  App Engine  │  (Choose one)       │
│  │  (FastAPI)   │      │  (FastAPI)   │                     │
│  └──────┬───────┘      └──────┬───────┘                     │
│         │                     │                              │
│         ├─────────────────────┴──────────────┐              │
│         │                                     │              │
│  ┌──────▼──────┐  ┌────────────┐  ┌─────────▼────────┐    │
│  │  Cloud SQL  │  │ Memorystore│  │ Secret Manager   │    │
│  │ (PostgreSQL)│  │  (Redis)   │  │   (Secrets)      │    │
│  └─────────────┘  └────────────┘  └──────────────────┘    │
│                                                               │
│  ┌─────────────┐  ┌────────────┐  ┌──────────────────┐    │
│  │Cloud Storage│  │  Cloud CDN │  │ Cloud Monitoring │    │
│  │  (Assets)   │  │  (Static)  │  │    (Logs/Metrics)│    │
│  └─────────────┘  └────────────┘  └──────────────────┘    │
└─────────────────────────────────────────────────────────────┘
```

## Prerequisites

1. **GCP Account** with billing enabled
2. **gcloud CLI** installed and configured
3. **Project created** in GCP Console

```bash
# Install gcloud CLI
curl https://sdk.cloud.google.com | bash

# Initialize and login
gcloud init
gcloud auth login

# Set project
gcloud config set project YOUR_PROJECT_ID
```

## Step 1: Enable Required APIs

```bash
# Enable all required GCP services
gcloud services enable \
  run.googleapis.com \
  sql-component.googleapis.com \
  sqladmin.googleapis.com \
  redis.googleapis.com \
  secretmanager.googleapis.com \
  cloudscheduler.googleapis.com \
  cloudbuild.googleapis.com \
  artifactregistry.googleapis.com \
  logging.googleapis.com \
  monitoring.googleapis.com
```

## Step 2: Create Cloud SQL Instance

```bash
# Create PostgreSQL instance
gcloud sql instances create holdingspulse-db \
  --database-version=POSTGRES_15 \
  --tier=db-f1-micro \
  --region=us-central1 \
  --root-password=CHANGE_ME \
  --backup-start-time=03:00 \
  --enable-bin-log \
  --maintenance-window-day=SUN \
  --maintenance-window-hour=4

# Create database
gcloud sql databases create holdingspulse_prod \
  --instance=holdingspulse-db

# Create user
gcloud sql users create holdingspulse_user \
  --instance=holdingspulse-db \
  --password=CHANGE_ME
```

**For Production (High Availability):**
```bash
gcloud sql instances create holdingspulse-db-prod \
  --database-version=POSTGRES_15 \
  --tier=db-custom-2-8192 \
  --region=us-central1 \
  --availability-type=REGIONAL \
  --backup-start-time=03:00 \
  --enable-bin-log \
  --maintenance-window-day=SUN \
  --maintenance-window-hour=4
```

## Step 3: Create Memorystore (Redis)

```bash
# Create Redis instance
gcloud redis instances create holdingspulse-redis \
  --size=1 \
  --region=us-central1 \
  --redis-version=redis_7_0 \
  --tier=basic

# Get connection info
gcloud redis instances describe holdingspulse-redis \
  --region=us-central1 \
  --format="get(host,port)"
```

## Step 4: Store Secrets in Secret Manager

```bash
# Create secrets
echo -n "your-jwt-secret-here" | \
  gcloud secrets create jwt_secret_key --data-file=-

echo -n "your-gemini-api-key" | \
  gcloud secrets create gemini_api_key --data-file=-

echo -n "your-db-password" | \
  gcloud secrets create database_password --data-file=-

echo -n "your-stripe-key" | \
  gcloud secrets create stripe_secret_key --data-file=-

# Grant access to Cloud Run service account
PROJECT_NUMBER=$(gcloud projects describe YOUR_PROJECT_ID --format="value(projectNumber)")
SERVICE_ACCOUNT="${PROJECT_NUMBER}-compute@developer.gserviceaccount.com"

gcloud secrets add-iam-policy-binding jwt_secret_key \
  --member="serviceAccount:${SERVICE_ACCOUNT}" \
  --role="roles/secretmanager.secretAccessor"

# Repeat for all secrets...
```

## Step 5: Update Configuration Files

### Update `config/production.yaml`

Replace placeholders with actual values:

```yaml
database:
  host: /cloudsql/YOUR_PROJECT_ID:us-central1:holdingspulse-db
  name: holdingspulse_prod
  user: holdingspulse_user

redis:
  host: 10.x.x.x  # From step 3

gcp:
  project_id: YOUR_PROJECT_ID
  cloud_sql:
    instance_connection_name: YOUR_PROJECT_ID:us-central1:holdingspulse-db
```

## Step 6: Build and Deploy to Cloud Run

### Create Dockerfile (if not exists)

```dockerfile
FROM python:3.11-slim

WORKDIR /app

# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application
COPY . .

# Expose port
EXPOSE 8080

# Run with gunicorn
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080"]
```

### Build and Deploy

```bash
# Build container
gcloud builds submit --tag gcr.io/YOUR_PROJECT_ID/holdingspulse-api

# Deploy to Cloud Run
gcloud run deploy holdingspulse-api \
  --image gcr.io/YOUR_PROJECT_ID/holdingspulse-api \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated \
  --set-env-vars APP_ENV=production \
  --add-cloudsql-instances YOUR_PROJECT_ID:us-central1:holdingspulse-db \
  --set-secrets=JWT_SECRET_KEY=jwt_secret_key:latest,GEMINI_API_KEY=gemini_api_key:latest,DATABASE_PASSWORD=database_password:latest \
  --memory 2Gi \
  --cpu 2 \
  --timeout 300 \
  --max-instances 10 \
  --min-instances 1
```

## Step 7: Run Database Migrations

```bash
# Connect to Cloud SQL via proxy
cloud_sql_proxy -instances=YOUR_PROJECT_ID:us-central1:holdingspulse-db=tcp:5432 &

# Run migrations
cd backend
alembic upgrade head
```

## Step 8: Set up Cloud Scheduler (for Celery tasks)

```bash
# Create scheduler job for periodic tasks
gcloud scheduler jobs create http data-ingestion \
  --schedule="0 */6 * * *" \
  --uri="https://YOUR_CLOUD_RUN_URL/api/tasks/ingest" \
  --http-method=POST \
  --oidc-service-account-email=YOUR_SERVICE_ACCOUNT
```

## Environment-Specific Deployment

### Test/Staging

```bash
# Deploy to test environment
gcloud run deploy holdingspulse-api-test \
  --image gcr.io/YOUR_PROJECT_ID/holdingspulse-api \
  --set-env-vars APP_ENV=test \
  --region us-central1
```

### Production

```bash
# Deploy to production with traffic migration
gcloud run deploy holdingspulse-api \
  --image gcr.io/YOUR_PROJECT_ID/holdingspulse-api \
  --set-env-vars APP_ENV=production \
  --region us-central1 \
  --no-traffic  # Deploy without traffic first

# Gradually migrate traffic
gcloud run services update-traffic holdingspulse-api \
  --to-revisions LATEST=10  # 10% traffic to new version

# If successful, migrate all traffic
gcloud run services update-traffic holdingspulse-api \
  --to-latest
```

## Monitoring and Logging

### View Logs

```bash
# Cloud Run logs
gcloud run services logs read holdingspulse-api \
  --region us-central1 \
  --limit 50

# Cloud SQL logs
gcloud sql operations list --instance=holdingspulse-db
```

### Set up Alerts

```bash
# Create alert for high error rate
gcloud alpha monitoring policies create \
  --notification-channels=YOUR_CHANNEL_ID \
  --display-name="High Error Rate" \
  --condition-display-name="Error rate > 5%" \
  --condition-threshold-value=0.05
```

## CI/CD with Cloud Build

Create `cloudbuild.yaml`:

```yaml
steps:
  # Build
  - name: 'gcr.io/cloud-builders/docker'
    args: ['build', '-t', 'gcr.io/$PROJECT_ID/holdingspulse-api', '.']
  
  # Push
  - name: 'gcr.io/cloud-builders/docker'
    args: ['push', 'gcr.io/$PROJECT_ID/holdingspulse-api']
  
  # Deploy
  - name: 'gcr.io/google.com/cloudsdktool/cloud-sdk'
    entrypoint: gcloud
    args:
      - 'run'
      - 'deploy'
      - 'holdingspulse-api'
      - '--image=gcr.io/$PROJECT_ID/holdingspulse-api'
      - '--region=us-central1'
      - '--platform=managed'
      - '--set-env-vars=APP_ENV=production'

images:
  - 'gcr.io/$PROJECT_ID/holdingspulse-api'
```

## Cost Optimization

1. **Use Cloud Run** instead of App Engine (pay per request)
2. **Enable autoscaling** with min instances = 0 for dev
3. **Use Cloud SQL proxy** instead of public IP
4. **Set up budget alerts**

```bash
gcloud billing budgets create \
  --billing-account=YOUR_BILLING_ACCOUNT \
  --display-name="HoldingsPulse Budget" \
  --budget-amount=100USD
```

## Security Best Practices

1. ✅ Use Secret Manager for all secrets
2. ✅ Enable Cloud Armor for DDoS protection
3. ✅ Use VPC for private networking
4. ✅ Enable Cloud SQL SSL connections
5. ✅ Set up IAM roles properly
6. ✅ Enable audit logging

## Troubleshooting

### Connection Issues

```bash
# Test Cloud SQL connection
gcloud sql connect holdingspulse-db --user=holdingspulse_user

# Test Redis connection
gcloud redis instances describe holdingspulse-redis --region=us-central1
```

### Check Service Health

```bash
# Cloud Run service status
gcloud run services describe holdingspulse-api --region=us-central1

# View recent errors
gcloud run services logs read holdingspulse-api --region=us-central1 --filter="severity>=ERROR"
```

## Rollback

```bash
# List revisions
gcloud run revisions list --service=holdingspulse-api --region=us-central1

# Rollback to previous revision
gcloud run services update-traffic holdingspulse-api \
  --to-revisions=REVISION_NAME=100 \
  --region=us-central1
```
