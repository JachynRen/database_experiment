Transact-SQL演示
/*基本表操作DDL*/
/*基本表索引操作*/
/*基本表操作：创建索引*/
Create CLUSTERED index acco on account (account_number)

/*基本表操作：删除索引，account：表名，acco：索引名*/
drop index account.acco
