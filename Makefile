# FinAI Fraud Detection - Makefile
# Convenient commands for Docker operations

.PHONY: help build up down logs clean restart ps test shell-backend shell-frontend shell-db

# Default target
help:
	@echo "FinAI Fraud Detection - Docker Commands"
	@echo "========================================"
	@echo ""
	@echo "Production Commands:"
	@echo "  make build          - Build all Docker images"
	@echo "  make up             - Start all services"
	@echo "  make down           - Stop all services"
	@echo "  make restart        - Restart all services"
	@echo "  make logs           - View logs from all services"
	@echo "  make ps             - List running containers"
	@echo "  make clean          - Remove containers, volumes, and images"
	@echo ""
	@echo "Development Commands:"
	@echo "  make dev-up         - Start development environment"
	@echo "  make dev-down       - Stop development environment"
	@echo "  make dev-logs       - View development logs"
	@echo ""
	@echo "Database Commands:"
	@echo "  make db-shell       - Open PostgreSQL shell"
	@echo "  make db-backup      - Backup database"
	@echo "  make db-restore     - Restore database from backup"
	@echo ""
	@echo "Utility Commands:"
	@echo "  make shell-backend  - Open shell in backend container"
	@echo "  make shell-frontend - Open shell in frontend container"
	@echo "  make test           - Run tests"
	@echo "  make lint           - Run linters"

# Production commands
build:
	@echo "Building Docker images..."
	docker-compose build

up:
	@echo "Starting services..."
	docker-compose up -d
	@echo "Services started! Access:"
	@echo "  Frontend: http://localhost"
	@echo "  Backend:  http://localhost:8000"
	@echo "  API Docs: http://localhost:8000/docs"

down:
	@echo "Stopping services..."
	docker-compose down

restart:
	@echo "Restarting services..."
	docker-compose restart

logs:
	docker-compose logs -f

ps:
	docker-compose ps

clean:
	@echo "Cleaning up Docker resources..."
	docker-compose down -v --rmi all
	@echo "Cleanup complete!"

# Development commands
dev-up:
	@echo "Starting development environment..."
	docker-compose -f docker-compose.dev.yml up -d
	@echo "Development environment started!"
	@echo "  Frontend: http://localhost:5173"
	@echo "  Backend:  http://localhost:8000"

dev-down:
	@echo "Stopping development environment..."
	docker-compose -f docker-compose.dev.yml down

dev-logs:
	docker-compose -f docker-compose.dev.yml logs -f

dev-restart:
	@echo "Restarting development environment..."
	docker-compose -f docker-compose.dev.yml restart

# Database commands
db-shell:
	@echo "Opening PostgreSQL shell..."
	docker-compose exec postgres psql -U postgres -d VH_Hack

db-backup:
	@echo "Backing up database..."
	docker-compose exec postgres pg_dump -U postgres VH_Hack > backup_$$(date +%Y%m%d_%H%M%S).sql
	@echo "Backup complete!"

db-restore:
	@echo "Restoring database from backup..."
	@read -p "Enter backup file name: " backup; \
	docker-compose exec -T postgres psql -U postgres VH_Hack < $$backup
	@echo "Restore complete!"

# Shell access
shell-backend:
	@echo "Opening backend container shell..."
	docker-compose exec backend /bin/bash

shell-frontend:
	@echo "Opening frontend container shell..."
	docker-compose exec frontend /bin/sh

shell-db:
	@echo "Opening database container shell..."
	docker-compose exec postgres /bin/bash

# Testing
test:
	@echo "Running tests..."
	docker-compose exec backend pytest backend/tests/ -v

test-coverage:
	@echo "Running tests with coverage..."
	docker-compose exec backend pytest backend/tests/ --cov=backend --cov-report=html

# Linting
lint:
	@echo "Running linters..."
	docker-compose exec backend flake8 backend/
	docker-compose exec backend black --check backend/

lint-fix:
	@echo "Fixing lint issues..."
	docker-compose exec backend black backend/

# Health checks
health:
	@echo "Checking service health..."
	@curl -f http://localhost:8000/health && echo "✓ Backend healthy" || echo "✗ Backend unhealthy"
	@curl -f http://localhost/ && echo "✓ Frontend healthy" || echo "✗ Frontend unhealthy"

# View specific service logs
logs-backend:
	docker-compose logs -f backend

logs-frontend:
	docker-compose logs -f frontend

logs-db:
	docker-compose logs -f postgres
