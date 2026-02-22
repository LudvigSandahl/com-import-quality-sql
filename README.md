# crm-import-quality-sql

This is a small SQL + Python project that shows a simple “import → clean → validate → report” workflow.

The idea is to keep it easy to read and easy to run, while still demonstrating solid basics: schema design, transformations, data quality checks, and a couple of useful reports.

## What it does

1. Loads a CSV file into a raw/landing table (`contacts_raw`)
2. Cleans and normalizes the data into a “final” table (`contacts`)
3. Runs a few data quality checks and stores them in `quality_issues`
4. Creates reporting queries/views to inspect errors, warnings, and clean rows

## Tech stack

- Python 3
- SQLite
- Plain SQL scripts for schema, transforms, and reporting

## Run it

From the project root:

```bash
python3 pipeline.py