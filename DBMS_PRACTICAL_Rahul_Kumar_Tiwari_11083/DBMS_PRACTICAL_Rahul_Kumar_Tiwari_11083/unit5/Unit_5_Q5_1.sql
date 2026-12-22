-- Name: Rahul_Kumar_Tiwari
-- Roll Number: RU-25-11083
-- Unit Number: 5
-- Question Number: 5.1
-- Practical Title: PL/pgSQL Stored Procedure & Function Toolkit
-- PostgreSQL 15+

DROP SCHEMA IF EXISTS payroll CASCADE;
CREATE SCHEMA payroll;
SET search_path TO payroll;

CREATE TABLE Employee (
    employee_id INTEGER PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    department VARCHAR(80) NOT NULL,
    basic_pay NUMERIC(10,2) NOT NULL CHECK(basic_pay >= 0),
    allowances NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK(allowances >= 0),
    deductions NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK(deductions >= 0)
);
CREATE TABLE Salary_Transaction (
    transaction_id BIGSERIAL PRIMARY KEY,
    employee_id INTEGER NOT NULL REFERENCES Employee(employee_id),
    salary_month DATE NOT NULL,
    net_salary NUMERIC(10,2) NOT NULL CHECK(net_salary >= 0),
    processed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(employee_id,salary_month)
);

INSERT INTO Employee VALUES
(1,'Aman Verma','IT',30000,5000,2000),
(2,'Sara Khan','IT',35000,4000,2500),
(3,'Ravi Das','HR',28000,3000,1500);

-- Function: net salary = basic pay + allowances - deductions.
CREATE OR REPLACE FUNCTION calculate_net_salary(
    p_basic NUMERIC, p_allowances NUMERIC, p_deductions NUMERIC
) RETURNS NUMERIC
LANGUAGE plpgsql AS $$
BEGIN
    IF p_basic < 0 OR p_allowances < 0 OR p_deductions < 0 THEN
        RAISE EXCEPTION 'Salary components cannot be negative';
    END IF;
    RETURN p_basic + p_allowances - p_deductions;
END;
$$;

-- Procedure: process payroll for all employees in a department.
CREATE OR REPLACE PROCEDURE process_department_payroll(
    p_department VARCHAR, p_month DATE
)
LANGUAGE plpgsql AS $$
DECLARE
    emp RECORD;
    v_net NUMERIC(10,2);
    emp_cursor CURSOR FOR
        SELECT employee_id,basic_pay,allowances,deductions
        FROM Employee WHERE department=p_department;
BEGIN
    IF p_month IS NULL THEN
        RAISE EXCEPTION 'Payroll month is required';
    END IF;

    OPEN emp_cursor;
    LOOP
        FETCH emp_cursor INTO emp;
        EXIT WHEN NOT FOUND;
        v_net := calculate_net_salary(emp.basic_pay,emp.allowances,emp.deductions);
        INSERT INTO Salary_Transaction(employee_id,salary_month,net_salary)
        VALUES(emp.employee_id,date_trunc('month',p_month)::date,v_net)
        ON CONFLICT(employee_id,salary_month)
        DO UPDATE SET net_salary=EXCLUDED.net_salary,
                      processed_at=CURRENT_TIMESTAMP;
    END LOOP;
    CLOSE emp_cursor;
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Payroll processing failed: %', SQLERRM;
    RAISE;
END;
$$;

SELECT calculate_net_salary(30000,5000,2000) AS sample_net_salary;
CALL process_department_payroll('IT','2026-12-01');
SELECT * FROM Salary_Transaction ORDER BY employee_id;

-- Invalid function input test; exception is caught for demonstration.
DO $$
BEGIN
  PERFORM calculate_net_salary(-1,0,0);
EXCEPTION WHEN raise_exception THEN
  RAISE NOTICE 'Invalid salary input correctly rejected.';
END $$;
