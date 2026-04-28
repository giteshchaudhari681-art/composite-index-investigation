\echo '1. Baseline with no composite index'
DROP INDEX IF EXISTS idx_salary_department;
DROP INDEX IF EXISTS idx_department_salary;
ANALYZE employees;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, name, department, salary, hire_date
FROM employees
WHERE department = 'Sales'
  AND salary > 90000;

\echo '2. Incorrect composite index order: (salary, department)'
CREATE INDEX idx_salary_department ON employees(salary, department);
ANALYZE employees;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, name, department, salary, hire_date
FROM employees
WHERE department = 'Sales'
  AND salary > 90000;

\echo '3. Correct composite index order: (department, salary)'
DROP INDEX IF EXISTS idx_salary_department;
CREATE INDEX idx_department_salary ON employees(department, salary);
ANALYZE employees;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, name, department, salary, hire_date
FROM employees
WHERE department = 'Sales'
  AND salary > 90000;
