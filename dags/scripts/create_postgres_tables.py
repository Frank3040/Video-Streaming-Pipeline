
import sys
from pathlib import Path
from utils.db_connections import get_postgres_connection
from utils.logger import setup_logger
import psycopg2
import traceback


SCRIPT_PATH = Path(__file__).resolve()
PROJECT_ROOT = SCRIPT_PATH.parent.parent
LOGS_DIR = PROJECT_ROOT / "logs"

LOGS_DIR.mkdir(exist_ok=True)
LOG_FILE = LOGS_DIR / f"{SCRIPT_PATH.stem}.log"
logger = setup_logger(name=SCRIPT_PATH.stem, log_file=LOG_FILE)

# SQL directory
SQL_DIR = PROJECT_ROOT / "sql"

def main():
    try:
        conn = get_postgres_connection()
        cursor = conn.cursor()
        
        # List SQL files for table creation
        sql_files = sorted(SQL_DIR.glob("create_*.sql"))
        
        if not sql_files:
            raise FileNotFoundError("No SQL files found in sql/ directory")
        
        for sql_file in sql_files:
            logger.info(f"Executing SQL file: {sql_file}")
            with open(sql_file, 'r') as f:
                sql_content = f.read()
            cursor.execute(sql_content)
            logger.info(f"Successfully executed: {sql_file.name}")
        
        conn.commit()
        logger.info("All tables created successfully")
        
    except Exception as e:
        logger.error(f"Error creating tables: {e}")
        logger.error(traceback.format_exc())
        sys.exit(1)
    finally:
        if 'conn' in locals():
            conn.close()

if __name__ == "__main__":
    main()