#!/usr/bin/env python3
"""Check all 13 synthetic-demo query results using SQLite equivalents.

This is a dependency-free logic check, not a MySQL compatibility test.
"""

from pathlib import Path
import re
import sqlite3
from demo_queries import build_demo_queries

ROOT = Path(__file__).resolve().parents[1]


def sqlite_equivalent(source):
    sql = re.sub(r"--[^\n]*", "", source)
    sql = re.sub(r"CREATE DATABASE[^;]*;", "", sql, flags=re.IGNORECASE)
    sql = re.sub(r"\bUSE\s+\w+\s*;", "", sql, flags=re.IGNORECASE)
    sql = re.sub(r"ON DUPLICATE KEY UPDATE\s+\w+\s*=\s*\w+\.\w+",
                 "ON CONFLICT DO NOTHING", sql, flags=re.IGNORECASE)
    sql = re.sub(r"MAX\(order_date\)\s*-\s*INTERVAL\s+30\s+DAY",
                 "datetime(MAX(order_date), '-30 days')", sql, flags=re.IGNORECASE)
    return sql


def statements(source):
    return [part.strip() for part in sqlite_equivalent(source).split(";") if part.strip()]


def check(condition, message):
    if not condition:
        raise AssertionError(message)
    print("PASS:", message)


def main():
    db = sqlite3.connect(":memory:")
    db.execute("PRAGMA foreign_keys = ON")
    setup = sqlite_equivalent((ROOT / "demo/schema_and_data.sql").read_text())
    db.executescript(setup)
    check(not db.execute("PRAGMA foreign_key_check").fetchall(), "foreign-key integrity")
    generated = build_demo_queries()
    check("USE SwiggyPortfolioDemo;" in generated, "demo database selected")
    check(not re.search(r"\bSwiggyDB\b", generated, re.IGNORECASE), "original database is not referenced")
    original = (ROOT / "Swiggy_SQL_Business_Analysis_Deepak.sql").read_text()
    check("USE SwiggyDB;" in original, "original analysis database remains unchanged")
    sections = re.split(r"-- Q(\d+):", generated)
    results = {}
    for index in range(1, len(sections), 2):
        number = int(sections[index])
        block = "-- " + sections[index + 1]
        rows = None
        for statement in statements(block):
            rows = db.execute(statement).fetchall()
        results[number] = rows
    check(set(results) == set(range(1, 14)), "all 13 question blocks executed")
    check({r[0] for r in results[1]} == {1, 2, 7}, "Q1 Delhi customers")
    check(results[2] == [("Mumbai", 4.4)], "Q2 Mumbai average rating")
    check({r[0] for r in results[3]} == {1, 2, 3, 4, 5, 6}, "Q3 customers with orders")
    check({r[1]: r[2] for r in results[4]} == {1: 4, 2: 2, 3: 3, 4: 3, 5: 2, 6: 2, 7: 0, 8: 0}, "Q4 keeps zero-order customers")
    check({r[0]: r[2] for r in results[5]} == {101: 1450, 102: 1400, 103: 1050, 104: 1600, 105: 200, 106: 0}, "Q5 completed-only revenue and zero-order restaurant")
    check({r[0] for r in results[6]} == {101, 102, 103, 104, 105}, "Q6 top five restaurants")
    check({r[0] for r in results[7]} == {7, 8}, "Q7 never-ordered customers")
    check({r[0]: r[3] for r in results[8]} == {3: 3, 4: 3, 8: 0}, "Q8 Mumbai order counts")
    check({r[0] for r in results[9]} == set(range(1001, 1017)) - {1013}, "Q9 fixed data-relative 30-day window")
    check({r[0]: r[2] for r in results[10]} == {201: 6, 202: 5, 203: 3}, "Q10 repeated delivery events do not inflate counts")
    check({r[0] for r in results[11]} == {1, 3, 4}, "Q11 counts distinct order dates")
    check(results[12] == [(201, "Ravi", 6)], "Q12 maximum distinct assigned customers")
    expected_q13 = {
        (1, "Delhi", 101, "2026-04-01"), (1, "Delhi", 101, "2026-04-10"),
        (1, "Delhi", 101, "2026-04-20"), (1, "Delhi", 105, "2026-04-10"),
        (3, "Mumbai", 102, "2026-04-02"), (3, "Mumbai", 102, "2026-04-22"),
        (3, "Mumbai", 103, "2026-04-12"), (5, "Jaipur", 104, "2026-03-15"),
        (5, "Jaipur", 104, "2026-04-18"),
    }
    check(set(results[13]) == expected_q13, "Q13 matching same-city/restaurant customer pairs")
    verification = (ROOT / "demo/verify.sql").read_text()
    for statement in statements(verification):
        row = db.execute(statement).fetchone()
        check(row[1] == "PASS", "verification query: " + row[0])
    db.execute("UPDATE customers SET name = 'Local edit preserved' WHERE customer_id = 1")
    db.executescript(setup)
    check(db.execute("SELECT name FROM customers WHERE customer_id = 1").fetchone()[0] == "Local edit preserved", "rerun preserves an existing row edit")
    check(db.execute("SELECT COUNT(*) FROM orders").fetchone()[0] == 16, "rerun does not duplicate orders")
    print("\nSQLite-equivalent logic checks passed. Run demo/verify.sql on MySQL 8 for engine validation.")
    db.close()


if __name__ == "__main__":
    main()
