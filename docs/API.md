# FinAI API Documentation

## Base URL
```
http://localhost:8000
```

## Authentication
Currently, the API does not require authentication. For production deployment, implement API key authentication or OAuth2.

---

## Endpoints

### 1. Stream Transactions

**Endpoint:** `GET /stream_transactions`

**Description:** Returns a batch of live transactions for real-time monitoring.

**Query Parameters:**
- `batch_size` (optional, integer): Number of transactions to return (default: 3, max: 10)

**Example Request:**
```bash
curl "http://localhost:8000/stream_transactions?batch_size=5"
```

**Example Response:**
```json
[
  {
    "Transaction_ID": "TXN-2024-001",
    "Timestamp": "2024-01-15T14:30:00",
    "User_ID": "USR-12345",
    "Sender_Account": "ACC-001",
    "Amount": "$1,234.56",
    "Origin_IP": "192.168.1.100",
    "Device_ID": "DEV-ABC-123",
    "Destination_Account": "ACC-999",
    "Location": "New York, USA"
  }
]
```

**Status Codes:**
- `200 OK`: Success
- `500 Internal Server Error`: Server error

---

### 2. Investigate Transaction

**Endpoint:** `POST /investigate/{transaction_id}`

**Description:** Performs comprehensive fraud investigation on a specific transaction using ML models and AI agents.

**Path Parameters:**
- `transaction_id` (required, string): The transaction ID to investigate

**Example Request:**
```bash
curl -X POST "http://localhost:8000/investigate/TXN-2024-001"
```

**Example Response:**
```json
{
  "transaction": {
    "Transaction_ID": "TXN-2024-001",
    "User_ID": "USR-12345",
    "Amount": "$1,234.56",
    "Location": "New York, USA",
    ...
  },
  "agent_1_statement": "User USR-12345 typically spends $450 ± $100. This $1,234 transaction is 7.8σ above mean, indicating significant deviation. Device and location match historical patterns.",
  "agent_2_statement": "Origin IP 192.168.1.100 has been used by 3 other users in the past 30 days. Destination account ACC-999 received funds from 12 distinct users, suggesting potential mule network activity.",
  "agent_3_statement": "No watchlist hits found. IP, account, and location are not flagged in compliance databases. Transaction appears clean from regulatory perspective.",
  "final_summary": "RECOMMENDATION: ESCALATE. While no direct compliance violations exist, the combination of high spending deviation (7.8σ) and network indicators (shared IP, high-activity destination) warrants senior review before approval.",
  "risk_metrics": {
    "transaction_id": "TXN-2024-001",
    "user_id": "USR-12345",
    "amount": "$1,234.56",
    "location": "New York, USA",
    "z_score": 7.8456,
    "score_a_zscore": 0.9823,
    "score_b_isoforest": 0.7234,
    "if_flagged": true,
    "score_c_rules": 0.6500,
    "risk_score": 0.7689,
    "risk_label": "CRITICAL",
    "triggered_rules": [
      "High amount ($1,234.56) is >5x user mean ($450.00)",
      "Velocity spike: 6 txns in last 60 min"
    ]
  },
  "latency_ms": 1234.56
}
```

**Status Codes:**
- `200 OK`: Investigation completed successfully
- `404 Not Found`: Transaction ID not found
- `500 Internal Server Error`: Investigation failed

---

### 3. Create Monitor Log

**Endpoint:** `POST /monitor_log`

**Description:** Records a human decision on an investigated transaction for audit trail.

**Request Body:**
```json
{
  "decision": "Block",
  "result": {
    // Full investigation result object from /investigate endpoint
  }
}
```

**Decision Values:**
- `"Block"`: Transaction blocked as fraudulent
- `"Escalate"`: Escalated to senior reviewer
- `"No risk"`: Approved as legitimate
- `"Monitor"`: Flagged for continued monitoring

**Example Request:**
```bash
curl -X POST "http://localhost:8000/monitor_log" \
  -H "Content-Type: application/json" \
  -d '{
    "decision": "Block",
    "result": { ... }
  }'
```

**Example Response:**
```json
{
  "status": "ok",
  "transaction_id": "TXN-2024-001",
  "decision": "Block"
}
```

**Status Codes:**
- `200 OK`: Decision logged successfully
- `400 Bad Request`: Invalid request body
- `500 Internal Server Error`: Failed to log decision

---

### 4. List Monitor Logs

**Endpoint:** `GET /monitor_log`

**Description:** Retrieves recent monitoring logs with decisions and investigation results.

**Query Parameters:**
- `limit` (optional, integer): Maximum number of logs to return (default: 100)

**Example Request:**
```bash
curl "http://localhost:8000/monitor_log?limit=50"
```

**Example Response:**
```json
[
  {
    "id": 123,
    "transaction_id": "TXN-2024-001",
    "decision": "Block",
    "payload": {
      // Full investigation result
    },
    "created_at": "2024-01-15T14:35:00Z"
  }
]
```

**Status Codes:**
- `200 OK`: Success
- `500 Internal Server Error`: Failed to fetch logs

---

### 5. Delete Monitor Log

**Endpoint:** `DELETE /monitor_log/{log_id}`

**Description:** Deletes a specific monitoring log entry.

**Path Parameters:**
- `log_id` (required, integer): The log entry ID to delete

**Example Request:**
```bash
curl -X DELETE "http://localhost:8000/monitor_log/123"
```

**Example Response:**
```json
{
  "status": "deleted",
  "id": 123
}
```

**Status Codes:**
- `200 OK`: Log deleted successfully
- `404 Not Found`: Log ID not found
- `500 Internal Server Error`: Failed to delete log

---

## Risk Metrics Explained

### Risk Score Components

**Score A (Z-Score)** - Weight: 25%
- Statistical deviation from user's historical spending
- Range: 0.0 (normal) to 1.0 (extreme deviation)

**Score B (Isolation Forest)** - Weight: 35%
- Machine learning anomaly detection
- Trained on 200K+ legitimate transactions
- Range: 0.0 (normal) to 1.0 (anomalous)

**Score C (Rules)** - Weight: 40%
- Rule-based heuristic boosters
- Includes watchlist checks, velocity, geo-anomaly, etc.
- Range: 0.0 (no triggers) to 1.0 (multiple triggers)

**Final Risk Score**
```
risk_score = (0.25 × score_a) + (0.35 × score_b) + (0.40 × score_c)
```

### Risk Labels

| Score Range | Label | Action |
|-------------|-------|--------|
| 0.75 - 1.00 | CRITICAL | Immediate block recommended |
| 0.50 - 0.74 | HIGH | Escalate to senior reviewer |
| 0.25 - 0.49 | MEDIUM | Manual review recommended |
| 0.00 - 0.24 | LOW | Likely legitimate |

---

## Error Responses

All error responses follow this format:

```json
{
  "detail": "Error message describing what went wrong"
}
```

Common error scenarios:
- Missing required fields: `400 Bad Request`
- Resource not found: `404 Not Found`
- Server errors: `500 Internal Server Error`

---

## Rate Limiting

Currently, no rate limiting is implemented. For production deployment, consider implementing:
- Per-IP rate limits (e.g., 100 requests/minute)
- Per-API-key rate limits
- Burst protection

---

## CORS Configuration

The API currently allows all origins (`*`) for development. For production:

1. Update `backend/app/config.py`:
```python
cors_origins: list[str] = [
    "https://yourdomain.com",
    "https://app.yourdomain.com"
]
```

2. Set environment variable:
```bash
CORS_ORIGINS=https://yourdomain.com,https://app.yourdomain.com
```

---

## WebSocket Support (Future)

For real-time streaming, consider implementing WebSocket endpoints:

```
ws://localhost:8000/ws/transactions
```

This would enable push-based updates instead of polling.
