from pathlib import Path
import pandas as pd
import requests

RAW = Path("data/raw")
BASE = "https://services7.arcgis.com/vIHhVXjE1ToSg0Fz/arcgis/rest/services"
UOF = "https://www.arcgis.com/sharing/rest/content/items/589c81d7e33f49748525c9c9df751ab7/data"

def fetch_table(service, fields="*"):
    rows, offset = [], 0
    while True:
        params = {"where": "1=1", "outFields": fields, "returnGeometry": "false",
                  "orderByFields": "ObjectId", "resultOffset": offset,
                  "resultRecordCount": 1000, "f": "json"}
        reply = requests.get(f"{BASE}/{service}/FeatureServer/0/query",
                             params=params, timeout=60)
        reply.raise_for_status()
        data = reply.json()
        if "error" in data:
            raise RuntimeError(data["error"])
        batch = [item["attributes"] for item in data["features"]]
        rows += batch
        offset += len(batch)
        print(service, offset, end="\r")
        if not batch or not data.get("exceededTransferLimit"):
            print()
            return pd.DataFrame(rows)

if __name__ == "__main__":
    RAW.mkdir(parents=True, exist_ok=True)
    reply = requests.get(UOF, timeout=120)
    reply.raise_for_status()
    (RAW / "use_of_force.csv").write_bytes(reply.content)
    fetch_table("callsforservice_csv").to_csv(RAW / "calls.csv", index=False)
    # Names and birth dates are left out on purpose
    fields = "Arrest_Number,Case_Number,Date_and_Time,Arrest_Type,Statute_Type"
    fetch_table("Arrests_Log", fields).to_csv(RAW / "arrests.csv", index=False)
    for path in RAW.glob("*.csv"):
        df = pd.read_csv(path, low_memory=False)
        print(path.name, df.shape, list(df.columns))
