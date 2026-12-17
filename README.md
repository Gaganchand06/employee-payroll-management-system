# Employee Payroll Management System

A relational SQL database that stores departments, employees and monthly salary details, and calculates **gross pay** (basic + allowance) and **net pay** (gross − deduction) to produce department-wise payroll reports.

**Siddaganga Institute of Technology, Tumakuru**
Department of Electronics and Communication Engineering
B.E. – Third Year / Fifth Semester – Academic Year 2026–2027

## Team Members

| Sl. No. | Name | USN |
|---|---|---|
| 1 | Dhanyashri D K | 1SI24EC035 |
| 2 | G Shreya | 1SI24EC037 |
| 3 | Gagan Chand P | 1SI24EC038 |
| 4 | Harika D | 1SI24EC039 |

## Problem Statement

Calculating monthly salaries manually is slow and error-prone. This project builds a small SQL database that stores employees, departments and monthly salary details, enforces data integrity with constraints, and calculates gross and net pay automatically.

## Database Schema

```
Department (dept_id PK, dept_name UNIQUE)
Employee   (emp_id PK, name, dept_id FK → Department, designation, join_date)
Salary     (salary_id PK, emp_id FK → Employee, pay_month, basic, allowance, deduction)
```

**Constraints used**

- `PRIMARY KEY` on every table
- `FOREIGN KEY` Employee → Department (`ON DELETE RESTRICT`) and Salary → Employee (`ON DELETE CASCADE`)
- `UNIQUE (emp_id, pay_month)`: one salary record per employee per month
- `CHECK (basic > 0)`, `CHECK (allowance >= 0)`, `CHECK (deduction >= 0 AND deduction <= basic + allowance)`

![ER Diagram](images/er_diagram.png)

## Queries Implemented

| No. | Query | SQL concept |
|---|---|---|
| 1 | Employees of a given department sorted by name | `WHERE`, `ORDER BY` |
| 2 | Gross and net salary of every employee for one month | Computed columns |
| 3 | Total net salary paid per department | `GROUP BY`, `SUM` |
| 4 | Departments whose average net salary is above a given amount | `HAVING` |
| 5 | Employee name + department + net salary | `INNER JOIN` of 3 tables |
| 6 | Employees with no salary record for a given month | `LEFT JOIN … IS NULL` |
| 7 | Highest-paid employee | Subquery with `MAX` |
| 8 | Employees earning above the average net salary | Subquery with `AVG` |
| 9 | Employees who joined in the last 2 years | Date filter (`DATE_SUB`) |
| 10 | Monthly payslip view | `CREATE VIEW vw_monthly_payslip` |
| Bonus | Rank employees by net salary within each department | `RANK() OVER (PARTITION BY …)` |

## How to Run

**Requirements:** MySQL 8.0.16+ or MariaDB 10.4+ (needed for `CHECK` constraints and window functions).

**Using MySQL Workbench**
1. Open `sql/payroll_system.sql`.
2. Click **Execute** (⚡). The script creates the database `payroll_db`, the tables, the sample data, the view and runs all queries.

**Using the command line**
```bash
mysql -u root -p < sql/payroll_system.sql
```

## Sample Results (December 2026)

| Department | Employees paid | Total net pay (Rs.) |
|---|---|---|
| Engineering | 4 | 3,14,500 |
| Finance | 3 | 2,16,800 |
| Operations | 2 | 1,66,700 |
| Sales | 2 | 1,50,300 |
| Human Resources | 2 | 1,35,200 |
| **Total** | **13** | **9,83,500** |

![Total net salary per department](images/dept_total_net_pay.png)

All 11 queries returned the expected results, and the constraints correctly rejected invalid data (zero basic pay, excess deduction, invalid department, duplicate monthly entry, deleting a department that still has employees).

## Repository Structure

```
├── README.md
├── sql/
│   └── payroll_system.sql          # schema, sample data, view and all queries
├── report/
│   ├── Employee_Payroll_Management_System_Report.pdf
│   └── Employee_Payroll_Management_System_Report.docx
└── images/                         # diagrams and graphs used in the report
```

## Tools Used

- MariaDB 10.11 / MySQL 8.0
- MySQL Workbench 8.0
- Python 3 + Matplotlib (graphs)
- Microsoft Word (report)

> Note: employee names and salary figures in the sample data are fictitious and used only for demonstration.
