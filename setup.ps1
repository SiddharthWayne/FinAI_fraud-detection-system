# FinAI Fraud Detection - Setup Script (PowerShell)
# This script automates the initial setup process for Windows

$ErrorActionPreference = "Stop"

Write-Host "🛡️  FinAI Fraud Detection - Setup Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if Python is installed
Write-Host "📋 Checking prerequisites..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    Write-Host "✓ Python found: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Python 3 is not installed. Please install Python 3.10+" -ForegroundColor Red
    exit 1
}

# Check if Node.js is installed
try {
    $nodeVersion = node --version 2>&1
    Write-Host "✓ Node.js found: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Node.js is not installed. Please install Node.js 18+" -ForegroundColor Red
    exit 1
}

# Check if PostgreSQL is installed
try {
    $pgVersion = psql --version 2>&1
    Write-Host "✓ PostgreSQL found: $pgVersion" -ForegroundColor Green
} catch {
    Write-Host "⚠️  PostgreSQL client not found. Please install PostgreSQL 14+" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "🔧 Setting up backend..." -ForegroundColor Yellow

# Create virtual environment
if (-not (Test-Path "venv")) {
    Write-Host "Creating Python virtual environment..."
    python -m venv venv
    Write-Host "✓ Virtual environment created" -ForegroundColor Green
} else {
    Write-Host "Virtual environment already exists" -ForegroundColor Yellow
}

# Activate virtual environment
Write-Host "Activating virtual environment..."
& .\venv\Scripts\Activate.ps1

# Install Python dependencies
Write-Host "Installing Python dependencies..."
python -m pip install --upgrade pip
pip install -r backend/requirements.txt
Write-Host "✓ Python dependencies installed" -ForegroundColor Green

Write-Host ""
Write-Host "🎨 Setting up frontend..." -ForegroundColor Yellow

# Install frontend dependencies
Set-Location frontend/sentinel-ai
if (-not (Test-Path "node_modules")) {
    Write-Host "Installing Node.js dependencies..."
    npm install
    Write-Host "✓ Node.js dependencies installed" -ForegroundColor Green
} else {
    Write-Host "Node modules already installed" -ForegroundColor Yellow
}
Set-Location ../..

Write-Host ""
Write-Host "⚙️  Setting up environment..." -ForegroundColor Yellow

# Create .env file if it doesn't exist
if (-not (Test-Path ".env")) {
    Copy-Item .env.example .env
    Write-Host "✓ .env file created from template" -ForegroundColor Green
    Write-Host "⚠️  Please edit .env and add your API keys and database credentials" -ForegroundColor Yellow
} else {
    Write-Host ".env file already exists" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "📊 Database setup..." -ForegroundColor Yellow
Write-Host "Please run the following commands manually:" -ForegroundColor Yellow
Write-Host ""
Write-Host "  1. Create database:"
Write-Host "     createdb VH_Hack"
Write-Host ""
Write-Host "  2. Create schema:"
Write-Host "     psql -d VH_Hack -f backend/database/schema.sql"
Write-Host ""
Write-Host "  3. Load data (update paths in load_data.sql first):"
Write-Host "     psql -d VH_Hack -f backend/database/load_data.sql"
Write-Host ""

Write-Host ""
Write-Host "✅ Setup complete!" -ForegroundColor Green
Write-Host ""
Write-Host "📝 Next steps:" -ForegroundColor Cyan
Write-Host "  1. Edit .env file with your credentials"
Write-Host "  2. Setup PostgreSQL database (see above)"
Write-Host "  3. Run backend:"
Write-Host "     cd backend"
Write-Host "     uvicorn app.main:api --reload"
Write-Host "  4. Run frontend (in new terminal):"
Write-Host "     cd frontend/sentinel-ai"
Write-Host "     npm run dev"
Write-Host ""
Write-Host "🌐 Access the application:" -ForegroundColor Cyan
Write-Host "  Frontend: http://localhost:5173"
Write-Host "  Backend:  http://localhost:8000"
Write-Host "  API Docs: http://localhost:8000/docs"
Write-Host ""
Write-Host "📖 For more information, see README.md" -ForegroundColor Cyan
Write-Host ""
