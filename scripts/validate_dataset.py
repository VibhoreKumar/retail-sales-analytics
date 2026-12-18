from pathlib import Path
import pandas as pd

path = Path(__file__).resolve().parents[1] / "data/raw/sample_superstore.csv"
if not path.exists():
    raise SystemExit(f"Missing {path}. Download the CSV and place it in data/raw/.")
df = pd.read_csv(path, encoding="cp1252")
print("Rows:", len(df))
print("Columns:", len(df.columns))
print("Column names:", list(df.columns))
print("\nMissing values:\n", df.isna().sum().sort_values(ascending=False))
required = {"Order ID", "Order Date", "Ship Date", "Customer ID", "Category",
            "Sub-Category", "Sales", "Quantity", "Discount", "Profit"}
missing = required - set(df.columns)
if missing:
    raise SystemExit(f"Missing required columns: {sorted(missing)}")
if len(df) < 1000:
    raise SystemExit("This does not look like the full Sample Superstore dataset.")
print("\nDataset validation passed.")
