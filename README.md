# Swiggy SQL Business Analysis — Educational Case Study

**Author:** Deepak

**Training:** WSCube Tech DAMP Cohort-6

**Tools:** MySQL 8.0+, SQL, MySQL Workbench

An educational SQL case study exploring food-delivery customer activity,
restaurant revenue and delivery operations. The original assignment contains
13 business questions, SQL queries and explanations.

**This is not an official Swiggy project.** The original course database is not
distributed in this repository. A small, independently created **synthetic demo
dataset** is now included so the query logic can be reproduced. Its rows and
results are illustrative and do not describe Swiggy's real operations or recover
the original course results.

## Start here

- [Original analysis SQL](Swiggy_SQL_Business_Analysis_Deepak.sql)
- [Synthetic demo schema and data](demo/schema_and_data.sql)
- [Demo verification queries](demo/verify.sql)
- [Original course presentation](Swiggy_SQL_Case_Study%20%282%29.pptx)

The original SQL still selects `SwiggyDB`. The demo helper emits a separate copy
that selects **`SwiggyPortfolioDemo`** without editing the original file. The
presentation predates this synthetic fixture and should not be interpreted as
reporting the demo's results.

## Database structure

| Table | Demo rows | Purpose |
|---|---:|---|
| `customers` | 8 | Customer IDs, names and cities |
| `restaurants` | 6 | Restaurant IDs, cities and ratings |
| `orders` | 16 | Orders with dates, amounts and statuses |
| `deliverypartners` | 4 | Delivery-partner IDs and names |
| `orderdelivery` | 16 | One partner assignment per order |
| `deliveryupdates` | 18 | Status events; an order can have multiple events |

All names and records in the demo are fictional. The fixture deliberately
includes customers and a restaurant with no orders, cancelled/pending orders,
multiple orders on the same day, an older order outside the recent window and
a repeated delivery event. These cases make join, aggregation and filtering
decisions visible.

## Run the demo from Terminal

Requirements: a running **MySQL 8.0+** server and client, and Python 3.8+.
The Python helper uses only the standard library. Run these commands from the
repository root. Replace `root` with your local MySQL user if needed.

```bash
mysql --user=root --password < demo/schema_and_data.sql
python3 scripts/demo_queries.py | mysql --user=root --password
mysql --user=root --password --table < demo/verify.sql
```

MySQL asks for your password; it is not written into these files. The account
needs permission to create the dedicated demo database and its tables.

The setup does **not** drop databases, truncate tables or overwrite existing
primary-key rows. Running it again does not duplicate seed rows, and existing
edits inside `SwiggyPortfolioDemo` are preserved. The verification queries report
`PASS` or `FAIL` for important fixture properties. If a check fails after you edit
the demo, investigate the difference rather than resetting a database blindly.

For MySQL Workbench, run `demo/schema_and_data.sql`, generate the demo query text
with `python3 scripts/demo_queries.py`, and paste that generated text into a new
query tab. Run `demo/verify.sql` after the analysis.

### Optional dependency-free logic check

```bash
python3 scripts/check_demo.py
```

This checks all 13 question results in a temporary in-memory SQLite database,
with small, explicit adaptations for MySQL date/setup syntax. It also checks
foreign keys, duplicate-event handling and non-destructive reruns. It is an
**equivalent-logic check, not a MySQL compatibility test**. Use the MySQL commands
above to validate execution on the target engine.

## Business questions

| # | Question | Main technique |
|---|---|---|
| 1 | Which customers live in Delhi? | Filtering |
| 2 | What is the average restaurant rating in Mumbai? | `AVG`, `GROUP BY` |
| 3 | Which customers have placed at least one order? | `EXISTS` |
| 4 | How many orders has each customer placed? | `LEFT JOIN`, `COUNT` |
| 5 | What completed-order revenue does each restaurant generate? | Filtered join, `SUM`, `COALESCE` |
| 6 | Which five restaurants have the highest ratings? | Aggregation, ordering |
| 7 | Which customers have never ordered? | `NOT EXISTS` |
| 8 | How many orders has each Mumbai customer placed? | Filtered aggregation |
| 9 | Which orders fall within 30 days of the latest recorded order? | Date subquery |
| 10 | Which partners completed more than one delivery? | `COUNT(DISTINCT)`, `HAVING` |
| 11 | Which customers ordered on exactly three distinct days? | Distinct date aggregation |
| 12 | Which partner was assigned the most distinct customers? | Joins and distinct counts |
| 13 | Which same-city customers ordered from the same restaurant on different dates? | Self-join |

### Interpretation notes

- Q5 counts only `Completed` orders; Q10 counts orders with a `Delivered` event.
- Other order-activity queries include all statuses unless their SQL explicitly
  filters them. In particular, Q12 measures **assigned customer reach**, not
  completed-delivery reach.
- Q9 uses the dataset's latest timestamp, not today's date. This keeps a fixed
  historical dataset meaningful when the query is revisited later.
- Q13 uses `c1.customer_id < c2.customer_id` to avoid symmetric pairs and returns
  the lower-ID member's details, not both customer IDs.
- Ratings and revenue alone do not establish causes or justify real-world
  staffing, marketing or operational decisions.

## Expected synthetic-demo results

These values describe only the included fixture, not the original course data.
Rows with equal sort keys can appear in either order.

| Check | Expected result |
|---|---|
| Never-ordered customers | IDs 7 and 8 |
| Average Mumbai restaurant rating | 4.4 |
| Total completed-order revenue | 5,700.00 |
| Orders in the Q9 recent window | 15; order 1013 is excluded |
| Partners with more than one delivered order | 201: 6, 202: 5, 203: 3 |
| Customers with exactly three distinct order dates | IDs 1, 3 and 4 |
| Partner with the most distinct assigned customers | 201 (Ravi), 6 customers |
| Restaurant with no orders | 106 (New Table), revenue 0 |

The duplicated `Delivered` event for order 1001 must not make partner 201's
completed-delivery count increase from 6 to 7. This is why Q10 uses
`COUNT(DISTINCT od.order_id)`.

## Repository files

- `Swiggy_SQL_Business_Analysis_Deepak.sql` — original course analysis
- `Swiggy_SQL_Case_Study (2).pptx` — original presentation
- `demo/schema_and_data.sql` — synthetic fixture in its own database
- `demo/verify.sql` — read-only checks for the fixture
- `scripts/demo_queries.py` — emits the demo-only analysis copy
- `scripts/check_demo.py` — dependency-free equivalent-logic checks

## Next improvements

- Add an ER diagram and selected MySQL result screenshots.
- Extend the case study with window functions and a clearly measured query
  optimisation experiment.
- If the original course data is later shared with permission, document its
  provenance and results separately from this synthetic demo.

## Author

**Deepak** — WSCube Tech DAMP Cohort-6

[GitHub](https://github.com/dpkverma) ·
[LinkedIn](https://www.linkedin.com/in/deepak-b5a7b23b3/)
