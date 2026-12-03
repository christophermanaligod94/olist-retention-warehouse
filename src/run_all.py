
import subprocess
import sys
from pathlib import Path

from dotenv import load_dotenv
from sqlalchemy import create_engine, text
import os

# Load database settings
load_dotenv()

engine = create_engine(os.environ["DB_URL"])

BASE_DIR = Path(__file__).resolve().parent.parent


def run_python_script(script_path):
    print(f"\nRunning {script_path}...")
    subprocess.run(
        [sys.executable, str(BASE_DIR / script_path)],
        cwd=BASE_DIR,
        check=True
    )


def run_sql_file(sql_path):
    print(f"\nRunning {sql_path}...")

    file_path = BASE_DIR / sql_path
    sql_content = file_path.read_text(encoding="utf-8")

    statements = [
        statement.strip()
        for statement in sql_content.split(";")
        if statement.strip()
    ]

    with engine.begin() as connection:
        for statement in statements:
            connection.execute(text(statement))


def main():
    print("Starting Olist warehouse pipeline...")

    run_python_script("src/load_staging.py")

    run_sql_file("sql/01_schema.sql")
    run_sql_file("sql/02_load_dimensions.sql")
    run_sql_file("sql/03_load_facts.sql")

    run_python_script("src/run_tests.py")

    print("\nWarehouse pipeline completed successfully!")


if __name__ == "__main__":
    main()
