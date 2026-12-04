"""Phase 1: Ingest.

Downloads North Carolina rows from two public CMS sources and saves them,
untouched, as JSON files in data/raw/. Run from the repo folder:

    python pipeline\\ingest.py
"""

import csv
import io
import json
from pathlib import Path

import requests

# Where the raw files go: <repo>/data/raw/
RAW_DIR = Path(__file__).resolve().parent.parent / "data" / "raw"

# Hospital General Information (Provider Data Catalog, dataset xubh-q36u):
# one row per hospital, with type, ownership and overall star rating.
HOSPITAL_URL = "https://data.cms.gov/provider-data/api/1/datastore/query/xubh-q36u/0"

# Medicare Inpatient Hospitals - by Provider and Service, data year 2024:
# one row per hospital x DRG, with discharges and payments.
# We download the published CSV (all states) instead of using the data API,
# because the data API was returning "503 Backend fetch failed" (a CMS outage).
# The CSV has the same columns. Each data year has its own file, listed in the
# CMS catalog at data.cms.gov/data.json.
INPATIENT_CSV_URL = (
    "https://data.cms.gov/sites/default/files/2026-04/"
    "828defb5-c9e6-4442-8c1b-f27bc0799daf/MUP_INP_RY26_P03_V10_DY24_PrvSvc.CSV"
)

STATE = "NC"
TIMEOUT_SECONDS = 120


def fetch_all_pages(url, params, page_size):
    """Ask the API for one page at a time until a page comes back less than full."""
    all_rows = []
    offset = 0

    while True:
        page_params = {**params, "limit": page_size, "offset": offset}
        response = requests.get(url, params=page_params, timeout=TIMEOUT_SECONDS)
        response.raise_for_status()  # stop with a clear error on a failed call

        rows = response.json()["results"]  # the rows sit under "results"
        all_rows.extend(rows)
        print(f"  page at offset {offset}: {len(rows)} rows")

        if len(rows) < page_size:  # a partly full page means it was the last one
            break
        offset += page_size

    return all_rows


def fetch_hospitals():
    """All NC hospitals from Hospital General Information (API, paged)."""
    params = {
        "conditions[0][property]": "state",
        "conditions[0][value]": STATE,
        "conditions[0][operator]": "=",
    }
    return fetch_all_pages(HOSPITAL_URL, params, page_size=500)


def fetch_inpatient():
    """All NC hospital x DRG rows from the Medicare Inpatient CSV (one download)."""
    response = requests.get(INPATIENT_CSV_URL, timeout=TIMEOUT_SECONDS)
    response.raise_for_status()

    # Read the CSV text row by row; each row becomes a dict keyed by column name,
    # the same shape the API returns. All values stay as text, like the API's.
    text = response.content.decode("utf-8")
    all_rows = list(csv.DictReader(io.StringIO(text)))
    print(f"  downloaded {len(all_rows):,} rows (all states)")

    return [row for row in all_rows if row["Rndrng_Prvdr_State_Abrvtn"] == STATE]


def save_json(rows, filename):
    """Write the rows to data/raw/<filename> and return the path."""
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    path = RAW_DIR / filename
    path.write_text(json.dumps(rows, indent=2), encoding="utf-8")
    return path


def main():
    sources = [
        ("Hospital General Information", fetch_hospitals, "hospital_general_info.json"),
        ("Inpatient by Provider and DRG (2024)", fetch_inpatient, "inpatient_provider_drg_2024.json"),
    ]
    for label, fetch, filename in sources:
        print(f"Fetching {label} ...")
        rows = fetch()
        path = save_json(rows, filename)
        print(f"  saved {len(rows):,} NC rows -> {path}")


if __name__ == "__main__":
    main()
