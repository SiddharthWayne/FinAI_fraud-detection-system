"""
Application Configuration
Centralized configuration management for the FinAI fraud detection system.
"""

import os
from typing import Optional
from pydantic_settings import BaseSettings
from dotenv import load_dotenv

load_dotenv()


class Settings(BaseSettings):
    """Application settings loaded from environment variables."""
    
    # API Configuration
    app_name: str = "FinAI Fraud Detection API"
    app_version: str = "1.0.0"
    debug: bool = False
    
    # Server Configuration
    host: str = "0.0.0.0"
    port: int = 8000
    
    # CORS Configuration
    cors_origins: list[str] = ["http://localhost:5173", "http://localhost:3000"]
    
    # Database Configuration
    postgres_host: str = os.getenv("PGHOST", "localhost")
    postgres_port: int = int(os.getenv("PGPORT", "5432"))
    postgres_db: str = os.getenv("PGDATABASE", "VH_Hack")
    postgres_user: str = os.getenv("PGUSER", "postgres")
    postgres_password: str = os.getenv("PGPASSWORD", "")
    
    @property
    def database_url(self) -> str:
        """Construct PostgreSQL connection URL."""
        return (
            f"postgresql://{self.postgres_user}:{self.postgres_password}"
            f"@{self.postgres_host}:{self.postgres_port}/{self.postgres_db}"
        )
    
    # AI/ML Configuration
    gemini_api_key: Optional[str] = os.getenv("GEMINI_API_KEY") or os.getenv("GOOGLE_API_KEY")
    gemini_model: str = "gemini-2.5-flash"
    gemini_temperature: float = 0.2
    
    # ML Model Configuration
    model_path: str = "backend/ml/models/if_model.joblib"
    
    @property
    def model_full_path(self) -> str:
        """Get absolute path to ML model."""
        import os
        base_dir = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
        return os.path.join(base_dir, self.model_path)
    
    # Fraud Detection Configuration
    isolation_forest_threshold: float = 0.30
    weight_a_zscore: float = 0.25
    weight_b_ml: float = 0.35
    weight_c_rules: float = 0.40
    
    # Streaming Configuration
    default_batch_size: int = 3
    max_batch_size: int = 10
    
    # Performance Configuration
    investigation_timeout: int = 30  # seconds
    
    class Config:
        env_file = ".env"
        case_sensitive = False


# Global settings instance
settings = Settings()


def validate_settings():
    """Validate critical settings on startup."""
    if not settings.gemini_api_key:
        raise RuntimeError(
            "GEMINI_API_KEY or GOOGLE_API_KEY is required. "
            "Set it in .env file or environment variables."
        )
    
    if not settings.postgres_password:
        print("WARNING: PostgreSQL password not set. Using empty password.")
    
    return True
