# 🚀 Quick Start Guide

Get FinAI up and running in 5 minutes!

## Prerequisites

- ✅ Python 3.10+
- ✅ Node.js 18+
- ✅ PostgreSQL 14+
- ✅ Google Gemini API Key ([Get one here](https://makersuite.google.com/app/apikey))

---

## Option 1: Automated Setup (Recommended)

### Windows
```powershell
.\setup.ps1
```

### Linux/Mac
```bash
chmod +x setup.sh
./setup.sh
```

Then follow the on-screen instructions!

---

## Option 2: Manual Setup

### Step 1: Backend Setup (2 minutes)

```bash
# Create virtual environment
python -m venv venv

# Activate it
# Windows:
venv\Scripts\activate
# Linux/Mac:
source venv/bin/activate

# Install dependencies
pip install -r backend/requirements.txt
```

### Step 2: Frontend Setup (2 minutes)

```bash
cd frontend/sentinel-ai
npm install
cd ../..
```

### Step 3: Environment Configuration (1 minute)

```bash
# Copy template
cp .env.example .env

# Edit .env and add:
# - GEMINI_API_KEY=your_key_here
# - PGPASSWORD=your_postgres_password
```

### Step 4: Database Setup (2 minutes)

```bash
# Create database
createdb VH_Hack

# Create schema
psql -d VH_Hack -f backend/database/schema.sql

# Load data (update paths in load_data.sql first!)
# Edit backend/database/load_data.sql to fix CSV paths
psql -d VH_Hack -f backend/database/load_data.sql
```

### Step 5: Run Application (30 seconds)

**Terminal 1 - Backend:**
```bash
cd backend
uvicorn app.main:api --reload --port 8000
```

**Terminal 2 - Frontend:**
```bash
cd frontend/sentinel-ai
npm run dev
```

---

## 🌐 Access the Application

- **Frontend**: http://localhost:5173
- **Backend API**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs (Interactive Swagger UI)

---

## 🎯 First Steps in the App

1. **Get Started Page** (http://localhost:5173)
   - Click "Get Started" button

2. **Live Monitoring** (http://localhost:5173/monitoring)
   - See transactions streaming in real-time
   - Click "Investigate" on any transaction

3. **Investigation View**
   - View risk scores and metrics
   - Read AI agent analysis
   - Make a decision (Block/Escalate/No risk/Monitor)

4. **Audit Logs** (http://localhost:5173/logs)
   - Review all past decisions
   - View investigation details

---

## 🧪 Test the API

### Using curl:

```bash
# Get transactions
curl http://localhost:8000/stream_transactions?batch_size=3

# Investigate a transaction (replace TXN-ID with actual ID)
curl -X POST http://localhost:8000/investigate/TXN-2024-001
```

### Using the Interactive Docs:

1. Go to http://localhost:8000/docs
2. Click on any endpoint
3. Click "Try it out"
4. Fill in parameters
5. Click "Execute"

---

## 🐛 Troubleshooting

### Backend won't start

**Error: "GEMINI_API_KEY is required"**
```bash
# Solution: Add API key to .env file
echo "GEMINI_API_KEY=your_key_here" >> .env
```

**Error: "Database connection failed"**
```bash
# Solution: Check PostgreSQL is running
# Windows:
net start postgresql-x64-14
# Linux:
sudo systemctl start postgresql
# Mac:
brew services start postgresql
```

### Frontend won't start

**Error: "Cannot find module"**
```bash
# Solution: Reinstall dependencies
cd frontend/sentinel-ai
rm -rf node_modules
npm install
```

### Database errors

**Error: "relation does not exist"**
```bash
# Solution: Run schema creation
psql -d VH_Hack -f backend/database/schema.sql
```

**Error: "No such file or directory" (loading data)**
```bash
# Solution: Update paths in load_data.sql
# Edit backend/database/load_data.sql
# Change paths to absolute paths of your CSV files
```

---

## 📊 Verify Everything Works

### 1. Check Backend Health
```bash
curl http://localhost:8000/health
# Should return: {"status":"healthy","database":"connected"}
```

### 2. Check Database
```bash
psql -d VH_Hack -c "SELECT COUNT(*) FROM live_transcation;"
# Should return a number > 0
```

### 3. Check Frontend
- Open http://localhost:5173
- Should see "Get Started" page
- No console errors in browser DevTools

---

## 🎓 Learn More

- **Full Documentation**: [README.md](README.md)
- **API Reference**: [docs/API.md](docs/API.md)
- **Architecture**: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- **Deployment**: [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md)
- **Project Overview**: [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)

---

## 💡 Pro Tips

1. **Use the API Docs**: http://localhost:8000/docs is your friend!
2. **Check Logs**: Backend logs show what's happening
3. **Browser DevTools**: F12 to see frontend errors
4. **Database GUI**: Use pgAdmin or DBeaver to explore data
5. **Hot Reload**: Both backend and frontend auto-reload on changes

---

## 🆘 Still Stuck?

1. Check [RESTRUCTURING_COMPLETE.md](RESTRUCTURING_COMPLETE.md) for detailed info
2. Review error messages carefully
3. Check all prerequisites are installed
4. Verify .env file has correct values
5. Make sure PostgreSQL is running

---

## ✅ Success Checklist

- [ ] Backend running on port 8000
- [ ] Frontend running on port 5173
- [ ] Database connected
- [ ] Can see transactions in UI
- [ ] Can investigate a transaction
- [ ] AI agents return responses
- [ ] Can make decisions and see logs

---

**🎉 You're all set! Start exploring your fraud detection system!**
