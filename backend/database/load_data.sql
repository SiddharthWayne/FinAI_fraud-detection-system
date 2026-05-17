-- FinAI Data Loading Script
-- Run this after schema.sql to populate tables with CSV data
-- 
-- Usage: psql -d VH_Hack -f load_data.sql
-- 
-- NOTE: Update the file paths below to match your data location

\set ON_ERROR_STOP on

-- Clear existing data
TRUNCATE TABLE live_transcation CASCADE;
TRUNCATE TABLE transaction_history CASCADE;
TRUNCATE TABLE watchlist CASCADE;

-- Load data from CSV files
-- IMPORTANT: Update these paths to match your data directory location
\copy live_transcation(transaction_id, timestamp, user_id, sender_account, amount, origin_ip, device_id, destination_account, location) FROM 'data/db1_live_transactions_clean.csv' WITH (FORMAT csv, HEADER);
\copy transaction_history(transaction_id, timestamp, user_id, sender_account, amount, origin_ip, device_id, destination_account, location) FROM 'data/db2_transaction_history_clean.csv' WITH (FORMAT csv, HEADER);
\copy watchlist(entity_type, entity_value, risk_level, reason) FROM 'data/db3_watchlist.csv' WITH (FORMAT csv, HEADER);

SELECT 'live_transcation' AS table, COUNT(*) AS rows FROM live_transcation
UNION ALL
SELECT 'transaction_history', COUNT(*) FROM transaction_history
UNION ALL
SELECT 'watchlist', COUNT(*) FROM watchlist;
