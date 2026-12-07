# Healthcare SQL Analytics

PostgreSQL schema and 21 analytical queries over a small, **simulated** hospital dataset.

## Problem

Hospitals need to understand patient stay duration, waiting times, department workload, revenue distribution, and patient readmissions. This project uses SQL to analyze these operational metrics.

## Database Schema

```text
departments 1--N doctors
patients    1--N encounters N--1 doctors
departments 1--N encounters
encounters  1--N procedures
encounters  1--N medications
```

The database uses primary keys, foreign keys, NOT NULL constraints, CHECK constraints, and indexes to improve data integrity and query performance.

## Analysis Coverage

- Patient demographics and diagnosis frequency
- Emergency encounters and waiting times
- Length of hospital stay
- Department revenue analysis
- Doctor rankings
- 30-day patient readmissions
- Medication duration
- Monthly trends and running totals

## SQL Concepts

- SELECT, WHERE and ORDER BY
- INNER JOIN and SELF JOIN
- GROUP BY and aggregate functions
- CASE statements and conditional aggregation
- Common Table Expressions (CTEs)
- Window functions: LAG(), RANK(), PARTITION BY
- DATE_TRUNC() and date arithmetic
- Running totals and time-series analysis

## Technologies

- PostgreSQL 16
- SQL
- Git
- GitHub

## Project Structure

```text
healthcare-sql-analytics/
├── README.md
└── sql/
    ├── 01_schema.sql
    ├── 02_data.sql
    └── 03_analysis.sql
```

## How to Run

Requires PostgreSQL 16 or later.

Create an empty database:

```bash
createdb healthcare
```

Execute the SQL files in order:

```bash
psql -d healthcare -v ON_ERROR_STOP=1 -f sql/01_schema.sql -f sql/02_data.sql -f sql/03_analysis.sql
```

## Sample Result (Q21)

| patient_id | index_encounter | readmission_encounter | days_between |
|---|---|---|---|
| 1 | 1001 | 1006 | 24.6 |
| 5 | 1005 | 1008 | 29.5 |

## Limitations and Future Improvements

- The dataset is simulated and contains only 5 patients and 8 encounters.
- Results demonstrate SQL techniques rather than real-world hospital trends.
- Any return visit within 30 days is counted as a readmission.
- Future work includes generating a larger dataset and comparing query execution plans using EXPLAIN ANALYZE.

## Author

Sharulatha S

**SQL & Data Analytics Portfolio Project**