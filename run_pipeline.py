"""Run the whole pipeline with one command: ingest -> load -> transform.

    python run_pipeline.py                 # download fresh CMS data, then load and transform
    python run_pipeline.py --skip-ingest   # reuse the JSON already in data/raw/

Each step is its own script in pipeline/ and can also be run alone.
If a step fails (download error, row count mismatch, failed check), the run stops there.
"""

import argparse

from pipeline import ingest, load, run_sql


def main():
    parser = argparse.ArgumentParser(description="Run the NC hospital pipeline.")
    parser.add_argument(
        "--skip-ingest",
        action="store_true",
        help="skip the CMS download and reuse the files already in data/raw/",
    )
    args = parser.parse_args()

    if args.skip_ingest:
        print("== 1. Ingest: skipped (using files in data/raw/)")
    else:
        print("== 1. Ingest")
        ingest.main()

    print("== 2. Load")
    load.main()

    print("== 3. Transform")
    run_sql.main()


if __name__ == "__main__":
    main()
