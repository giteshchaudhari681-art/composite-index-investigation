# Composite Index Investigation

This repository investigates why a composite index can fail to improve a query when the columns are ordered incorrectly.

## Goal

Analyze this query:

```sql
SELECT id, name, department, salary, hire_date
FROM employees
WHERE department = 'Sales'
  AND salary > 90000;
```

Then compare three states:

1. No useful index for the query
2. Incorrect composite index order
3. Correct composite index order

## Repository Structure

```text
.
├── Changes.md
├── README.md
└── db
    ├── experiment.sql
    ├── queries.sql
    ├── sample_data.sql
    └── schema.sql
```

## Setup

### Option 1: Local PostgreSQL

```sql
CREATE DATABASE employee_reporting;
\c employee_reporting
\i db/schema.sql
\i db/sample_data.sql
\i db/experiment.sql
```

### Option 2: Docker

```bash
docker run --name composite-index-lab -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=employee_reporting -p 5432:5432 -d postgres:16
docker exec -i composite-index-lab psql -U postgres -d employee_reporting < db/schema.sql
docker exec -i composite-index-lab psql -U postgres -d employee_reporting < db/sample_data.sql
docker exec -i composite-index-lab psql -U postgres -d employee_reporting < db/experiment.sql
```

## Files

- `db/schema.sql`: creates the table and the original broken composite index
- `db/sample_data.sql`: loads deterministic bulk data so the query plan difference is visible
- `db/queries.sql`: contains the target query and plan inspection commands
- `db/experiment.sql`: runs the full before/after index investigation
- `Changes.md`: explains the problem, fix, and results

## Approach

The investigation starts with the original index:

```sql
CREATE INDEX idx_salary_department ON employees(salary, department);
```

That order is poor for the filter pattern because PostgreSQL must start from `salary`, not `department`.

The corrected index is:

```sql
CREATE INDEX idx_department_salary ON employees(department, salary);
```

This lets PostgreSQL use the equality filter on `department` first and then the range condition on `salary`, which matches the left-most prefix rule for B-tree indexes.
