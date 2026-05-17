# FinAI Architecture Documentation

## System Overview

FinAI is a real-time fraud detection system that combines traditional machine learning, rule-based heuristics, and multi-agent LLM orchestration to identify fraudulent financial transactions.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         Client Layer                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │   Browser    │  │  Mobile App  │  │  API Client  │          │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘          │
└─────────┼──────────────────┼──────────────────┼─────────────────┘
          │                  │                  │
          └──────────────────┴──────────────────┘
                             │
                    ┌────────▼────────┐
                    │   Load Balancer │
                    │   (nginx/ALB)   │
                    └────────┬────────┘
                             │
          ┌──────────────────┴──────────────────┐
          │                                     │
┌─────────▼─────────┐              ┌───────────▼──────────┐
│  Frontend (React) │              │  Backend (FastAPI)   │
│  ┌──────────────┐ │              │  ┌────────────────┐  │
│  │ Live Monitor │ │              │  │  API Endpoints │  │
│  │ Investigation│ │              │  └────────┬───────┘  │
│  │ Audit Logs   │ │              │           │          │
│  └──────────────┘ │              │  ┌────────▼───────┐  │
└───────────────────┘              │  │ Fraud Scorer   │  │
                                   │  │ (3 Layers)     │  │
                                   │  └────────┬───────┘  │
                                   │           │          │
                                   │  ┌────────▼───────┐  │
                                   │  │ LangGraph      │  │
                                   │  │ Multi-Agent    │  │
                                   │  │ Orchestration  │  │
                                   │  └────────┬───────┘  │
                                   └───────────┼──────────┘
                                               │
                    ┌──────────────────────────┼──────────────────┐
                    │                          │                  │
          ┌─────────▼─────────┐    ┌──────────▼────────┐  ┌─────▼─────┐
          │   PostgreSQL      │    │  Google Gemini    │  │  ML Model │
          │   Database        │    │  API (LLM)        │  │  (Joblib) │
          │  ┌─────────────┐  │    └───────────────────┘  └───────────┘
          │  │ Transactions│  │
          │  │ Watchlist   │  │
          │  │ Audit Logs  │  │
          │  └─────────────┘  │
          └───────────────────┘
```

## Component Details

### 1. Frontend Layer (React + TypeScript)

**Technology Stack:**
- React 18.3.1
- TypeScript 5.8.3
- Vite (build tool)
- TanStack Query (data fetching)
- Shadcn UI (component library)
- Tailwind CSS (styling)

**Key Components:**
- `LiveMonitoring.tsx`: Real-time transaction stream with 2-second polling
- `Investigation.tsx`: Detailed fraud investigation view
- `MonitoredLogs.tsx`: Audit trail of all decisions
- `AppLayout.tsx`: Main layout with navigation

**State Management:**
- TanStack Query for server state
- React hooks for local state
- No global state management (intentionally simple)

**API Communication:**
- REST API calls via `lib/api.ts`
- Polling-based updates (WebSocket upgrade possible)
- Error handling with toast notifications

---

### 2. Backend Layer (FastAPI + Python)

**Technology Stack:**
- FastAPI 0.110.0
- Python 3.10+
- Uvicorn (ASGI server)
- Pydantic (data validation)

**Architecture Pattern:** Layered Architecture

```
backend/
├── app/
│   ├── main.py          # FastAPI application & routes
│   └── config.py        # Configuration management
├── core/
│   └── fraud_scorer.py  # Business logic: fraud scoring
├── database/
│   └── connection.py    # Database utilities
└── ml/
    └── train_model.py   # ML model training
```

**API Endpoints:**
1. `GET /stream_transactions` - Transaction streaming
2. `POST /investigate/{id}` - Fraud investigation
3. `POST /monitor_log` - Decision logging
4. `GET /monitor_log` - Audit trail retrieval
5. `DELETE /monitor_log/{id}` - Log deletion

---

### 3. Fraud Detection Engine

#### Three-Layer Scoring System

**Layer A: Statistical Z-Score (25% weight)**
```python
z_score = (amount - user_mean) / user_std
score_a = clamp(abs(z_score) / 6.0, 0, 1)
```
- Compares transaction against user's historical spending
- Detects unusual amounts

**Layer B: Isolation Forest ML (35% weight)**
```python
features = [
    amount,
    spending_deviation,
    velocity,
    geo_anomaly,
    time_since_last,
    hour_of_day,
    day_of_week
]
score_b = normalize(isolation_forest.decision_function(features))
```
- Trained on 200K+ legitimate transactions
- Detects anomalous patterns
- Pre-trained model: `if_model.joblib`

**Layer C: Rule-Based Heuristics (40% weight)**
```python
rules = [
    watchlist_ip_check,
    watchlist_account_check,
    banned_country_check,
    velocity_spike_check,
    structured_amount_check,
    off_hours_check,
    geo_anomaly_check,
    unknown_sender_check,
    high_amount_check,
    impossible_travel_check
]
score_c = sum(triggered_rule_weights)
```

**Final Score:**
```python
risk_score = (0.25 × score_a) + (0.35 × score_b) + (0.40 × score_c)
```

**Risk Labels:**
- CRITICAL: ≥0.75
- HIGH: ≥0.50
- MEDIUM: ≥0.25
- LOW: <0.25

---

### 4. Multi-Agent Investigation System (LangGraph)

**Architecture:** Parallel Agent Execution with Synthesis

```
                    ┌─────────────┐
                    │   START     │
                    └──────┬──────┘
                           │
                    ┌──────▼──────┐
                    │   Fanout    │
                    └──────┬──────┘
                           │
         ┌─────────────────┼─────────────────┐
         │                 │                 │
    ┌────▼────┐      ┌─────▼─────┐    ┌─────▼─────┐
    │ Agent 1 │      │  Agent 2  │    │  Agent 3  │
    │Historian│      │  Network  │    │Compliance │
    └────┬────┘      └─────┬─────┘    └─────┬─────┘
         │                 │                 │
         └─────────────────┼─────────────────┘
                           │
                    ┌──────▼──────┐
                    │ Synthesizer │
                    └──────┬──────┘
                           │
                    ┌──────▼──────┐
                    │     END     │
                    └─────────────┘
```

**Agent 1: Historian**
- **Purpose:** Analyze user's transaction history
- **Tools:** `historian_tool(user_id)`
- **Output:** Deviation analysis (amount, device, location)
- **LLM Prompt:** "Compare live transaction vs user history; note deviations"

**Agent 2: Network Analyst**
- **Purpose:** Detect mule networks and shared entities
- **Tools:** `network_tool(origin_ip, destination_account, user_id)`
- **Output:** Shared IP/account analysis across users
- **LLM Prompt:** "Assess mule risk based on shared entities"

**Agent 3: Compliance Officer**
- **Purpose:** Validate against watchlists
- **Tools:** `compliance_tool(origin_ip, destination_account, location)`
- **Output:** Watchlist hits and risk levels
- **LLM Prompt:** "Check against watchlist; state severity"

**Synthesizer**
- **Purpose:** Combine agent findings into actionable recommendation
- **Input:** All three agent statements + transaction data
- **Output:** Executive summary with Block/Escalate/Clear recommendation
- **LLM Prompt:** "Decide Block/Escalate/Clear using agent statements"

**LLM Configuration:**
- Model: Google Gemini 2.5 Flash
- Temperature: 0.2 (low for consistency)
- Max tokens: Default
- Parallel execution: All 3 agents run simultaneously

---

### 5. Database Layer (PostgreSQL)

**Schema Design:**

```sql
-- Live transaction stream
live_transcation (
    transaction_id PK,
    timestamp,
    user_id,
    sender_account,
    amount,
    origin_ip,
    device_id,
    destination_account,
    location
)

-- Historical data for analysis
transaction_history (
    -- Same schema as live_transcation
)

-- Compliance watchlist
watchlist (
    id PK,
    entity_type,
    entity_value,
    risk_level,
    reason
)

-- Audit trail
monitoring_logs (
    id PK,
    transaction_id,
    decision,
    payload JSONB,
    created_at
)
```

**Indexes:**
- `idx_live_user_id` on `live_transcation(user_id)`
- `idx_history_timestamp` on `transaction_history(timestamp DESC)`
- `idx_watchlist_type_value` on `watchlist(entity_type, entity_value)`
- `idx_monitor_payload` GIN index on `monitoring_logs(payload)`

**Connection Management:**
- Context manager pattern for automatic cleanup
- Connection pooling (via psycopg2)
- Parameterized queries for SQL injection prevention

---

## Data Flow

### Transaction Investigation Flow

1. **User Action:** Clicks "Investigate" on transaction
2. **Frontend:** Sends `POST /investigate/{id}` request
3. **Backend:**
   - Fetches transaction from database
   - Enriches with engineered features
   - **Scoring Phase:**
     - Calculate Layer A (Z-score)
     - Calculate Layer B (Isolation Forest)
     - Calculate Layer C (Rules)
     - Combine into final risk score
   - **Agent Phase:**
     - Initialize LangGraph state
     - Execute 3 agents in parallel
     - Synthesize findings
   - Return complete investigation result
4. **Frontend:** Displays results with risk metrics and agent statements
5. **Human Decision:** User selects Block/Escalate/No risk/Monitor
6. **Audit:** Decision logged to `monitoring_logs` table

**Latency Breakdown:**
- Database query: ~50ms
- Scoring engine: ~100ms
- LLM agents (parallel): ~800-1200ms
- Total: ~1.2 seconds average

---

## Security Architecture

### Authentication & Authorization
- **Current:** No authentication (development)
- **Production:** Implement JWT-based auth or API keys

### Data Security
- Environment variables for secrets
- Parameterized SQL queries
- CORS restrictions
- Input validation via Pydantic

### Network Security
- HTTPS/TLS in production
- Rate limiting (recommended)
- Firewall rules for database access

---

## Scalability Considerations

### Horizontal Scaling
- **Frontend:** Static files on CDN
- **Backend:** Multiple FastAPI instances behind load balancer
- **Database:** Read replicas for query scaling

### Vertical Scaling
- Increase instance sizes as needed
- Monitor CPU/memory usage

### Caching Strategy
- User statistics caching (Redis)
- ML model loaded once at startup
- LRU cache for frequent queries

### Performance Optimizations
- Database connection pooling
- Batch processing for bulk investigations
- Async/await for I/O operations
- Lazy loading of ML models

---

## Monitoring & Observability

### Metrics to Track
- API response times (p50, p95, p99)
- Investigation latency
- Database query performance
- LLM API latency
- Error rates
- Throughput (transactions/second)

### Logging Strategy
- Structured logging (JSON format)
- Log levels: DEBUG, INFO, WARNING, ERROR
- Correlation IDs for request tracing
- Sensitive data masking

### Health Checks
- `/health` endpoint for load balancer
- Database connectivity check
- LLM API availability check

---

## Technology Choices & Rationale

| Component | Technology | Rationale |
|-----------|-----------|-----------|
| Backend Framework | FastAPI | High performance, async support, automatic API docs |
| Frontend Framework | React | Large ecosystem, component reusability |
| Database | PostgreSQL | ACID compliance, JSONB support, mature |
| LLM Orchestration | LangGraph | State management, parallel execution |
| ML Framework | Scikit-learn | Simple, well-documented, sufficient for use case |
| Styling | Tailwind CSS | Rapid development, consistent design |
| Build Tool | Vite | Fast HMR, modern tooling |

---

## Future Enhancements

### Short-term
- [ ] WebSocket support for real-time streaming
- [ ] Authentication & authorization
- [ ] Rate limiting
- [ ] Caching layer (Redis)

### Medium-term
- [ ] Advanced ML models (XGBoost, Neural Networks)
- [ ] Real-time model retraining pipeline
- [ ] A/B testing framework for rules
- [ ] Mobile app (React Native)

### Long-term
- [ ] Graph database for network analysis (Neo4j)
- [ ] Real-time streaming with Kafka
- [ ] Federated learning for privacy
- [ ] Explainable AI dashboard

---

## References

- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [LangGraph Documentation](https://langchain-ai.github.io/langgraph/)
- [Isolation Forest Paper](https://cs.nju.edu.cn/zhouzh/zhouzh.files/publication/icdm08b.pdf)
- [Google Gemini API](https://ai.google.dev/)

---

For questions or clarifications, please open an issue on GitHub.
