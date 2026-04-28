INSERT INTO employees (name, department, salary, hire_date)
VALUES
    ('Alice', 'Sales', 60000, '2020-01-15'),
    ('Bob', 'Engineering', 75000, '2019-03-20'),
    ('Charlie', 'Sales', 55000, '2021-06-10'),
    ('David', 'HR', 50000, '2018-11-05'),
    ('Eve', 'Engineering', 80000, '2020-07-22'),
    ('Frank', 'Sales', 45000, '2022-02-12'),
    ('Grace', 'Engineering', 72000, '2019-12-30'),
    ('Heidi', 'HR', 48000, '2021-04-18');

-- Deterministic bulk data so EXPLAIN ANALYZE shows a meaningful difference.
INSERT INTO employees (name, department, salary, hire_date)
SELECT
    'Employee-' || gs,
    CASE
        WHEN gs % 20 = 0 THEN 'Sales'
        WHEN gs % 20 BETWEEN 1 AND 8 THEN 'Engineering'
        WHEN gs % 20 BETWEEN 9 AND 12 THEN 'Support'
        WHEN gs % 20 BETWEEN 13 AND 15 THEN 'HR'
        ELSE 'Finance'
    END AS department,
    CASE
        WHEN gs % 20 = 0 THEN 92000 + (gs % 7000)
        WHEN gs % 20 BETWEEN 1 AND 8 THEN 70000 + (gs % 18000)
        WHEN gs % 20 BETWEEN 9 AND 12 THEN 52000 + (gs % 12000)
        WHEN gs % 20 BETWEEN 13 AND 15 THEN 48000 + (gs % 9000)
        ELSE 60000 + (gs % 14000)
    END::numeric(10, 2) AS salary,
    DATE '2016-01-01' + ((gs * 17) % 3000)
FROM generate_series(1, 300000) AS gs;

ANALYZE employees;
