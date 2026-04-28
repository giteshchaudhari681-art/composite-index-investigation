# Composite Index Investigation Notes

## Query Investigated

```sql
SELECT id, name, department, salary, hire_date
FROM employees
WHERE department = 'Sales'
  AND salary > 90000;
```

## Original Index

```sql
CREATE INDEX idx_salary_department ON employees(salary, department);
```

What it did:

- It sorted rows by `salary` first and `department` second.
- PostgreSQL could use it only by starting from the `salary` condition.
- That meant the engine had to scan many high-salary rows from every department and then filter to `Sales`.

## Incorrect Index Experiment

I kept the original broken index order:

```sql
CREATE INDEX idx_salary_department ON employees(salary, department);
```

Why it was ineffective:

- The query pattern is `department = constant` plus `salary > range`.
- In a B-tree composite index, PostgreSQL can efficiently use the left-most indexed columns first.
- Because `salary` is the first column, the engine cannot jump directly to the `Sales` section of the index.
- It scans by salary threshold first and applies the department check later.
- On a large table that still touches far more index entries and heap rows than necessary.

## Corrected Index

```sql
CREATE INDEX idx_department_salary ON employees(department, salary);
```

Why it improved performance:

- `department` is an equality predicate, so it should come first.
- `salary > 90000` is a range predicate, so it should come after the equality column.
- PostgreSQL can now seek directly into the `Sales` portion of the index and then scan only rows with salary above the threshold inside that subset.
- That reduces index work, heap access, and total execution time.

## Left-Most Prefix Rule

For a B-tree composite index such as `(department, salary)`:

- Queries that filter on `department`
- Queries that filter on both `department` and `salary`

can use the index efficiently.

But for an index `(salary, department)`:

- PostgreSQL starts from `salary`
- The `department` part is only useful after matching the left-most column

That is why ordering matters. Equality columns usually come first, followed by range columns.

## Expected Query Plan Change

When you run `db/experiment.sql`, the typical progression should be:

- Without a useful composite index, PostgreSQL prefers a sequential scan.
- With the broken index `(salary, department)`, PostgreSQL may still scan a large salary-driven slice and then filter `department = 'Sales'`.
- With the corrected index `(department, salary)`, PostgreSQL can match the query predicates in index order and usually chooses a more efficient index-driven plan.

Run `db/experiment.sql` with `EXPLAIN (ANALYZE, BUFFERS)` to capture the exact output for your environment.
