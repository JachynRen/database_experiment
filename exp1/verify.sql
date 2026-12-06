USE exp1_bank;
SELECT 'table_count',COUNT(*),7 FROM information_schema.tables
 WHERE table_schema='exp1_bank' AND table_type='BASE TABLE';
SELECT 'branch_rows',COUNT(*),8 FROM branch;
SELECT 'customer_rows',COUNT(*),13 FROM customer;
SELECT 'account_rows',COUNT(*),7 FROM account;
SELECT 'loan_rows',COUNT(*),8 FROM loan;
SELECT 'depositor_rows',COUNT(*),7 FROM depositor;
SELECT 'borrower_rows',COUNT(*),7 FROM borrower;
SELECT 'view_count',COUNT(*),3 FROM information_schema.views WHERE table_schema='exp1_bank';
SELECT 'trigger_count',COUNT(*),1 FROM information_schema.triggers WHERE trigger_schema='exp1_bank';
SELECT 'named_index_count',COUNT(DISTINCT index_name),3 FROM information_schema.statistics
 WHERE table_schema='exp1_bank' AND index_name IN ('idx_account_branch','idx_loan_branch','idx_account_balance');
SELECT 'foreign_key_count',COUNT(*),6 FROM information_schema.referential_constraints
 WHERE constraint_schema='exp1_bank';
