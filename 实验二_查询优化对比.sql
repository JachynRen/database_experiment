/*
  Experiment 2: query-cost analysis and optimization
  Source accounts: BankLab_4004.dbo.account (read-only)
  Benchmark database: BankLab_4004_Optimization
  Generated transaction rows are synthetic test data, not original bank records.

  In SSMS, enable Include Actual Execution Plan (Ctrl+M), then execute each
  section separately. Compare the Results, Messages (STATISTICS IO/TIME), and
  actual execution plan.
*/
USE BankLab_4004_Optimization;
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

/* A. Baseline: function predicates prevent a direct seek on transaction_date. */
SELECT a.branch_name,
       COUNT_BIG(*) AS transaction_count,
       SUM(t.amount) AS total_amount
FROM dbo.bank_transaction AS t
INNER JOIN BankLab_4004.dbo.account AS a
    ON a.account_number = t.account_number
WHERE YEAR(CONVERT(DATE, t.transaction_date, 23)) = 2024
  AND MONTH(CONVERT(DATE, t.transaction_date, 23)) = 3
  AND DAY(CONVERT(DATE, t.transaction_date, 23)) >= 15
  AND DAY(CONVERT(DATE, t.transaction_date, 23)) < 22
GROUP BY a.branch_name
ORDER BY total_amount DESC;
GO

/* B. Predicate-only rewrite: equivalent ISO date range; no date index yet. */
SELECT a.branch_name,
       COUNT_BIG(*) AS transaction_count,
       SUM(t.amount) AS total_amount
FROM dbo.bank_transaction AS t
INNER JOIN BankLab_4004.dbo.account AS a
    ON a.account_number = t.account_number
WHERE t.transaction_date >= '2024-03-15'
  AND t.transaction_date < '2024-03-22'
GROUP BY a.branch_name
ORDER BY total_amount DESC;
GO

/* C. Add a covering index for the date filter and account join. */
CREATE NONCLUSTERED INDEX IX_bank_transaction_date
ON dbo.bank_transaction (transaction_date)
INCLUDE (account_number, amount);
GO

SELECT i.name AS index_name,
       i.type_desc,
       c.name AS index_column,
       ic.key_ordinal,
       ic.is_included_column
FROM sys.indexes AS i
INNER JOIN sys.index_columns AS ic
    ON ic.object_id = i.object_id AND ic.index_id = i.index_id
INNER JOIN sys.columns AS c
    ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE i.object_id = OBJECT_ID(N'dbo.bank_transaction')
  AND i.name = N'IX_bank_transaction_date'
ORDER BY ic.key_ordinal, ic.index_column_id;
GO

/* D. Optimized: same range predicate and result as B, now index-supported. */
SELECT a.branch_name,
       COUNT_BIG(*) AS transaction_count,
       SUM(t.amount) AS total_amount
FROM dbo.bank_transaction AS t
INNER JOIN BankLab_4004.dbo.account AS a
    ON a.account_number = t.account_number
WHERE t.transaction_date >= '2024-03-15'
  AND t.transaction_date < '2024-03-22'
GROUP BY a.branch_name
ORDER BY total_amount DESC;
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
