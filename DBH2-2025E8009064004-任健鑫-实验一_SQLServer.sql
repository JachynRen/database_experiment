/*
  Experiment 1: SQL Server bank database operations based on doc\Database-Table-Bank.xls
  Target instance: .\SQLEXPRESS
  Database: DBH2_2025E8009064004_SQL1
*/

IF DB_ID(N'DBH2_2025E8009064004_SQL1') IS NULL
    CREATE DATABASE DBH2_2025E8009064004_SQL1;
GO

USE DBH2_2025E8009064004_SQL1;
GO

SET NOCOUNT ON;
GO

/* 1. Relational schema and DDL */
CREATE TABLE dbo.branch
(
    branch_name NVARCHAR(30) NOT NULL CONSTRAINT PK_branch PRIMARY KEY,
    branch_city NVARCHAR(30) NOT NULL,
    assets DECIMAL(14, 2) NOT NULL CONSTRAINT CK_branch_assets CHECK (assets >= 0)
);

CREATE TABLE dbo.customer
(
    customer_name NVARCHAR(40) NOT NULL CONSTRAINT PK_customer PRIMARY KEY,
    customer_street NVARCHAR(60) NOT NULL,
    customer_city NVARCHAR(30) NOT NULL
);

CREATE TABLE dbo.account
(
    account_number CHAR(10) NOT NULL CONSTRAINT PK_account PRIMARY KEY,
    branch_name NVARCHAR(30) NOT NULL,
    balance DECIMAL(12, 2) NOT NULL CONSTRAINT CK_account_balance CHECK (balance >= 0),
    CONSTRAINT FK_account_branch FOREIGN KEY (branch_name) REFERENCES dbo.branch(branch_name)
);

CREATE TABLE dbo.depositor
(
    depositor_id CHAR(2) NOT NULL CONSTRAINT PK_depositor PRIMARY KEY,
    customer_name NVARCHAR(40) NOT NULL,
    account_number CHAR(10) NOT NULL,
    CONSTRAINT UQ_depositor_customer_account UNIQUE (customer_name, account_number),
    CONSTRAINT FK_depositor_customer FOREIGN KEY (customer_name) REFERENCES dbo.customer(customer_name),
    CONSTRAINT FK_depositor_account FOREIGN KEY (account_number) REFERENCES dbo.account(account_number)
);

CREATE TABLE dbo.loan
(
    loan_number CHAR(10) NOT NULL CONSTRAINT PK_loan PRIMARY KEY,
    branch_name NVARCHAR(30) NOT NULL,
    amount DECIMAL(12, 2) NOT NULL CONSTRAINT CK_loan_amount CHECK (amount >= 0),
    CONSTRAINT FK_loan_branch FOREIGN KEY (branch_name) REFERENCES dbo.branch(branch_name)
);

CREATE TABLE dbo.borrower
(
    borrower_id CHAR(2) NOT NULL CONSTRAINT PK_borrower PRIMARY KEY,
    customer_name NVARCHAR(40) NOT NULL,
    loan_number CHAR(10) NOT NULL,
    CONSTRAINT UQ_borrower_customer_loan UNIQUE (customer_name, loan_number),
    CONSTRAINT FK_borrower_customer FOREIGN KEY (customer_name) REFERENCES dbo.customer(customer_name),
    CONSTRAINT FK_borrower_loan FOREIGN KEY (loan_number) REFERENCES dbo.loan(loan_number)
);

CREATE TABLE dbo.credit_info
(
    customer_name NVARCHAR(40) NOT NULL CONSTRAINT PK_credit_info PRIMARY KEY,
    credit_limit DECIMAL(12, 2) NOT NULL CONSTRAINT CK_credit_limit CHECK (credit_limit >= 0),
    credit_balance DECIMAL(12, 2) NOT NULL CONSTRAINT CK_credit_balance CHECK (credit_balance >= 0),
    CONSTRAINT FK_credit_info_customer FOREIGN KEY (customer_name) REFERENCES dbo.customer(customer_name)
);
GO

/* Verify the account table definition */
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = N'account'
ORDER BY ORDINAL_POSITION;
GO

/* 2. Import all rows from the supplied workbook */
INSERT INTO dbo.branch (branch_name, branch_city, assets) VALUES
    (N'brighton', N'brooklyn', 7100000),
    (N'downtown', N'brooklyn', 9000000),
    (N'mianus', N'horseneck', 400000),
    (N'north town', N'rye', 3700000),
    (N'perryridge', N'horseneck', 1700000),
    (N'pownal', N'bennington', 300000),
    (N'redwood', N'palo alto', 2100000),
    (N'round hill', N'horseneck', 8000000);

INSERT INTO dbo.customer (customer_name, customer_street, customer_city) VALUES
    (N'adams', N'spring', N'pittsfield'),
    (N'brooks', N'senator', N'brooklyn'),
    (N'curry', N'north', N'rye'),
    (N'glenn', N'sand hill', N'woodside'),
    (N'green', N'walnut', N'stamford'),
    (N'hayes', N'main', N'harrison'),
    (N'johnson', N'alma', N'palo alto'),
    (N'jones', N'main', N'harrison'),
    (N'lindsay', N'park', N'pittsfield'),
    (N'smith', N'north', N'rye'),
    (N'turner', N'putnam', N'stamford'),
    (N'williams', N'nassau', N'princeton');

INSERT INTO dbo.account (account_number, branch_name, balance) VALUES
    ('A-101', N'downtown', 500),
    ('A-102', N'perryridge', 400),
    ('A-201', N'brighton', 900),
    ('A-215', N'mianus', 700),
    ('A-217', N'brighton', 750),
    ('A-222', N'redwood', 700),
    ('A-305', N'round hill', 350);

INSERT INTO dbo.depositor (depositor_id, customer_name, account_number) VALUES
    ('01', N'hayes', 'A-102'),
    ('02', N'johnson', 'A-101'),
    ('03', N'johnson', 'A-201'),
    ('04', N'jones', 'A-217'),
    ('05', N'lindsay', 'A-222'),
    ('06', N'smith', 'A-215'),
    ('07', N'turner', 'A-305');

INSERT INTO dbo.loan (loan_number, branch_name, amount) VALUES
    ('L-11', N'round hill', 900),
    ('L-14', N'downtown', 1500),
    ('L-15', N'perryridge', 1500),
    ('L-16', N'perryridge', 1300),
    ('L-17', N'downtown', 1000),
    ('L-23', N'redwood', 2000),
    ('L-93', N'mianus', 500);

INSERT INTO dbo.borrower (borrower_id, customer_name, loan_number) VALUES
    ('01', N'adams', 'L-16'),
    ('02', N'curry', 'L-93'),
    ('03', N'hayes', 'L-15'),
    ('04', N'johnson', 'L-14'),
    ('05', N'jones', 'L-17'),
    ('06', N'smith', 'L-11'),
    ('07', N'smith', 'L-23'),
    ('08', N'williams', 'L-17');

INSERT INTO dbo.credit_info (customer_name, credit_limit, credit_balance) VALUES
    (N'curry', 2000, 1750),
    (N'hayes', 1500, 1500),
    (N'jones', 6000, 700),
    (N'smith', 2000, 400);
GO

/* 3. DML: insert, update and delete in a rollback-only demonstration */
BEGIN TRANSACTION;

INSERT INTO dbo.account (account_number, branch_name, balance)
VALUES ('A-TEST', N'downtown', 100);

UPDATE dbo.account
SET balance = balance + 50
WHERE account_number = 'A-101';

DELETE FROM dbo.account
WHERE account_number = 'A-TEST';

SELECT account_number, branch_name, balance
FROM dbo.account
WHERE account_number = 'A-101';

SELECT COUNT(*) AS test_account_rows_after_delete
FROM dbo.account
WHERE account_number = 'A-TEST';

ROLLBACK TRANSACTION;
GO

/* 4. Aggregate query */
SELECT branch_name, AVG(balance) AS average_balance, COUNT(*) AS account_count
FROM dbo.account
GROUP BY branch_name
ORDER BY branch_name;
GO

/* 5. Complex query: customers with an account at every Brooklyn branch */
SELECT c.customer_name
FROM dbo.customer AS c
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.branch AS b
    WHERE b.branch_city = N'brooklyn'
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.depositor AS d
          INNER JOIN dbo.account AS a ON a.account_number = d.account_number
          WHERE d.customer_name = c.customer_name
            AND a.branch_name = b.branch_name
      )
);
GO

/* 6. Join query */
SELECT l.loan_number, l.branch_name, l.amount, b.customer_name
FROM dbo.loan AS l
INNER JOIN dbo.borrower AS b ON b.loan_number = l.loan_number
ORDER BY l.loan_number, b.customer_name;
GO

/* 7. Views */
CREATE VIEW dbo.vw_customer_accounts
AS
    SELECT d.customer_name, a.account_number, a.branch_name, a.balance
    FROM dbo.depositor AS d
    INNER JOIN dbo.account AS a ON a.account_number = d.account_number;
GO

CREATE VIEW dbo.vw_branch_loan_summary (branch_name, loan_count, total_amount)
AS
    SELECT branch_name, COUNT(*), SUM(amount)
    FROM dbo.loan
    GROUP BY branch_name;
GO

SELECT customer_name, account_number, branch_name, balance
FROM dbo.vw_customer_accounts
ORDER BY customer_name, account_number;

SELECT branch_name, loan_count, total_amount
FROM dbo.vw_branch_loan_summary
ORDER BY branch_name;
GO

/* 8. Trigger and audit table */
CREATE TABLE dbo.loan_audit
(
    audit_id INT IDENTITY(1, 1) NOT NULL CONSTRAINT PK_loan_audit PRIMARY KEY,
    action_type VARCHAR(10) NOT NULL,
    loan_number CHAR(10) NOT NULL,
    changed_at DATETIME NOT NULL CONSTRAINT DF_loan_audit_changed_at DEFAULT GETDATE()
);
GO

CREATE TRIGGER dbo.trg_loan_audit
ON dbo.loan
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.loan_audit (action_type, loan_number)
    SELECT
        CASE
            WHEN d.loan_number IS NULL THEN 'INSERT'
            WHEN i.loan_number IS NULL THEN 'DELETE'
            ELSE 'UPDATE'
        END,
        COALESCE(i.loan_number, d.loan_number)
    FROM inserted AS i
    FULL OUTER JOIN deleted AS d ON d.loan_number = i.loan_number;
END;
GO

BEGIN TRANSACTION;

INSERT INTO dbo.loan (loan_number, branch_name, amount)
VALUES ('L-TEST', N'downtown', 600);

SELECT audit_id, action_type, loan_number, changed_at
FROM dbo.loan_audit
WHERE loan_number = 'L-TEST';

ROLLBACK TRANSACTION;
GO
