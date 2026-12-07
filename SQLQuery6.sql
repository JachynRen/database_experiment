-- 56 is the session A ID observed in this run.
KILL 56;
SET LOCK_TIMEOUT 5000;
SELECT account_number, balance FROM dbo.AccountTxnLab ORDER BY account_number;
SELECT SUM(balance) AS total_balance FROM dbo.AccountTxnLab;
SET LOCK_TIMEOUT -1;