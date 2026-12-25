#!/usr/bin/env python3
"""Print a demo-only copy of the original SQL without changing the source file."""

from pathlib import Path
import re
import sys


def build_demo_queries():
    root = Path(__file__).resolve().parents[1]
    source = (root / "Swiggy_SQL_Business_Analysis_Deepak.sql").read_text(
        encoding="utf-8"
    )
    use_statements = re.findall(r"(?im)^\s*USE\s+([A-Za-z0-9_`]+)\s*;", source)
    if use_statements != ["SwiggyDB"]:
        raise ValueError("Unexpected USE statement: review the original SQL before running the demo.")
    if "WHERE Table_Schema = 'SwiggyDB';" not in source:
        raise ValueError("Expected schema-inspection filter was not found; review the source SQL.")
    converted = source.replace("SwiggyDB", "SwiggyPortfolioDemo")
    if re.search(r"\bSwiggyDB\b", converted, flags=re.IGNORECASE):
        raise ValueError("An original-database reference remains; no SQL was emitted.")
    return (
        "-- SYNTHETIC DEMO ONLY: results do not describe real Swiggy operations.\n"
        "-- Generated from the original analysis; its file is not modified.\n"
        + converted
    )


if __name__ == "__main__":
    try:
        sql = build_demo_queries()
    except (OSError, ValueError) as exc:
        sys.exit(str(exc))
    sys.stdout.write(sql)
