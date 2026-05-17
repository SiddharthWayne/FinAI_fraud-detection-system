"""
Database Connection Utilities
Provides connection pooling and query utilities for PostgreSQL.
"""

import psycopg2
from psycopg2.extras import RealDictCursor
from contextlib import contextmanager
from typing import Generator
import sys
import os

# Add parent directory to path for imports
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '../..')))

from backend.app.config import settings


@contextmanager
def get_db_connection() -> Generator[psycopg2.extensions.connection, None, None]:
    """
    Context manager for database connections.
    
    Usage:
        with get_db_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM table")
                results = cur.fetchall()
    """
    conn = psycopg2.connect(
        dbname=settings.postgres_db,
        user=settings.postgres_user,
        password=settings.postgres_password,
        host=settings.postgres_host,
        port=settings.postgres_port,
    )
    try:
        yield conn
    finally:
        conn.close()


@contextmanager
def get_db_cursor(dict_cursor: bool = False):
    """
    Context manager for database cursor with automatic connection handling.
    
    Args:
        dict_cursor: If True, returns results as dictionaries instead of tuples
    
    Usage:
        with get_db_cursor(dict_cursor=True) as cur:
            cur.execute("SELECT * FROM table")
            results = cur.fetchall()  # Returns list of dicts
    """
    with get_db_connection() as conn:
        cursor_factory = RealDictCursor if dict_cursor else None
        cursor = conn.cursor(cursor_factory=cursor_factory)
        try:
            yield cursor
            conn.commit()
        except Exception:
            conn.rollback()
            raise
        finally:
            cursor.close()


def test_connection() -> bool:
    """
    Test database connectivity.
    
    Returns:
        True if connection successful, False otherwise
    """
    try:
        with get_db_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT 1")
                result = cur.fetchone()
                return result[0] == 1
    except Exception as e:
        print(f"Database connection failed: {e}")
        return False


def ensure_tables_exist():
    """
    Verify that required tables exist in the database.
    Raises an exception if any required table is missing.
    """
    required_tables = [
        "live_transcation",
        "transaction_history",
        "watchlist",
        "monitoring_logs"
    ]
    
    with get_db_cursor() as cur:
        cur.execute("""
            SELECT table_name 
            FROM information_schema.tables 
            WHERE table_schema = 'public'
        """)
        existing_tables = {row[0] for row in cur.fetchall()}
    
    missing_tables = set(required_tables) - existing_tables
    
    if missing_tables:
        raise RuntimeError(
            f"Missing required database tables: {', '.join(missing_tables)}. "
            f"Please run the database setup script."
        )
    
    return True


if __name__ == "__main__":
    # Test connection when run directly
    print("Testing database connection...")
    if test_connection():
        print("✓ Database connection successful")
        try:
            ensure_tables_exist()
            print("✓ All required tables exist")
        except RuntimeError as e:
            print(f"✗ {e}")
    else:
        print("✗ Database connection failed")
