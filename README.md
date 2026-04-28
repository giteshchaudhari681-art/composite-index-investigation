# Broken Index Repository

## Project: Employee Reporting DB

This repository simulates a reporting database with slow queries due to incorrect composite index ordering. The goal is to investigate and fix the indexes.

## Repository Structure

```text
.
├── README.md
├── db
│   ├── queries.sql
│   ├── sample_data.sql
│   └── schema.sql
└── Changes.md
```

## Setup Instructions

```sql
CREATE DATABASE employee_reporting;
\c employee_reporting
\i db/schema.sql
\i db/sample_data.sql
\i db/queries.sql
```

Use `EXPLAIN ANALYZE` to inspect the execution plan.

## Broken Index

```sql
CREATE INDEX idx_salary_department ON employees(salary, department);
```

## Query to Test

```sql
SELECT *
FROM employees
WHERE department = 'Sales'
AND salary > 50000;
```
