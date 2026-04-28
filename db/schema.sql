DROP TABLE IF EXISTS employees;

CREATE TABLE employees (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    salary NUMERIC(10, 2) NOT NULL,
    hire_date DATE NOT NULL
);

-- Original broken composite index from the challenge.
CREATE INDEX idx_salary_department ON employees(salary, department);
