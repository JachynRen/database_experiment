USE [DBH2_2025E8009064004_SQL1];
GO

/* DDL verification */
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = N'account'
ORDER BY ORDINAL_POSITION;
GO

/* DML demonstration; all changes are rolled back */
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

/* Aggregate query */
SELECT branch_name, AVG(balance) AS average_balance, COUNT(*) AS account_count
FROM dbo.account
GROUP BY branch_name
ORDER BY branch_name;
GO

/* Complex query: customers with an account at every Brooklyn branch */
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

/* Join query */
SELECT l.loan_number, l.branch_name, l.amount, b.customer_name
FROM dbo.loan AS l
INNER JOIN dbo.borrower AS b ON b.loan_number = l.loan_number
ORDER BY l.loan_number, b.customer_name;
GO

/* View query */
SELECT customer_name, account_number, branch_name, balance
FROM dbo.vw_customer_accounts
ORDER BY customer_name, account_number;
GO

/* Trigger test; the inserted loan and audit row are rolled back */
BEGIN TRANSACTION;
INSERT INTO dbo.loan (loan_number, branch_name, amount)
VALUES ('L-TEST', N'downtown', 600);
SELECT audit_id, action_type, loan_number, changed_at
FROM dbo.loan_audit
WHERE loan_number = 'L-TEST';
ROLLBACK TRANSACTION;
GO
