import os
from sqlalchemy import create_engine, text
from dotenv import load_dotenv

load_dotenv()

engine = create_engine(os.environ["DB_URL"])

with engine.connect() as connection:
    result = connection.execute(text("SELECT DATABASE()"))
    print("Connected to:", result.scalar())