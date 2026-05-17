#!/bin/bash
# FinAI Fraud Detection - Setup Script
# This script automates the initial setup process

set -e  # Exit on error

echo "🛡️  FinAI Fraud Detection - Setup Script"
echo "========================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Python is installed
echo "📋 Checking prerequisites..."
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}❌ Python 3 is not installed. Please install Python 3.10+${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Python 3 found${NC}"

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ Node.js is not installed. Please install Node.js 18+${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Node.js found${NC}"

# Check if PostgreSQL is installed
if ! command -v psql &> /dev/null; then
    echo -e "${YELLOW}⚠️  PostgreSQL client not found. Please install PostgreSQL 14+${NC}"
fi

echo ""
echo "🔧 Setting up backend..."

# Create virtual environment
if [ ! -d "venv" ]; then
    echo "Creating Python virtual environment..."
    python3 -m venv venv
    echo -e "${GREEN}✓ Virtual environment created${NC}"
else
    echo -e "${YELLOW}Virtual environment already exists${NC}"
fi

# Activate virtual environment
source venv/bin/activate

# Install Python dependencies
echo "Installing Python dependencies..."
pip install --upgrade pip
pip install -r backend/requirements.txt
echo -e "${GREEN}✓ Python dependencies installed${NC}"

echo ""
echo "🎨 Setting up frontend..."

# Install frontend dependencies
cd frontend/sentinel-ai
if [ ! -d "node_modules" ]; then
    echo "Installing Node.js dependencies..."
    npm install
    echo -e "${GREEN}✓ Node.js dependencies installed${NC}"
else
    echo -e "${YELLOW}Node modules already installed${NC}"
fi
cd ../..

echo ""
echo "⚙️  Setting up environment..."

# Create .env file if it doesn't exist
if [ ! -f ".env" ]; then
    cp .env.example .env
    echo -e "${GREEN}✓ .env file created from template${NC}"
    echo -e "${YELLOW}⚠️  Please edit .env and add your API keys and database credentials${NC}"
else
    echo -e "${YELLOW}.env file already exists${NC}"
fi

echo ""
echo "📊 Database setup..."
echo -e "${YELLOW}Please run the following commands manually:${NC}"
echo ""
echo "  1. Create database:"
echo "     createdb VH_Hack"
echo ""
echo "  2. Create schema:"
echo "     psql -d VH_Hack -f backend/database/schema.sql"
echo ""
echo "  3. Load data (update paths in load_data.sql first):"
echo "     psql -d VH_Hack -f backend/database/load_data.sql"
echo ""

echo ""
echo "✅ Setup complete!"
echo ""
echo "📝 Next steps:"
echo "  1. Edit .env file with your credentials"
echo "  2. Setup PostgreSQL database (see above)"
echo "  3. Run backend: cd backend && uvicorn app.main:api --reload"
echo "  4. Run frontend: cd frontend/sentinel-ai && npm run dev"
echo ""
echo "🌐 Access the application:"
echo "  Frontend: http://localhost:5173"
echo "  Backend:  http://localhost:8000"
echo "  API Docs: http://localhost:8000/docs"
echo ""
echo "📖 For more information, see README.md"
echo ""
