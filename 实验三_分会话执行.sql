-- 请按编号逐段选中执行，A 和 B 须在不同 SSMS 查询窗口。

-- 01 A  第一次准备测试表，仅运行一次。复跑时改用新的专用表名，并同步替换后续语句。
USE BankLab_4004;
CREATE TABLE dbo.AccountTxnLab (
    account_number char(5) PRIMARY KEY,
    balance decimal(12,2) NOT NULL CHECK (balance >= 0)
);
INSERT dbo.AccountTxnLab (account_number, balance)
SELECT account_number, balance FROM dbo.account
WHERE account_number IN ('A-101', 'A-201');
SELECT account_number, balance FROM dbo.AccountTxnLab ORDER BY account_number;
SELECT SUM(balance) AS total_balance FROM dbo.AccountTxnLab;
GO

-- 02 A  提交转账。
BEGIN TRANSACTION;
UPDATE dbo.AccountTxnLab SET balance = balance - 100
WHERE account_number = 'A-101';
UPDATE dbo.AccountTxnLab SET balance = balance + 100
WHERE account_number = 'A-201';
COMMIT TRANSACTION;
SELECT account_number, balance FROM dbo.AccountTxnLab ORDER BY account_number;
SELECT SUM(balance) AS total_balance FROM dbo.AccountTxnLab;
GO

-- 03 A  主动回滚。
BEGIN TRANSACTION;
UPDATE dbo.AccountTxnLab SET balance = balance - 50
WHERE account_number = 'A-101';
SELECT balance AS pending_balance FROM dbo.AccountTxnLab WHERE account_number = 'A-101';
ROLLBACK TRANSACTION;
SELECT balance AS restored_balance FROM dbo.AccountTxnLab WHERE account_number = 'A-101';
GO

-- 04 A  检查余额约束。
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.AccountTxnLab SET balance = balance - 500
    WHERE account_number = 'A-101';
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS error_number;
END CATCH;
SELECT account_number, balance FROM dbo.AccountTxnLab ORDER BY account_number;
GO

-- 05 A  开启事务并持锁，运行后保持连接。
BEGIN TRANSACTION;
UPDATE dbo.AccountTxnLab SET balance = balance - 30
WHERE account_number = 'A-101';
SELECT @@SPID AS session_a, @@TRANCOUNT AS open_transactions,
       balance AS uncommitted_balance
FROM dbo.AccountTxnLab WHERE account_number = 'A-101';
GO

-- 06 B  新建查询窗口，执行未提交读。
USE BankLab_4004;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SELECT @@SPID AS session_b, balance AS dirty_balance
FROM dbo.AccountTxnLab WHERE account_number = 'A-101';
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

-- 07 B  验证已提交读的锁超时 1222。
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
SET LOCK_TIMEOUT 3000;
SELECT balance FROM dbo.AccountTxnLab WHERE account_number = 'A-101';
SET LOCK_TIMEOUT -1;
GO

-- 08 A  回滚，释放锁。
ROLLBACK TRANSACTION;
GO

-- 09 B  读取已提交余额。
SET LOCK_TIMEOUT 3000;
SELECT @@SPID AS session_b, balance AS committed_balance
FROM dbo.AccountTxnLab WHERE account_number = 'A-101';
SET LOCK_TIMEOUT -1;
GO

-- 10 A  模拟扣款后连接中断，执行后记录 @@SPID。
BEGIN TRANSACTION;
UPDATE dbo.AccountTxnLab SET balance = balance - 80
WHERE account_number = 'A-101';
SELECT @@SPID AS session_a, @@TRANCOUNT AS open_transactions,
       balance AS pending_balance
FROM dbo.AccountTxnLab WHERE account_number = 'A-101';
GO

-- 11 B  核对 A 的当前会话号后，手动终止本次专用连接 A。下行只作示意，勿直接照用上次的会话号。
-- KILL <本次连接 A 的 SPID>;
SET LOCK_TIMEOUT 5000;
SELECT account_number, balance FROM dbo.AccountTxnLab ORDER BY account_number;
SELECT SUM(balance) AS total_balance FROM dbo.AccountTxnLab;
SET LOCK_TIMEOUT -1;
GO

