/*
  Experiment 2 benchmark database based on the existing BankLab_4004 accounts.
  The source database is read-only in this experiment. Synthetic transactions
  are generated in this isolated database solely to make plan-cost comparison
  meaningful; they are not represented as original workbook data.
  Run once. If this database already exists, choose another name first.
*/
IF DB_ID(N'BankLab_4004_Optimization') IS NOT NULL
BEGIN
    RAISERROR(N'BankLab_4004_Optimization already exists. Do not rerun this initialization script.', 16, 1);
    RETURN;
END;
GO

IF DB_ID(N'BankLab_4004') IS NULL
BEGIN
    RAISERROR(N'The source database BankLab_4004 was not found.', 16, 1);
    RETURN;
END;
GO

CREATE DATABASE BankLab_4004_Optimization;
GO

USE BankLab_4004_Optimization;
GO

CREATE TABLE dbo.bank_transaction
(
    transaction_id BIGINT NOT NULL,
    account_number CHAR(5) NOT NULL,
    transaction_date CHAR(10) NOT NULL,
    amount DECIMAL(12, 2) NOT NULL,
    CONSTRAINT PK_bank_transaction
        PRIMARY KEY NONCLUSTERED (transaction_id)
);
GO

;WITH account_set AS
(
    SELECT account_number,
           ROW_NUMBER() OVER (ORDER BY account_number) AS account_ordinal,
           COUNT(*) OVER () AS account_count
    FROM BankLab_4004.dbo.account
),
numbers AS
(
    SELECT TOP (100000)
           ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects AS a
    CROSS JOIN sys.all_objects AS b
)
INSERT dbo.bank_transaction
    (transaction_id, account_number, transaction_date, amount)
SELECT n.n,
       a.account_number,
       CONVERT(CHAR(10), DATEADD(DAY, (n.n - 1) % 180,
           CONVERT(DATE, '20240101', 112)), 23),
       CONVERT(DECIMAL(12, 2), ((n.n * 37) % 20000 + 100) / 100.0)
FROM numbers AS n
INNER JOIN account_set AS a
    ON a.account_ordinal = (n.n - 1) % a.account_count + 1;
GO

UPDATE STATISTICS dbo.bank_transaction WITH FULLSCAN;
GO

SELECT DB_NAME() AS benchmark_database,
       SERVERPROPERTY('ProductVersion') AS product_version,
       SERVERPROPERTY('Edition') AS edition;

SELECT COUNT_BIG(*) AS generated_transaction_rows,
       COUNT(DISTINCT account_number) AS source_accounts,
       MIN(transaction_date) AS first_transaction_date,
       MAX(transaction_date) AS last_transaction_date,
       SUM(amount) AS total_amount
FROM dbo.bank_transaction;

SELECT account_number, COUNT_BIG(*) AS transaction_count
FROM dbo.bank_transaction
GROUP BY account_number
ORDER BY account_number;
GO
