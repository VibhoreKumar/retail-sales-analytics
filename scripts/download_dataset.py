from pathlib import Path
import pandas as pd

URL = "https://raw.githubusercontent.com/Analytics6/Streamlit-Dashboards/main/superstore_dashboard/data/sample_superstore.csv"
OUT = Path(__file__).resolve().parents[1] / "data" / "raw" / "sample_superstore.csv"
OUT.parent.mkdir(parents=True, exist_ok=True)

try:
    df = pd.read_csv(URL)
    if len(df) < 1000:
        raise ValueError(f"Downloaded only {len(df):,} rows; expected a full Sample Superstore file.")
    df.to_csv(OUT, index=False)
    print(f"Saved {len(df):,} rows to {OUT}")
except Exception as exc:
    print(f"Automatic download did not complete: {exc}")
    print("Download the full Sample Superstore CSV manually; see README.md.")
