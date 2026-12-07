BEGIN TRANSACTION;
UPDATE dbo.AccountTxnLab SET balance = balance - 80
WHERE account_number = 'A-101';
SELECT @@SPID AS session_a, @@TRANCOUNT AS open_transactions,
       balance AS pending_balance
FROM dbo.AccountTxnLab WHERE account_number = 'A-101';