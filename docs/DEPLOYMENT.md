# Deployment Guide

This guide covers deploying FinAI Fraud Detection System to production environments.

## Table of Contents
1. [Pre-Deployment Checklist](#pre-deployment-checklist)
2. [Docker Deployment](#docker-deployment)
3. [Cloud Deployment](#cloud-deployment)
4. [Environment Configuration](#environment-configuration)
5. [Database Setup](#database-setup)
6. [Monitoring & Logging](#monitoring--logging)
7. [Security Hardening](#security-hardening)

---

## Pre-Deployment Checklist

- [ ] All environment variables configured in `.env`
- [ ] Database schema created and data loaded
- [ ] ML model trained and `if_model.joblib` present
- [ ] Frontend built for production (`npm run build`)
- [ ] API keys secured (not in version control)
- [ ] CORS origins configured for production domains
- [ ] Database backups configured
- [ ] Monitoring/logging solution in place
- [ ] SSL/TLS certificates obtained
- [ ] Rate limiting configured
- [ ] Security audit completed

---

## Docker Deployment

### 1. Create Dockerfile for Backend

Create `backend/Dockerfile`:

```dockerfile
FROM python:3.10-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY backend/ ./backend/
COPY .env .env

# Expose port
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# Run application
CMD ["uvicorn", "backend.app.main:api", "--host", "0.0.0.0", "--port", "8000"]
```

### 2. Create Dockerfile for Frontend

Create `frontend/sentinel-ai/Dockerfile`:

```dockerfile
FROM node:18-alpine AS builder

WORKDIR /app

# Copy package files
COPY package*.json ./
RUN npm ci

# Copy source code
COPY . .

# Build for production
RUN npm run build

# Production stage
FROM nginx:alpine

# Copy built files
COPY --from=builder /app/dist /usr/share/nginx/html

# Copy nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

### 3. Create docker-compose.yml

```yaml
version: '3.8'

services:
  postgres:
    image: postgres:14-alpine
    environment:
      POSTGRES_DB: VH_Hack
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: ${PGPASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./backend/database/schema.sql:/docker-entrypoint-initdb.d/01-schema.sql
    ports:
      - "5432:5432"
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 10s
      timeout: 5s
      retries: 5

  backend:
    build:
      context: .
      dockerfile: backend/Dockerfile
    environment:
      - PGHOST=postgres
      - PGPORT=5432
      - PGDATABASE=VH_Hack
      - PGUSER=postgres
      - PGPASSWORD=${PGPASSWORD}
      - GEMINI_API_KEY=${GEMINI_API_KEY}
    ports:
      - "8000:8000"
    depends_on:
      postgres:
        condition: service_healthy
    restart: unless-stopped

  frontend:
    build:
      context: ./frontend/sentinel-ai
      dockerfile: Dockerfile
    ports:
      - "80:80"
    depends_on:
      - backend
    restart: unless-stopped

volumes:
  postgres_data:
```

### 4. Deploy with Docker Compose

```bash
# Build and start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down

# Stop and remove volumes (WARNING: deletes data)
docker-compose down -v
```

---

## Cloud Deployment

### AWS Deployment

#### Option 1: AWS Elastic Beanstalk

1. **Install EB CLI:**
```bash
pip install awsebcli
```

2. **Initialize EB application:**
```bash
eb init -p python-3.10 finai-fraud-detection
```

3. **Create environment:**
```bash
eb create finai-production
```

4. **Set environment variables:**
```bash
eb setenv GEMINI_API_KEY=your_key PGHOST=your_rds_host PGPASSWORD=your_password
```

5. **Deploy:**
```bash
eb deploy
```

#### Option 2: AWS ECS (Fargate)

1. **Push Docker images to ECR:**
```bash
aws ecr create-repository --repository-name finai-backend
aws ecr create-repository --repository-name finai-frontend

# Build and push
docker build -t finai-backend backend/
docker tag finai-backend:latest <account-id>.dkr.ecr.<region>.amazonaws.com/finai-backend:latest
docker push <account-id>.dkr.ecr.<region>.amazonaws.com/finai-backend:latest
```

2. **Create ECS task definition** (use AWS Console or CLI)

3. **Create ECS service** with load balancer

4. **Configure RDS PostgreSQL** for database

#### Database: AWS RDS PostgreSQL

```bash
# Create RDS instance
aws rds create-db-instance \
    --db-instance-identifier finai-db \
    --db-instance-class db.t3.medium \
    --engine postgres \
    --master-username postgres \
    --master-user-password <secure-password> \
    --allocated-storage 20
```

### Google Cloud Platform (GCP)

#### Cloud Run Deployment

1. **Build and push to Container Registry:**
```bash
gcloud builds submit --tag gcr.io/PROJECT_ID/finai-backend backend/
gcloud builds submit --tag gcr.io/PROJECT_ID/finai-frontend frontend/sentinel-ai/
```

2. **Deploy to Cloud Run:**
```bash
gcloud run deploy finai-backend \
    --image gcr.io/PROJECT_ID/finai-backend \
    --platform managed \
    --region us-central1 \
    --set-env-vars GEMINI_API_KEY=your_key
```

#### Database: Cloud SQL PostgreSQL

```bash
gcloud sql instances create finai-db \
    --database-version=POSTGRES_14 \
    --tier=db-f1-micro \
    --region=us-central1
```

### Azure Deployment

#### Azure App Service

1. **Create App Service:**
```bash
az webapp create \
    --resource-group finai-rg \
    --plan finai-plan \
    --name finai-backend \
    --runtime "PYTHON:3.10"
```

2. **Configure environment:**
```bash
az webapp config appsettings set \
    --resource-group finai-rg \
    --name finai-backend \
    --settings GEMINI_API_KEY=your_key
```

3. **Deploy:**
```bash
az webapp up --name finai-backend
```

---

## Environment Configuration

### Production .env Template

```bash
# Production Configuration
DEBUG=false

# Database (use managed database service)
PGHOST=your-rds-endpoint.amazonaws.com
PGPORT=5432
PGDATABASE=VH_Hack
PGUSER=postgres
PGPASSWORD=<secure-password>

# AI/ML
GEMINI_API_KEY=<your-production-key>

# Security
SECRET_KEY=<generate-secure-random-string>
CORS_ORIGINS=https://yourdomain.com,https://app.yourdomain.com

# Monitoring
SENTRY_DSN=<your-sentry-dsn>
LOG_LEVEL=INFO
```

### Generate Secure Secret Key

```python
import secrets
print(secrets.token_urlsafe(32))
```

---

## Database Setup

### Production Database Checklist

1. **Enable SSL/TLS connections**
2. **Configure connection pooling** (use PgBouncer)
3. **Set up automated backups**
4. **Enable point-in-time recovery**
5. **Configure read replicas** for scaling
6. **Set up monitoring** (CPU, memory, connections)

### Database Migration Strategy

```bash
# Backup before migration
pg_dump -h localhost -U postgres VH_Hack > backup_$(date +%Y%m%d).sql

# Run schema updates
psql -h production-host -U postgres -d VH_Hack -f backend/database/schema.sql

# Verify migration
psql -h production-host -U postgres -d VH_Hack -c "\dt"
```

---

## Monitoring & Logging

### Application Monitoring

#### Sentry Integration

```python
# Add to backend/app/main.py
import sentry_sdk
from sentry_sdk.integrations.fastapi import FastApiIntegration

sentry_sdk.init(
    dsn=settings.sentry_dsn,
    integrations=[FastApiIntegration()],
    traces_sample_rate=0.1,
)
```

#### Prometheus Metrics

```python
# Add to requirements.txt
prometheus-fastapi-instrumentator==6.1.0

# Add to backend/app/main.py
from prometheus_fastapi_instrumentator import Instrumentator

Instrumentator().instrument(api).expose(api)
```

### Logging Configuration

```python
# backend/app/main.py
import logging
from logging.handlers import RotatingFileHandler

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        RotatingFileHandler('logs/app.log', maxBytes=10485760, backupCount=5),
        logging.StreamHandler()
    ]
)
```

### Health Check Endpoint

```python
# Add to backend/app/main.py
@api.get("/health")
async def health_check():
    """Health check endpoint for load balancers."""
    try:
        # Check database connection
        with get_db_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT 1")
        return {"status": "healthy", "database": "connected"}
    except Exception as e:
        return {"status": "unhealthy", "error": str(e)}, 503
```

---

## Security Hardening

### 1. API Security

```python
# Add rate limiting
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.util import get_remote_address

limiter = Limiter(key_func=get_remote_address)
api.state.limiter = limiter
api.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

@api.get("/stream_transactions")
@limiter.limit("100/minute")
async def stream_transactions(request: Request):
    ...
```

### 2. HTTPS/TLS

- Use Let's Encrypt for free SSL certificates
- Configure nginx/load balancer to redirect HTTP → HTTPS
- Enable HSTS headers

### 3. Database Security

- Use strong passwords (20+ characters)
- Enable SSL for database connections
- Restrict database access by IP whitelist
- Use read-only database users where possible

### 4. Secrets Management

**AWS Secrets Manager:**
```python
import boto3
import json

def get_secret(secret_name):
    client = boto3.client('secretsmanager')
    response = client.get_secret_value(SecretId=secret_name)
    return json.loads(response['SecretString'])
```

**GCP Secret Manager:**
```python
from google.cloud import secretmanager

def get_secret(project_id, secret_id):
    client = secretmanager.SecretManagerServiceClient()
    name = f"projects/{project_id}/secrets/{secret_id}/versions/latest"
    response = client.access_secret_version(request={"name": name})
    return response.payload.data.decode('UTF-8')
```

### 5. Input Validation

```python
from pydantic import BaseModel, validator

class TransactionQuery(BaseModel):
    batch_size: int = 3
    
    @validator('batch_size')
    def validate_batch_size(cls, v):
        if v < 1 or v > 10:
            raise ValueError('batch_size must be between 1 and 10')
        return v
```

---

## CI/CD Pipeline

### GitHub Actions Example

Create `.github/workflows/deploy.yml`:

```yaml
name: Deploy to Production

on:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Set up Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.10'
      - name: Install dependencies
        run: pip install -r requirements.txt
      - name: Run tests
        run: pytest backend/tests/

  deploy:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Deploy to AWS
        env:
          AWS_ACCESS_KEY_ID: ${{ secrets.AWS_ACCESS_KEY_ID }}
          AWS_SECRET_ACCESS_KEY: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
        run: |
          pip install awsebcli
          eb deploy finai-production
```

---

## Scaling Considerations

### Horizontal Scaling

- Deploy multiple backend instances behind load balancer
- Use Redis for session management (if needed)
- Implement database connection pooling

### Vertical Scaling

- Monitor resource usage (CPU, memory)
- Upgrade instance types as needed
- Optimize database queries

### Caching Strategy

```python
from functools import lru_cache

@lru_cache(maxsize=1000)
def get_user_stats(user_id: str):
    # Cache user statistics
    ...
```

---

## Rollback Strategy

1. **Keep previous Docker images tagged**
2. **Database migrations should be reversible**
3. **Use blue-green deployment** for zero-downtime
4. **Maintain backup of previous version**

```bash
# Rollback Docker deployment
docker-compose down
docker-compose up -d --force-recreate --build <previous-tag>
```

---

## Support & Troubleshooting

### Common Issues

**Issue: Database connection timeout**
- Check security group/firewall rules
- Verify database credentials
- Check connection pool settings

**Issue: High latency on /investigate**
- Monitor Gemini API response times
- Consider caching agent responses
- Optimize database queries

**Issue: Out of memory**
- Reduce batch sizes
- Implement pagination
- Increase instance memory

---

For additional support, open an issue on GitHub or contact the development team.
