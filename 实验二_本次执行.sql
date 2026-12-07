-- Run sections in the same new SSMS query window. Enable actual plan (Ctrl+M).

USE BankLab_4004;
SELECT a.account_number,
       DATEADD(day, n % 180, CAST('20240101' AS date)) AS trade_date,
       CAST(n % 500 + 1 AS decimal(10,2)) AS amount
INTO #Lab2Trade
FROM dbo.account AS a
CROSS JOIN (
    SELECT TOP (15000) ROW_NUMBER() OVER (ORDER BY x.object_id, y.object_id) AS n
    FROM sys.all_objects AS x CROSS JOIN sys.all_objects AS y
) AS sample;
SELECT COUNT(*) AS trade_rows, COUNT(DISTINCT account_number) AS accounts
FROM #Lab2Trade;

GO

-- A: function filter

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT a.branch_name, COUNT(*) AS trade_count, SUM(t.amount) AS total
FROM #Lab2Trade AS t
JOIN dbo.account AS a ON a.account_number = t.account_number
WHERE CONVERT(char(8), t.trade_date, 112) BETWEEN '20240315' AND '20240321'
GROUP BY a.branch_name
ORDER BY a.branch_name;

GO

-- B: range filter before index

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT a.branch_name, COUNT(*) AS trade_count, SUM(t.amount) AS total
FROM #Lab2Trade AS t
JOIN dbo.account AS a ON a.account_number = t.account_number
WHERE t.trade_date >= '20240315' AND t.trade_date < '20240322'
GROUP BY a.branch_name
ORDER BY a.branch_name;

GO

-- C: create index and rerun the range query

CREATE NONCLUSTERED INDEX IX_Lab2Trade_Date
ON #Lab2Trade (trade_date)
INCLUDE (account_number, amount);

GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT a.branch_name, COUNT(*) AS trade_count, SUM(t.amount) AS total
FROM #Lab2Trade AS t
JOIN dbo.account AS a ON a.account_number = t.account_number
WHERE t.trade_date >= '20240315' AND t.trade_date < '20240322'
GROUP BY a.branch_name
ORDER BY a.branch_name;

GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;