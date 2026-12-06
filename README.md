# Sahulat Marketplace: ERD, SQL Server and Analysis

**FemHack 2026 × Sahulat · Multi-Cloud Data Engineering (MCDE) · Intermediate · Batch 7**
**Author:** Syeda Maryam Ali

---

## 1. Overview

Sahulat is a proposed Pakistani super app where households book, pay for and track everyday services (home services, health, bills and top-ups, education). This project takes the raw marketplace export (six CSV files, no database, no documentation) and turns it into a verified relational database, then analyses it with SQL and presents the findings visually.

**Dataset (synthetic):** 1,200 customers · 180 providers · 17 services · 8,073 bookings · 5,088 payments · 2,274 reviews (Jan 2025 – Nov 2026).

## 2. Tech Stack

| Purpose | Tool |
|---|---|
| ERD design | dbdiagram.io |
| Database | SQL Server + SSMS |
| Analysis | T-SQL (joins, CTEs, window functions) |
| Visualisation | Python (Pandas, Matplotlib) in Google Colab |

## 3. Repository Structure

```
.
├── README.md
├── erd/
│   └── sahulat_erd.png            # Entity Relationship Diagram
├── sql/
│   ├── schema.sql                 # Database, tables, PK/FK, load, verification
│   └── analysis.sql               # 12 commented analysis queries
├── results/
│   └── q01_... to q12_....csv     # Exported query results
└── notebook/
    └── sahulat_charts.ipynb       # Colab notebook (6 charts)
```

## 4. Database Design

The ERD contains 7 tables. Six come directly from the source files; one (`provider_areas`) was added during normalisation.

| Relationship | Cardinality |
|---|---|
| customers → bookings | 1 : many |
| providers → bookings | 1 : many |
| services → bookings | 1 : many |
| services → providers | 1 : many |
| providers → provider_areas | 1 : many |
| bookings → payments | 1 : many (optional) |
| bookings → reviews | 1 : many (optional) |

**Design decisions**

- **`provider_areas`:** `providers.areas_served` stores several areas in one `;`-separated value, which breaks First Normal Form. It was split into a child table with a composite key `(provider_id, area)` so that one provider can serve many areas.
- **Keys:** all IDs in the source are text (`C00001`, `P0001`, `B000001`), so they are stored as `VARCHAR(10)` rather than `INT`.
- **Optional children:** only 5,088 of 8,073 bookings have a payment and 2,274 have a review. The schema allows many payments or reviews per booking, although the current data holds at most one.
- **Known redundancy:** `providers.category` always equals `services.category`. It is kept because it exists in the source data.
- **Types:** dates use `DATE` / `DATETIME2(0)`, prices use `DECIMAL(10,2)`, flags use `BIT`.

## 5. Data Quality and Verification

Run after loading (see section 4 of `schema.sql`):

- **Row counts** match the source files.
- **Primary key uniqueness:** `COUNT(*)` equals `COUNT(DISTINCT id)` for every table.
- **Referential integrity:** `LEFT JOIN ... WHERE key IS NULL` returns 0 orphan rows for every foreign key.

## 6. Analysis (12 SQL Questions)

| # | Question | Output |
|---|---|---|
| 1 | Monthly bookings | `q01_...csv` |
| 2 | Top 10 services by revenue | `q02_...csv` |
| 3 | Bookings by status | `q03_...csv` |
| 4 | Customers and revenue per area | `q04_...csv` |
| 5 | Average rating per category (min. 50 reviews) | `q05_...csv` |
| 6 | Payment method share and average amount | `q06_...csv` |
| 7 | Average days from booking to scheduled date, per area | `q07_...csv` |
| 8 | Top 10 providers by revenue with average rating | `q08_...csv` |
| 9 | Monthly revenue with month-over-month growth % | `q09_...csv` |
| 10 | Top 3 services by revenue within each area (window function) | `q10_...csv` |
| 11 | Average quoted price per category | `q11_...csv` |
| 12 | Customers with more than 10 bookings | `q12_...csv` |

**Fan-out prevention:** `bookings`, `payments` and `reviews` are never joined and summed together directly. Each table is aggregated first (in a CTE or subquery) and the results are joined afterwards, so revenue is not double-counted.

## 7. Visualisation

The Colab notebook builds six charts from the exported CSVs. Each chart has a title, labelled axes and a one-line insight.

## 8. Key Insights

> Fill in after the final results are confirmed.

1. _Insight 1_
2. _Insight 2_
3. _Insight 3_

## 9. How to Reproduce

1. Open `sql/schema.sql` in SSMS.
2. Set `@dir` in section 3 to the folder that contains the `clean/` CSV files.
3. Run the script. It creates `SahulatDB`, builds the tables, loads the data and runs the verification checks.
4. Run `sql/analysis.sql` and export each result as `q01_...` to `q12_...` CSV.
5. Open the notebook in Google Colab, upload the CSVs and run all cells.

**Requirements:** SQL Server 2017 or later (for `BULK INSERT ... FORMAT='CSV'` and `STRING_SPLIT`).

## 10. AI Usage Declaration

AI assistants (ChatGPT and Claude) were used for learning SQL concepts, reviewing the ERD, drafting the schema and load scripts, and debugging. All code was reviewed, executed and verified by the author, who can explain every line submitted.

## 11. Known Limitations

- `payments` and `reviews` contain at most one row per booking in this dataset, so the one-to-many design is not exercised by the data.
- Only the `clean/` dataset was used. The `messy/` files were not part of the core tasks.
- All data is synthetic.