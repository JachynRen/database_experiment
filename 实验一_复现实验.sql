/* 任健鑫 2025E8009064004 | SQL Server 2012
   本文件按原始截图的执行顺序记录各批次。首次完整复现请在新查询窗口中运行。
   本机已存在 BankLab_4004；若从头重做，请把下列 CREATE DATABASE 与 USE 中的库名同时改成一个新名称。
   只复核索引时，进入已有实验库后单独运行 CREATE CLUSTERED INDEX 至 DROP INDEX 及其后的核对查询。
*/
CREATE DATABASE BankLab_4004;
GO
USE BankLab_4004;
SELECT DB_NAME() AS database_name,
       SERVERPROPERTY('ProductVersion') AS engine_version,
       SERVERPROPERTY('Edition') AS edition;
GO

CREATE TABLE dbo.account (
    account_number char(5) PRIMARY KEY NONCLUSTERED,
    branch_name varchar(20) NOT NULL,
    balance decimal(12,2) NOT NULL CHECK (balance >= 0)
);
INSERT dbo.account VALUES ('A-101','downtown',500),('A-102','perryridge',400),
 ('A-201','brighton',900),('A-215','mianus',700),('A-217','brighton',750),
 ('A-222','redwood',700),('A-305','round hill',350);
SELECT index_id, type_desc, is_primary_key FROM sys.indexes
WHERE object_id=OBJECT_ID('dbo.account') ORDER BY index_id;
SELECT COUNT(*) AS accounts,SUM(balance) AS total FROM dbo.account;
GO

CREATE CLUSTERED INDEX acco ON account (account_number);
SELECT i.name,i.index_id,i.type_desc,c.name AS key_column,ic.key_ordinal
FROM sys.indexes i
JOIN sys.index_columns ic ON ic.object_id=i.object_id AND ic.index_id=i.index_id
JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id
WHERE i.object_id=OBJECT_ID('dbo.account') AND i.name='acco';
SELECT COUNT(*) AS accounts,SUM(balance) AS total FROM dbo.account;
GO

DROP INDEX account.acco;
SELECT index_id,type_desc,is_primary_key FROM sys.indexes
WHERE object_id=OBJECT_ID('dbo.account') ORDER BY index_id;
SELECT COUNT(*) AS remaining_acco FROM sys.indexes
WHERE object_id=OBJECT_ID('dbo.account') AND name='acco';
SELECT COUNT(*) AS accounts,SUM(balance) AS total FROM dbo.account;
GO

BEGIN TRANSACTION;
INSERT dbo.account OUTPUT 'insert' AS stage,inserted.balance VALUES ('A-999','brighton',100);
UPDATE dbo.account SET balance=150 OUTPUT 'update' AS stage,inserted.balance
WHERE account_number='A-999';
DELETE dbo.account OUTPUT 'delete' AS stage,deleted.balance WHERE account_number='A-999';
ROLLBACK TRANSACTION;
GO

CREATE VIEW dbo.branch_balance AS
SELECT branch_name, COUNT(*) AS accounts,
       SUM(balance) AS total, CAST(AVG(balance) AS decimal(12,2)) AS mean_balance
FROM dbo.account GROUP BY branch_name;
GO
SELECT * FROM dbo.branch_balance WHERE mean_balance > 500
ORDER BY mean_balance DESC,branch_name;
GO

CREATE TABLE dbo.depositor (customer_name varchar(20) NOT NULL,
 account_number char(5) NOT NULL REFERENCES dbo.account(account_number),
 PRIMARY KEY(customer_name,account_number));
INSERT dbo.depositor VALUES ('hayes','A-102'),('johnson','A-101'),('johnson','A-201'),
 ('jones','A-217'),('lindsay','A-222'),('smith','A-215'),('turner','A-305');
SELECT d.customer_name,COUNT(*) AS accounts,SUM(a.balance) AS total
FROM dbo.depositor d JOIN dbo.account a ON d.account_number=a.account_number
GROUP BY d.customer_name HAVING COUNT(*)>1;
GO

CREATE TABLE dbo.balance_log(account_number char(5),old_balance decimal(12,2),new_balance decimal(12,2));
GO
CREATE TRIGGER dbo.log_balance ON dbo.account AFTER UPDATE AS
INSERT dbo.balance_log SELECT i.account_number,d.balance,i.balance
FROM inserted i JOIN deleted d ON i.account_number=d.account_number
WHERE i.balance<>d.balance;
GO
BEGIN TRANSACTION;
UPDATE dbo.account SET balance=balance+10 WHERE branch_name='brighton';
SELECT * FROM dbo.balance_log ORDER BY account_number;
ROLLBACK TRANSACTION;
SELECT COUNT(*) AS logs_after_rollback FROM dbo.balance_log;


GO

DECLARE @A TABLE (name varchar(20));
DECLARE @B TABLE (name varchar(20));
INSERT @A VALUES ('johnson'), ('jones');
INSERT @B VALUES ('johnson');
SELECT name FROM @A UNION SELECT name FROM @B;
SELECT name FROM @A INTERSECT SELECT name FROM @B;
SELECT name FROM @A EXCEPT SELECT name FROM @B;

GO

DECLARE @required TABLE (account_number char(5));
INSERT @required VALUES ('A-101'), ('A-201');
SELECT DISTINCT d.customer_name
FROM dbo.depositor d
WHERE NOT EXISTS (
  SELECT 1 FROM @required r WHERE NOT EXISTS (
    SELECT 1 FROM dbo.depositor x
    WHERE x.customer_name = d.customer_name
      AND x.account_number = r.account_number));

GO

DECLARE @sample TABLE (account_no char(5) PRIMARY KEY,
    branch varchar(20), city varchar(20));
INSERT @sample VALUES ('A-101','brighton','CityA'),
                      ('A-201','brighton','CityB');
SELECT branch, COUNT(DISTINCT city) AS city_count
FROM @sample GROUP BY branch
HAVING COUNT(DISTINCT city) > 1;

GO
-- 实验目的（2）：比较普通投影与去重投影
SELECT customer_name FROM dbo.depositor;
SELECT DISTINCT customer_name FROM dbo.depositor;
