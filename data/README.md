# Data Directory

This directory contains the CSV data files used by the FinAI fraud detection system.

## Files

### 1. db1_live_transactions_clean.csv
**Description:** Live transaction stream data for real-time monitoring.

**Columns:**
- `transaction_id`: Unique transaction identifier
- `timestamp`: Transaction timestamp
- `user_id`: User identifier
- `sender_account`: Sender account number
- `amount`: Transaction amount (formatted as $X,XXX.XX)
- `origin_ip`: IP address of transaction origin
- `device_id`: Device identifier
- `destination_account`: Destination account number
- `location`: Geographic location (City, Country)

**Usage:** Loaded into `live_transcation` table for streaming.

---

### 2. db2_transaction_history_clean.csv
**Description:** Historical transaction data for pattern analysis and ML training.

**Columns:** Same as db1_live_transactions_clean.csv

**Usage:** 
- Loaded into `transaction_history` table
- Used for calculating user statistics (mean, std)
- Training data for Isolation Forest model

---

### 3. db3_watchlist.csv
**Description:** Compliance watchlist of flagged entities.

**Columns:**
- `entity_type`: Type of entity (IP, ACCOUNT, LOCATION, USER)
- `entity_value`: The actual value to watch for
- `risk_level`: Risk severity (LOW, MEDIUM, HIGH, CRITICAL)
- `reason`: Explanation for watchlist inclusion

**Usage:** Loaded into `watchlist` table for compliance checks.

---

## Data Loading

### Method 1: Using SQL Script
```bash
# Update paths in backend/database/load_data.sql first
psql -d VH_Hack -f backend/database/load_data.sql
```

### Method 2: Using Python
```python
import pandas as pd
from backend.database.connection import get_db_connection

# Load live transactions
df = pd.read_csv('data/db1_live_transactions_clean.csv')
with get_db_connection() as conn:
    df.to_sql('live_transcation', conn, if_exists='append', index=False)
```

---

## Data Privacy & Security

⚠️ **IMPORTANT:** 
- These CSV files contain sensitive financial data
- **DO NOT** commit actual production data to version control
- Use anonymized/synthetic data for development
- Add `*.csv` to `.gitignore` (except sample files)

---

## Sample Data

For testing purposes, you can create sample data:

```python
import pandas as pd
import random
from datetime import datetime, timedelta

# Generate sample transactions
data = []
for i in range(100):
    data.append({
        'transaction_id': f'TXN-SAMPLE-{i:04d}',
        'timestamp': datetime.now() - timedelta(hours=random.randint(0, 720)),
        'user_id': f'USR-{random.randint(1, 50):03d}',
        'sender_account': f'ACC-{random.randint(1000, 9999)}',
        'amount': f'${random.randint(10, 5000)}.{random.randint(0, 99):02d}',
        'origin_ip': f'192.168.{random.randint(1, 255)}.{random.randint(1, 255)}',
        'device_id': f'DEV-{random.choice(["IOS", "AND", "WEB"])}-{random.randint(100, 999)}',
        'destination_account': f'ACC-{random.randint(1000, 9999)}',
        'location': random.choice(['New York, USA', 'London, UK', 'Tokyo, Japan'])
    })

df = pd.DataFrame(data)
df.to_csv('data/samples/sample_transactions.csv', index=False)
```

---

## Data Schema

### Transaction Schema
```sql
CREATE TABLE live_transcation (
    transaction_id TEXT PRIMARY KEY,
    timestamp TIMESTAMP NOT NULL,
    user_id TEXT NOT NULL,
    sender_account TEXT NOT NULL,
    amount TEXT NOT NULL,
    origin_ip TEXT NOT NULL,
    device_id TEXT NOT NULL,
    destination_account TEXT NOT NULL,
    location TEXT NOT NULL
);
```

### Watchlist Schema
```sql
CREATE TABLE watchlist (
    id SERIAL PRIMARY KEY,
    entity_type TEXT NOT NULL,
    entity_value TEXT NOT NULL,
    risk_level TEXT NOT NULL,
    reason TEXT,
    UNIQUE(entity_type, entity_value)
);
```

---

## Data Maintenance

### Archiving Old Data
```sql
-- Archive transactions older than 90 days
INSERT INTO transaction_archive 
SELECT * FROM live_transcation 
WHERE timestamp < NOW() - INTERVAL '90 days';

DELETE FROM live_transcation 
WHERE timestamp < NOW() - INTERVAL '90 days';
```

### Data Cleanup
```sql
-- Remove duplicate transactions
DELETE FROM live_transcation a USING live_transcation b
WHERE a.transaction_id = b.transaction_id 
AND a.ctid < b.ctid;
```

---

For questions about data format or loading issues, please open an issue on GitHub.
