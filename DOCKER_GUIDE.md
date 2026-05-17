# 🐳 Docker Deployment Guide

Complete guide for running FinAI with Docker and Docker Compose.

## 📋 Prerequisites

- Docker 20.10+
- Docker Compose 2.0+
- 4GB RAM minimum
- 10GB disk space

### Install Docker

**Windows:**
- Download [Docker Desktop for Windows](https://www.docker.com/products/docker-desktop)

**Mac:**
- Download [Docker Desktop for Mac](https://www.docker.com/products/docker-desktop)

**Linux:**
```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
```

---

## 🚀 Quick Start

### Option 1: Using Make (Recommended)

```bash
# Build and start all services
make build
make up

# View logs
make logs

# Stop services
make down
```

### Option 2: Using Docker Compose Directly

```bash
# Build and start
docker-compose up -d

# View logs
docker-compose logs -f

# Stop
docker-compose down
```

---

## 📦 What Gets Deployed

### Services

1. **PostgreSQL Database** (Port 5432)
   - Image: `postgres:14-alpine`
   - Persistent volume for data
   - Auto-initializes schema

2. **Backend API** (Port 8000)
   - Built from `backend/Dockerfile`
   - FastAPI application
   - Health checks enabled

3. **Frontend** (Port 80)
   - Built from `frontend/sentinel-ai/Dockerfile`
   - React app served by Nginx
   - Production optimized

### Networks

- `finai-network` - Bridge network connecting all services

### Volumes

- `postgres_data` - Persistent PostgreSQL data

---

## ⚙️ Configuration

### Environment Variables

Create `.env` file in project root:

```bash
# Database
PGDATABASE=VH_Hack
PGUSER=postgres
PGPASSWORD=your_secure_password_here

# API Keys
GEMINI_API_KEY=your_gemini_api_key_here

# Ports (optional)
POSTGRES_PORT=5432
BACKEND_PORT=8000
FRONTEND_PORT=80

# Debug (optional)
DEBUG=false
```

### Using .env File

```bash
# Copy template
cp .env.example .env

# Edit with your values
nano .env  # or use your favorite editor
```

---

## 🔧 Development Mode

For development with hot reload:

```bash
# Start development environment
make dev-up

# Or using docker-compose
docker-compose -f docker-compose.dev.yml up -d

# View logs
make dev-logs

# Stop
make dev-down
```

**Development Features:**
- ✅ Hot reload for backend (code changes auto-restart)
- ✅ Hot reload for frontend (instant updates)
- ✅ Source code mounted as volumes
- ✅ Debug mode enabled

**Access:**
- Frontend: http://localhost:5173
- Backend: http://localhost:8000
- API Docs: http://localhost:8000/docs

---

## 📊 Production Mode

For production deployment:

```bash
# Build images
make build

# Start services
make up

# Check health
make health
```

**Production Features:**
- ✅ Multi-stage builds (smaller images)
- ✅ Nginx for frontend (optimized serving)
- ✅ Health checks
- ✅ Restart policies
- ✅ Resource limits (can be configured)

**Access:**
- Frontend: http://localhost
- Backend: http://localhost:8000
- API Docs: http://localhost:8000/docs

---

## 🗄️ Database Management

### Access Database Shell

```bash
# Using Make
make db-shell

# Or directly
docker-compose exec postgres psql -U postgres -d VH_Hack
```

### Backup Database

```bash
# Using Make
make db-backup

# Or manually
docker-compose exec postgres pg_dump -U postgres VH_Hack > backup.sql
```

### Restore Database

```bash
# Using Make
make db-restore

# Or manually
docker-compose exec -T postgres psql -U postgres VH_Hack < backup.sql
```

### Load Initial Data

```bash
# Copy CSV files to container
docker cp data/db1_live_transactions_clean.csv finai-postgres:/data/
docker cp data/db2_transaction_history_clean.csv finai-postgres:/data/
docker cp data/db3_watchlist.csv finai-postgres:/data/

# Load data
docker-compose exec postgres psql -U postgres -d VH_Hack -c "\copy live_transcation FROM '/data/db1_live_transactions_clean.csv' WITH (FORMAT csv, HEADER);"
docker-compose exec postgres psql -U postgres -d VH_Hack -c "\copy transaction_history FROM '/data/db2_transaction_history_clean.csv' WITH (FORMAT csv, HEADER);"
docker-compose exec postgres psql -U postgres -d VH_Hack -c "\copy watchlist FROM '/data/db3_watchlist.csv' WITH (FORMAT csv, HEADER);"
```

---

## 🔍 Monitoring & Debugging

### View Logs

```bash
# All services
make logs

# Specific service
make logs-backend
make logs-frontend
make logs-db

# Or using docker-compose
docker-compose logs -f backend
```

### Check Service Status

```bash
# List running containers
make ps

# Or
docker-compose ps
```

### Health Checks

```bash
# Check all services
make health

# Manual checks
curl http://localhost:8000/health
curl http://localhost/
```

### Access Container Shell

```bash
# Backend
make shell-backend

# Frontend
make shell-frontend

# Database
make shell-db
```

---

## 🧪 Testing

### Run Tests in Container

```bash
# Using Make
make test

# With coverage
make test-coverage

# Or directly
docker-compose exec backend pytest backend/tests/ -v
```

### Run Linters

```bash
# Check code style
make lint

# Auto-fix issues
make lint-fix
```

---

## 🔄 Common Operations

### Restart Services

```bash
# All services
make restart

# Specific service
docker-compose restart backend
```

### Rebuild After Code Changes

```bash
# Rebuild and restart
make build
make restart

# Or in one command
docker-compose up -d --build
```

### View Resource Usage

```bash
# CPU, Memory, Network
docker stats

# Specific container
docker stats finai-backend
```

### Clean Up

```bash
# Stop and remove containers
make down

# Remove everything (containers, volumes, images)
make clean

# Or manually
docker-compose down -v --rmi all
```

---

## 🚢 Deployment to Cloud

### Docker Hub

```bash
# Tag images
docker tag finai-backend:latest yourusername/finai-backend:latest
docker tag finai-frontend:latest yourusername/finai-frontend:latest

# Push to Docker Hub
docker push yourusername/finai-backend:latest
docker push yourusername/finai-frontend:latest
```

### AWS ECS

```bash
# Push to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com

docker tag finai-backend:latest <account-id>.dkr.ecr.us-east-1.amazonaws.com/finai-backend:latest
docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/finai-backend:latest
```

### Google Cloud Run

```bash
# Build and push
gcloud builds submit --tag gcr.io/PROJECT_ID/finai-backend backend/
gcloud builds submit --tag gcr.io/PROJECT_ID/finai-frontend frontend/sentinel-ai/

# Deploy
gcloud run deploy finai-backend --image gcr.io/PROJECT_ID/finai-backend --platform managed
```

---

## 🐛 Troubleshooting

### Container Won't Start

**Check logs:**
```bash
docker-compose logs backend
```

**Common issues:**
- Missing environment variables → Check `.env` file
- Port already in use → Change port in `.env`
- Database not ready → Wait for health check

### Database Connection Failed

**Check database is running:**
```bash
docker-compose ps postgres
```

**Test connection:**
```bash
docker-compose exec postgres pg_isready -U postgres
```

**Check credentials:**
```bash
docker-compose exec backend env | grep PG
```

### Frontend Can't Reach Backend

**Check network:**
```bash
docker network inspect finai-network
```

**Check backend health:**
```bash
curl http://localhost:8000/health
```

**Check CORS settings:**
- Verify `CORS_ORIGINS` in backend config

### Out of Disk Space

**Check disk usage:**
```bash
docker system df
```

**Clean up:**
```bash
# Remove unused images
docker image prune -a

# Remove unused volumes
docker volume prune

# Remove everything unused
docker system prune -a --volumes
```

### Slow Performance

**Check resource usage:**
```bash
docker stats
```

**Increase Docker resources:**
- Docker Desktop → Settings → Resources
- Increase CPU and Memory allocation

---

## 📈 Performance Optimization

### Image Size Optimization

- ✅ Multi-stage builds (already implemented)
- ✅ Alpine base images (smaller)
- ✅ .dockerignore (exclude unnecessary files)

### Build Cache

```bash
# Use BuildKit for better caching
DOCKER_BUILDKIT=1 docker-compose build
```

### Resource Limits

Add to `docker-compose.yml`:

```yaml
services:
  backend:
    deploy:
      resources:
        limits:
          cpus: '2'
          memory: 2G
        reservations:
          cpus: '1'
          memory: 1G
```

---

## 🔒 Security Best Practices

### 1. Don't Commit Secrets

```bash
# Never commit .env file
echo ".env" >> .gitignore
```

### 2. Use Secrets Management

```yaml
# docker-compose.yml
services:
  backend:
    secrets:
      - gemini_api_key

secrets:
  gemini_api_key:
    file: ./secrets/gemini_api_key.txt
```

### 3. Run as Non-Root User

Add to Dockerfile:

```dockerfile
RUN adduser -D appuser
USER appuser
```

### 4. Scan Images for Vulnerabilities

```bash
# Using Docker Scout
docker scout cves finai-backend:latest

# Using Trivy
trivy image finai-backend:latest
```

---

## 📚 Makefile Commands Reference

| Command | Description |
|---------|-------------|
| `make help` | Show all available commands |
| `make build` | Build all Docker images |
| `make up` | Start all services |
| `make down` | Stop all services |
| `make restart` | Restart all services |
| `make logs` | View logs from all services |
| `make ps` | List running containers |
| `make clean` | Remove containers, volumes, images |
| `make dev-up` | Start development environment |
| `make dev-down` | Stop development environment |
| `make db-shell` | Open PostgreSQL shell |
| `make db-backup` | Backup database |
| `make db-restore` | Restore database |
| `make shell-backend` | Open backend container shell |
| `make test` | Run tests |
| `make health` | Check service health |

---

## 🎯 Next Steps

1. **Start the application:**
   ```bash
   make build && make up
   ```

2. **Load initial data:**
   ```bash
   # Follow "Load Initial Data" section above
   ```

3. **Access the application:**
   - Frontend: http://localhost
   - Backend: http://localhost:8000/docs

4. **Monitor logs:**
   ```bash
   make logs
   ```

5. **For production deployment:**
   - See [DEPLOYMENT.md](docs/DEPLOYMENT.md)

---

## 📞 Support

- **Documentation**: See [README.md](README.md)
- **Issues**: Open a GitHub issue
- **Docker Docs**: https://docs.docker.com/

---

**🐳 Happy Dockerizing!**
