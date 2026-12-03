import os
import glob
import pandas as pd
from sqlalchemy import create_engine
from dotenv import load_dotenv

# Load database credentials
load_dotenv()

# Connect to MySQL
engine = create_engine(os.environ["DB_URL"])

# Find all Olist CSV files
files = (
    glob.glob("data/raw/olist_*_dataset.csv")
    + glob.glob("data/raw/product_category_name_translation.csv")
)

# Load each CSV into a staging table
for path in files:
    name = os.path.basename(path)
    name = name.replace("olist_", "").replace("_dataset.csv", "")
    name = name.replace(".csv", "")

    df = pd.read_csv(path)

    df.to_sql(
        f"stg_{name}",
        engine,
        if_exists="replace",
        index=False,
        chunksize=5000
    )

    print(f"Loaded stg_{name}: {len(df):,} rows")