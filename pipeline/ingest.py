"""Phase 1: Ingest.

Downloads North Carolina rows from two public CMS APIs and saves them,
untouched, as JSON files in data/raw/. Run from the repo folder:

    python pipeline\\ingest.py
"""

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
# Each data year has its own dataset ID in the CMS catalog (data.cms.gov/data.json).
INPATIENT_DATASET_ID = "690ddc6c-2767-4618-b277-420ffb2bf27c"
INPATIENT_URL = f"https://data.cms.gov/data-api/v1/dataset/{INPATIENT_DATASET_ID}/data"

STATE = "NC"
TIMEOUT_SECONDS = 60


def fetch_all_pages(url, params, size_param, page_size, rows_key=None):
    """Ask the API for one page at a time until a page comes back less than full.

    url        -- the API address
    params     -- the filter, e.g. {"filter[...]": "NC"}
    size_param -- what this API calls the page size ("limit" or "size")
    page_size  -- how many rows to ask for per page
    rows_key   -- if the API wraps the rows in an object, the key that holds them
    """
    all_rows = []
    offset = 0
    pages = 0

    while True:
        page_params = {**params, size_param: page_size, "offset": offset}
        response = requests.get(url, params=page_params, timeout=TIMEOUT_SECONDS)
        response.raise_for_status()  # stop with a clear error on a failed call

        body = response.json()
        rows = body[rows_key] if rows_key else body
        all_rows.extend(rows)
        pages += 1

        if len(rows) < page_size:  # a partly full page means it was the last one
            break
        offset += page_size

    return all_rows, pages


def fetch_hospitals():
    """All NC hospitals from Hospital General Information."""
    params = {
        "conditions[0][property]": "state",
        "conditions[0][value]": STATE,
        "conditions[0][operator]": "=",
    }
    # This API returns {"results": [...], "count": ...}; the rows are under "results".
    return fetch_all_pages(HOSPITAL_URL, params, "limit", 500, rows_key="results")


def fetch_inpatient():
    """All NC hospital x DRG rows from Medicare Inpatient by Provider and Service."""
    params = {"filter[Rndrng_Prvdr_State_Abrvtn]": STATE}
    # This API returns a plain list of rows, at most 5,000 per page.
    return fetch_all_pages(INPATIENT_URL, params, "size", 5000)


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
        rows, pages = fetch()
        path = save_json(rows, filename)
        print(f"  {len(rows):,} rows in {pages} page(s) -> {path}")


if __name__ == "__main__":
    main()
