DROP DATABASE IF EXISTS exp1_bank;
CREATE DATABASE exp1_bank CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE exp1_bank;

CREATE TABLE branch (
  branch_name VARCHAR(40) PRIMARY KEY,
  branch_city VARCHAR(40) NOT NULL,
  assets DECIMAL(15,2) NOT NULL CHECK (assets >= 0)
) ENGINE=InnoDB;
CREATE TABLE customer (
  customer_name VARCHAR(40) PRIMARY KEY,
  customer_street VARCHAR(80) NOT NULL,
  customer_city VARCHAR(40) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE account (
  account_number VARCHAR(20) PRIMARY KEY,
  branch_name VARCHAR(40) NOT NULL,
  balance DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (balance >= 0),
  CONSTRAINT fk_account_branch FOREIGN KEY (branch_name) REFERENCES branch(branch_name)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_account_branch (branch_name)
) ENGINE=InnoDB;
CREATE TABLE loan (
  loan_number VARCHAR(20) PRIMARY KEY,
  branch_name VARCHAR(40) NOT NULL,
  amount DECIMAL(12,2) NULL CHECK (amount IS NULL OR amount >= 0),
  CONSTRAINT fk_loan_branch FOREIGN KEY (branch_name) REFERENCES branch(branch_name)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_loan_branch (branch_name)
) ENGINE=InnoDB;
CREATE TABLE depositor (
  customer_name VARCHAR(40) NOT NULL,
  account_number VARCHAR(20) NOT NULL,
  PRIMARY KEY (customer_name, account_number),
  CONSTRAINT fk_depositor_customer FOREIGN KEY (customer_name) REFERENCES customer(customer_name)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_depositor_account FOREIGN KEY (account_number) REFERENCES account(account_number)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE borrower (
  customer_name VARCHAR(40) NOT NULL,
  loan_number VARCHAR(20) NOT NULL,
  PRIMARY KEY (customer_name, loan_number),
  CONSTRAINT fk_borrower_customer FOREIGN KEY (customer_name) REFERENCES customer(customer_name)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_borrower_loan FOREIGN KEY (loan_number) REFERENCES loan(loan_number)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- InnoDB 主键即聚集索引。以下演示二级索引的删除与重建。
CREATE INDEX idx_account_balance ON account(balance);
DROP INDEX idx_account_balance ON account;
CREATE INDEX idx_account_balance ON account(balance);
