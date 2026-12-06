USE exp1_bank;
CREATE VIEW customer1 AS SELECT a.branch_name,d.customer_name
FROM depositor d JOIN account a ON d.account_number=a.account_number;
CREATE VIEW all_customer AS
SELECT a.branch_name,d.customer_name FROM depositor d JOIN account a ON d.account_number=a.account_number
UNION
SELECT l.branch_name,b.customer_name FROM borrower b JOIN loan l ON b.loan_number=l.loan_number;
CREATE VIEW loan_view (`支行名`,`资产`) AS SELECT branch_name,amount FROM loan;
CREATE TABLE account_audit (
  audit_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  account_number VARCHAR(20) NOT NULL,
  old_balance DECIMAL(12,2) NOT NULL,
  new_balance DECIMAL(12,2) NOT NULL,
  changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
DELIMITER $$
CREATE TRIGGER trg_account_balance_audit AFTER UPDATE ON account FOR EACH ROW
BEGIN
  IF NOT (OLD.balance <=> NEW.balance) THEN
    INSERT INTO account_audit(account_number,old_balance,new_balance)
    VALUES(OLD.account_number,OLD.balance,NEW.balance);
  END IF;
END$$
DELIMITER ;
START TRANSACTION;
UPDATE account SET balance=balance+50 WHERE account_number='A-101';
SELECT 'view all_customer' AS experiment;
SELECT * FROM all_customer ORDER BY branch_name,customer_name;
SELECT 'trigger audit row' AS experiment;
SELECT account_number,old_balance,new_balance FROM account_audit ORDER BY audit_id DESC LIMIT 1;
ROLLBACK;
