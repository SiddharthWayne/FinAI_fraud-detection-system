-- FinAI Fraud Detection Database Schema
-- PostgreSQL 14+

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Drop existing tables if they exist (for clean setup)
DROP TABLE IF EXISTS monitoring_logs CASCADE;
DROP TABLE IF EXISTS watchlist CASCADE;
DROP TABLE IF EXISTS transaction_history CASCADE;
DROP TABLE IF EXISTS live_transcation CASCADE;

-- Live Transactions Table
-- Stores incoming real-time transactions for monitoring
CREATE TABLE live_transcation (
    transaction_id TEXT PRIMARY KEY,
    timestamp TIMESTAMP NOT NULL,
    user_id TEXT NOT NULL,
    sender_account TEXT NOT NULL,
    amount TEXT NOT NULL,
    origin_ip TEXT NOT NULL,
    device_id TEXT NOT NULL,
    destination_account TEXT NOT NULL,
    location TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_live_user_id ON live_transcation(user_id);
CREATE INDEX idx_live_timestamp ON live_transcation(timestamp DESC);
CREATE INDEX idx_live_origin_ip ON live_transcation(origin_ip);

-- Transaction History Table
-- Historical transaction data for pattern analysis
CREATE TABLE transaction_history (
    transaction_id TEXT PRIMARY KEY,
    timestamp TIMESTAMP NOT NULL,
    user_id TEXT NOT NULL,
    sender_account TEXT NOT NULL,
    amount TEXT NOT NULL,
    origin_ip TEXT NOT NULL,
    device_id TEXT NOT NULL,
    destination_account TEXT NOT NULL,
    location TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_history_user_id ON transaction_history(user_id);
CREATE INDEX idx_history_timestamp ON transaction_history(timestamp DESC);
CREATE INDEX idx_history_origin_ip ON transaction_history(origin_ip);
CREATE INDEX idx_history_destination ON transaction_history(destination_account);

-- Watchlist Table
-- Stores entities flagged for compliance monitoring
CREATE TABLE watchlist (
    id SERIAL PRIMARY KEY,
    entity_type TEXT NOT NULL CHECK (entity_type IN ('IP', 'ACCOUNT', 'LOCATION', 'USER')),
    entity_value TEXT NOT NULL,
    risk_level TEXT NOT NULL CHECK (risk_level IN ('LOW', 'MEDIUM', 'HIGH', 'CRITICAL')),
    reason TEXT,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(entity_type, entity_value)
);

CREATE INDEX idx_watchlist_type_value ON watchlist(entity_type, entity_value);
CREATE INDEX idx_watchlist_risk ON watchlist(risk_level);

-- Monitoring Logs Table
-- Audit trail of all fraud investigation decisions
CREATE TABLE monitoring_logs (
    id SERIAL PRIMARY KEY,
    transaction_id TEXT NOT NULL,
    decision TEXT NOT NULL CHECK (decision IN ('Block', 'Escalate', 'No risk', 'Monitor')),
    payload JSONB NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    reviewed_by TEXT,
    notes TEXT
);

CREATE INDEX idx_monitor_transaction ON monitoring_logs(transaction_id);
CREATE INDEX idx_monitor_decision ON monitoring_logs(decision);
CREATE INDEX idx_monitor_created ON monitoring_logs(created_at DESC);
CREATE INDEX idx_monitor_payload ON monitoring_logs USING GIN (payload);

-- Comments for documentation
COMMENT ON TABLE live_transcation IS 'Real-time transaction stream for fraud monitoring';
COMMENT ON TABLE transaction_history IS 'Historical transaction data for pattern analysis';
COMMENT ON TABLE watchlist IS 'Compliance watchlist for high-risk entities';
COMMENT ON TABLE monitoring_logs IS 'Audit trail of fraud investigation decisions';

-- Grant permissions (adjust as needed for your setup)
-- GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO fraud_detection_app;
-- GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO fraud_detection_app;

-- Display table counts
SELECT 
    'live_transcation' AS table_name, 
    COUNT(*) AS row_count 
FROM live_transcation
UNION ALL
SELECT 'transaction_history', COUNT(*) FROM transaction_history
UNION ALL
SELECT 'watchlist', COUNT(*) FROM watchlist
UNION ALL
SELECT 'monitoring_logs', COUNT(*) FROM monitoring_logs;
