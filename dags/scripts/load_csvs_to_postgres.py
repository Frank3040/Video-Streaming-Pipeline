import os
import sys
from pathlib import Path
import psycopg2
from utils.db_connections import get_postgres_connection
from utils.logger import setup_logger


SCRIPT_PATH = Path(__file__).resolve()
PROJECT_ROOT = SCRIPT_PATH.parent.parent

LOGS_DIR = PROJECT_ROOT / "logs"
DATA_RAW_DIR = PROJECT_ROOT / "data" / "raw"

LOGS_DIR.mkdir(exist_ok=True)
LOG_FILE = LOGS_DIR / f"{SCRIPT_PATH.stem}.log"
logger = setup_logger(name=SCRIPT_PATH.stem, log_file=LOG_FILE)

def main():
    
    try:
        conn = get_postgres_connection()
        cursor = conn.cursor()
        
        # CSV mappings: (csv_file, table_name, columns_order)
        csv_mappings = [
            (DATA_RAW_DIR / "users.csv", "raw.users", "user_id, age, country, subscription_type, registration_date, total_watch_time_hours"),
            (DATA_RAW_DIR / "viewing_sessions.csv", "raw.viewing_sessions", "session_id, user_id, content_id, watch_date, watch_duration_minutes, completion_percentage, device_type, quality_level")
        ]
        
        for csv_path, table_name, columns in csv_mappings:
            if not csv_path.exists():
                raise FileNotFoundError(f"CSV not found: {csv_path}")
            
            # Check if table already contains data
            cursor.execute(f"SELECT COUNT(*) FROM {table_name}")
            row_count = cursor.fetchone()[0]
            if row_count > 0:
                logger.info(f"Table {table_name} already contains {row_count} rows, skipping load")
                continue
            
            logger.info(f"Loading {csv_path} into {table_name}")
            with open(csv_path, 'r') as f:
                cursor.copy_expert(
                    f"COPY {table_name} ({columns}) FROM STDIN WITH CSV HEADER",
                    f
                )
            logger.info(f"Successfully loaded {csv_path} into {table_name}")
        
        conn.commit()
        logger.info("CSV loading process completed")
        
    except Exception as e:
        logger.error(f"Error loading CSVs: {e}")
        if 'conn' in locals():
            conn.rollback()
        sys.exit(1)
    finally:
        if 'conn' in locals():
            conn.close()

if __name__ == "__main__":
    main()