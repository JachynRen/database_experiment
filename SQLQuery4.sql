SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT a.branch_name, COUNT(*) AS trade_count, SUM(t.amount) AS total
FROM #Lab2Trade AS t
JOIN dbo.account AS a ON a.account_number = t.account_number
WHERE t.trade_date >= '20240315' AND t.trade_date < '20240322'
GROUP BY a.branch_name
ORDER BY a.branch_name;