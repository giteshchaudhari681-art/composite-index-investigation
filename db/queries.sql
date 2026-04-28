\echo 'Target query'
SELECT id, name, department, salary, hire_date
FROM employees
WHERE department = 'Sales'
  AND salary > 90000;

\echo 'Execution plan'
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, name, department, salary, hire_date
FROM employees
WHERE department = 'Sales'
  AND salary > 90000;
