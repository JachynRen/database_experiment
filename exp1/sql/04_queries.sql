USE exp1_bank;
SELECT 'Q01 all accounts' AS experiment;
SELECT * FROM account ORDER BY account_number;
SELECT 'Q02 distinct branches' AS experiment;
SELECT DISTINCT branch_name FROM account ORDER BY branch_name;
SELECT 'Q03 arithmetic expression' AS experiment;
SELECT loan_number,branch_name,amount,amount*100 AS amount_times_100 FROM loan ORDER BY loan_number;
SELECT 'Q04 Perryridge loans above 1200' AS experiment;
SELECT loan_number FROM loan WHERE branch_name='Perryridge' AND amount>1200 ORDER BY loan_number;
SELECT 'Q05 loans between 900 and 1300' AS experiment;
SELECT loan_number,amount FROM loan WHERE amount BETWEEN 900 AND 1300 ORDER BY amount,loan_number;
SELECT 'Q06 customers with loans' AS experiment;
SELECT b.customer_name,l.loan_number,l.amount FROM borrower b JOIN loan l ON b.loan_number=l.loan_number ORDER BY b.customer_name;
SELECT 'Q07 street contains Main' AS experiment;
SELECT customer_name FROM customer WHERE customer_street LIKE '%Main%' ORDER BY customer_name;
SELECT 'Q08 union account or loan customers' AS experiment;
(SELECT customer_name FROM depositor) UNION (SELECT customer_name FROM borrower) ORDER BY customer_name;
SELECT 'Q09 intersection account and loan customers' AS experiment;
SELECT DISTINCT d.customer_name FROM depositor d WHERE EXISTS
 (SELECT 1 FROM borrower b WHERE b.customer_name=d.customer_name) ORDER BY d.customer_name;
SELECT 'Q10 difference account but no loan' AS experiment;
SELECT DISTINCT d.customer_name FROM depositor d WHERE NOT EXISTS
 (SELECT 1 FROM borrower b WHERE b.customer_name=d.customer_name) ORDER BY d.customer_name;
SELECT 'Q11 Perryridge average balance' AS experiment;
SELECT ROUND(AVG(balance),2) AS avg_balance FROM account WHERE branch_name='Perryridge';
SELECT 'Q12 customer counts' AS experiment;
SELECT COUNT(*) AS customer_count FROM customer;
SELECT COUNT(DISTINCT customer_name) AS distinct_depositor_count FROM depositor;
SELECT 'Q13 average balance by branch' AS experiment;
SELECT branch_name,ROUND(AVG(balance),2) AS avg_balance FROM account GROUP BY branch_name ORDER BY branch_name;
SELECT 'Q14 null loan amounts' AS experiment;
SELECT loan_number FROM loan WHERE amount IS NULL;
SELECT 'Q15 branches with average balance above 500' AS experiment;
SELECT branch_name,avg_balance FROM
 (SELECT branch_name,ROUND(AVG(balance),2) AS avg_balance FROM account GROUP BY branch_name) result
WHERE avg_balance>500 ORDER BY branch_name;
SELECT 'Q16 customers with accounts at every Brooklyn branch' AS experiment;
SELECT DISTINCT d.customer_name FROM depositor d WHERE NOT EXISTS (
 SELECT 1 FROM branch br WHERE br.branch_city='Brooklyn' AND NOT EXISTS (
  SELECT 1 FROM depositor d2 JOIN account a2 ON a2.account_number=d2.account_number
  WHERE d2.customer_name=d.customer_name AND a2.branch_name=br.branch_name
 )) ORDER BY d.customer_name;
SELECT 'Q17 inner join' AS experiment;
SELECT l.branch_name,b.customer_name,l.loan_number,l.amount FROM loan l
INNER JOIN borrower b ON l.loan_number=b.loan_number ORDER BY l.loan_number;
SELECT 'Q18 left outer join' AS experiment;
SELECT l.loan_number,l.branch_name,b.customer_name,l.amount FROM loan l
LEFT JOIN borrower b ON l.loan_number=b.loan_number ORDER BY l.loan_number;
SELECT 'Q19 full outer join emulation' AS experiment;
SELECT br.branch_name,br.branch_city,a.account_number,a.balance
FROM branch br LEFT JOIN account a ON br.branch_name=a.branch_name
UNION ALL
SELECT br.branch_name,br.branch_city,a.account_number,a.balance
FROM branch br RIGHT JOIN account a ON br.branch_name=a.branch_name
WHERE br.branch_name IS NULL
ORDER BY branch_name,account_number;
SELECT 'Q20 index plan' AS experiment;
EXPLAIN SELECT * FROM account WHERE branch_name='Brighton';
