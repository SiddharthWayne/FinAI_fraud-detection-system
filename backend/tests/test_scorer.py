"""
Unit Tests for Fraud Scoring Engine
"""

import pytest
import pandas as pd
import sys
import os

# Add parent directory to path
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '../..')))

from backend.core.fraud_scorer import (
    _parse_amount,
    _clamp,
    _risk_label,
    _is_round_amount,
)


class TestHelperFunctions:
    """Test utility helper functions."""
    
    def test_parse_amount(self):
        """Test amount parsing from various formats."""
        assert _parse_amount("$1,234.56") == 1234.56
        assert _parse_amount("$100") == 100.0
        assert _parse_amount("5000.00") == 5000.0
        assert _parse_amount("$999,999.99") == 999999.99
    
    def test_clamp(self):
        """Test value clamping to range."""
        assert _clamp(0.5) == 0.5
        assert _clamp(-0.5) == 0.0
        assert _clamp(1.5) == 1.0
        assert _clamp(0.0) == 0.0
        assert _clamp(1.0) == 1.0
    
    def test_risk_label(self):
        """Test risk label assignment."""
        assert _risk_label(0.85) == "CRITICAL"
        assert _risk_label(0.75) == "CRITICAL"
        assert _risk_label(0.65) == "HIGH"
        assert _risk_label(0.50) == "HIGH"
        assert _risk_label(0.35) == "MEDIUM"
        assert _risk_label(0.25) == "MEDIUM"
        assert _risk_label(0.15) == "LOW"
        assert _risk_label(0.0) == "LOW"
    
    def test_is_round_amount(self):
        """Test structured amount detection."""
        assert _is_round_amount(1000.0) is True
        assert _is_round_amount(5000.0) is True
        assert _is_round_amount(500.0) is True
        assert _is_round_amount(999.0) is True
        assert _is_round_amount(1234.56) is False
        assert _is_round_amount(100.0) is False


class TestFraudScorer:
    """Test fraud scoring logic."""
    
    @pytest.fixture
    def sample_transaction(self):
        """Sample transaction for testing."""
        return {
            "transaction_id": "TXN-TEST-001",
            "timestamp": "2024-01-15 14:30:00",
            "user_id": "USR-001",
            "sender_account": "ACC-001",
            "amount": "$500.00",
            "origin_ip": "192.168.1.1",
            "device_id": "DEV-001",
            "destination_account": "ACC-999",
            "location": "New York, USA",
            "spending_deviation_score": 0.5,
            "velocity_score": 2,
            "geo_anomaly_score": 0.1,
            "time_since_last_transaction": 24.0,
        }
    
    @pytest.fixture
    def mock_models(self):
        """Mock models dictionary for testing."""
        return {
            "user_stats": {
                "USR-001": {"mean": 450.0, "std": 100.0}
            },
            "user_senders": {
                "USR-001": {"ACC-001", "ACC-002"}
            },
            "user_last_location": {
                "USR-001": {
                    "Location": "New York, USA",
                    "Timestamp": pd.Timestamp("2024-01-14 14:30:00")
                }
            },
            "bad_ips": set(),
            "bad_accounts": set(),
            "bad_countries": set(),
            "iso_min": -0.5,
            "iso_max": 0.5,
        }
    
    def test_transaction_structure(self, sample_transaction):
        """Test that sample transaction has all required fields."""
        required_fields = [
            "transaction_id", "timestamp", "user_id", "sender_account",
            "amount", "origin_ip", "device_id", "destination_account", "location"
        ]
        for field in required_fields:
            assert field in sample_transaction


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
