-- =========================================================
-- Employee Payroll Management System  (MySQL 8 / MariaDB 10.x)
-- =========================================================
DROP DATABASE IF EXISTS payroll_db;
CREATE DATABASE payroll_db;
USE payroll_db;

-- ---------- 1. Schema (DDL) ----------
CREATE TABLE Department (
    dept_id    INT          PRIMARY KEY,
    dept_name  VARCHAR(50)  NOT NULL UNIQUE
);

CREATE TABLE Employee (
    emp_id       INT          PRIMARY KEY,
    name         VARCHAR(60)  NOT NULL,
    dept_id      INT          NOT NULL,
    designation  VARCHAR(40)  NOT NULL,
    join_date    DATE         NOT NULL,
    CONSTRAINT fk_emp_dept FOREIGN KEY (dept_id)
        REFERENCES Department(dept_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Salary (
    salary_id  INT            PRIMARY KEY AUTO_INCREMENT,
    emp_id     INT            NOT NULL,
    pay_month  CHAR(7)        NOT NULL,          -- format 'YYYY-MM'
    basic      DECIMAL(10,2)  NOT NULL,
    allowance  DECIMAL(10,2)  NOT NULL DEFAULT 0,
    deduction  DECIMAL(10,2)  NOT NULL DEFAULT 0,
    CONSTRAINT fk_sal_emp  FOREIGN KEY (emp_id)
        REFERENCES Employee(emp_id) ON DELETE CASCADE,
    CONSTRAINT uq_emp_month UNIQUE (emp_id, pay_month),
    CONSTRAINT chk_basic     CHECK (basic > 0),
    CONSTRAINT chk_allowance CHECK (allowance >= 0),
    CONSTRAINT chk_deduction CHECK (deduction >= 0 AND deduction <= basic + allowance)
);

-- ---------- 2. Sample data (DML) ----------
INSERT INTO Department VALUES
 (10,'Human Resources'),(20,'Finance'),(30,'Engineering'),(40,'Sales'),(50,'Operations');

INSERT INTO Employee VALUES
 (101,'Ananya Rao',      30,'Senior Engineer', '2019-06-12'),
 (102,'Rahul Menon',     30,'Software Engineer','2024-02-01'),
 (103,'Kavya Hegde',     30,'Team Lead',        '2017-08-21'),
 (104,'Arjun Shetty',    30,'Intern',           '2026-07-15'),
 (105,'Meera Iyer',      20,'Finance Manager',  '2016-03-10'),
 (106,'Vikram Patil',    20,'Accountant',       '2025-09-01'),
 (107,'Sneha Kulkarni',  20,'Accountant',       '2021-11-05'),
 (108,'Rohan Gowda',     10,'HR Manager',       '2018-01-18'),
 (109,'Divya Nair',      10,'HR Executive',     '2025-04-07'),
 (110,'Karthik Reddy',   40,'Sales Manager',    '2020-05-25'),
 (111,'Pooja Bhat',      40,'Sales Executive',  '2023-10-02'),
 (112,'Nikhil Joshi',    40,'Sales Executive',  '2025-12-10'),
 (113,'Lakshmi Prasad',  50,'Operations Head',  '2015-09-14'),
 (114,'Suresh Kumar',    50,'Supervisor',       '2022-02-28'),
 (115,'Aditi Desai',     50,'Coordinator',      '2026-01-19');

INSERT INTO Salary (emp_id,pay_month,basic,allowance,deduction) VALUES
 -- November 2026 (all 15 employees)
 (101,'2026-11',85000,25000,12000),(102,'2026-11',55000,15000,6500),
 (103,'2026-11',110000,35000,18000),(104,'2026-11',20000,5000,500),
 (105,'2026-11',95000,30000,15000),(106,'2026-11',42000,12000,4500),
 (107,'2026-11',48000,14000,5200),(108,'2026-11',80000,22000,11000),
 (109,'2026-11',38000,10000,3800),(110,'2026-11',78000,28000,10500),
 (111,'2026-11',40000,16000,4200),(112,'2026-11',36000,12000,3500),
 (113,'2026-11',100000,32000,16500),(114,'2026-11',45000,11000,4800),
 (115,'2026-11',32000,8000,2800),
 -- December 2026 (112 and 115 not yet processed)
 (101,'2026-12',85000,26000,12000),(102,'2026-12',55000,15000,6500),
 (103,'2026-12',110000,36000,18500),(104,'2026-12',20000,5000,500),
 (105,'2026-12',95000,30000,15000),(106,'2026-12',42000,12500,4500),
 (107,'2026-12',48000,14000,5200),(108,'2026-12',80000,22000,11000),
 (109,'2026-12',38000,10000,3800),(110,'2026-12',78000,30000,10500),
 (111,'2026-12',40000,17000,4200),(113,'2026-12',100000,32000,16500),
 (114,'2026-12',45000,11000,4800);

-- ---------- 3. View and report queries ----------

-- Q10. CREATE VIEW vw_monthly_payslip
CREATE OR REPLACE VIEW vw_monthly_payslip AS
SELECT s.pay_month, e.emp_id, e.name, d.dept_name, e.designation,
       s.basic, s.allowance,
       (s.basic + s.allowance)               AS gross_pay,
       s.deduction,
       (s.basic + s.allowance - s.deduction) AS net_pay
FROM Salary s
JOIN Employee   e ON e.emp_id  = s.emp_id
JOIN Department d ON d.dept_id = e.dept_id;

-- Q1. Employees of a given department (Engineering) sorted by name
SELECT e.emp_id, e.name, e.designation, e.join_date
FROM Employee e
JOIN Department d ON d.dept_id = e.dept_id
WHERE d.dept_name = 'Engineering'
ORDER BY e.name;

-- Q2. Gross and net salary of every employee for December 2026
SELECT e.emp_id, e.name, s.basic, s.allowance,
       (s.basic + s.allowance)               AS gross_pay,
       s.deduction,
       (s.basic + s.allowance - s.deduction) AS net_pay
FROM Salary s
JOIN Employee e ON e.emp_id = s.emp_id
WHERE s.pay_month = '2026-12'
ORDER BY e.emp_id;

-- Q3. Total net salary paid per department (December 2026)
SELECT d.dept_name,
       COUNT(s.salary_id)                         AS employees_paid,
       SUM(s.basic + s.allowance - s.deduction)   AS total_net_pay
FROM Department d
JOIN Employee e ON e.dept_id = d.dept_id
JOIN Salary   s ON s.emp_id  = e.emp_id
WHERE s.pay_month = '2026-12'
GROUP BY d.dept_name
ORDER BY total_net_pay DESC;

-- Q4. Departments whose average net salary exceeds Rs. 70,000 (December 2026)
SELECT d.dept_name,
       ROUND(AVG(s.basic + s.allowance - s.deduction), 2) AS avg_net_pay
FROM Department d
JOIN Employee e ON e.dept_id = d.dept_id
JOIN Salary   s ON s.emp_id  = e.emp_id
WHERE s.pay_month = '2026-12'
GROUP BY d.dept_name
HAVING AVG(s.basic + s.allowance - s.deduction) > 70000
ORDER BY avg_net_pay DESC;

-- Q5. Employee name, department and net salary (INNER JOIN of 3 tables)
SELECT e.name, d.dept_name,
       (s.basic + s.allowance - s.deduction) AS net_pay
FROM Employee e
INNER JOIN Department d ON d.dept_id = e.dept_id
INNER JOIN Salary     s ON s.emp_id  = e.emp_id
WHERE s.pay_month = '2026-12'
ORDER BY d.dept_name, e.name;

-- Q6. Employees with no salary record for December 2026 (LEFT JOIN ... IS NULL)
SELECT e.emp_id, e.name, d.dept_name
FROM Employee e
JOIN Department d ON d.dept_id = e.dept_id
LEFT JOIN Salary s
       ON s.emp_id = e.emp_id AND s.pay_month = '2026-12'
WHERE s.salary_id IS NULL;

-- Q7. Highest-paid employee in December 2026 (subquery with MAX)
SELECT e.name, d.dept_name,
       (s.basic + s.allowance - s.deduction) AS net_pay
FROM Salary s
JOIN Employee   e ON e.emp_id  = s.emp_id
JOIN Department d ON d.dept_id = e.dept_id
WHERE s.pay_month = '2026-12'
  AND (s.basic + s.allowance - s.deduction) =
      (SELECT MAX(basic + allowance - deduction)
       FROM Salary WHERE pay_month = '2026-12');

-- Q8. Employees earning above the average net salary (December 2026)
SELECT e.name, (s.basic + s.allowance - s.deduction) AS net_pay
FROM Salary s
JOIN Employee e ON e.emp_id = s.emp_id
WHERE s.pay_month = '2026-12'
  AND (s.basic + s.allowance - s.deduction) >
      (SELECT AVG(basic + allowance - deduction)
       FROM Salary WHERE pay_month = '2026-12')
ORDER BY net_pay DESC;

-- Q9. Employees who joined in the last 2 years
SELECT emp_id, name, designation, join_date
FROM Employee
WHERE join_date >= DATE_SUB(CURDATE(), INTERVAL 2 YEAR)
ORDER BY join_date;

-- Q10. Using the view: payslips for December 2026 (first 5 rows)
SELECT emp_id, name, dept_name, gross_pay, deduction, net_pay
FROM vw_monthly_payslip
WHERE pay_month = '2026-12'
ORDER BY emp_id
LIMIT 5;

-- Bonus. RANK() of employees by net salary within each department
SELECT dept_name, name, net_pay,
       RANK() OVER (PARTITION BY dept_name
                    ORDER BY net_pay DESC) AS dept_rank
FROM vw_monthly_payslip
WHERE pay_month = '2026-12'
ORDER BY dept_name, dept_rank;
