# 数据库课程实验报告 SQL 实验

> 姓名、学号、专业、年级、院系和邮箱请在提交前补充。

## 一 实验目的

使用 MySQL 8.0 完成银行数据库模式定义、数据维护、索引、基础与复杂查询、连接、视图和触发器操作；理解关系模型约束、集合语义、除法查询及 MySQL 与 Transact-SQL 的方言差异。

## 二 实验环境

- 操作系统：macOS arm64
- 数据库客户端：MySQL Community 8.0.46
- 存储引擎：InnoDB
- 数据库：`exp1_bank`
- 工程入口：`../exp1/run_experiment.sh`

当前机器已安装 MySQL 8.0.46 客户端和服务器程序，但系统 MySQL 服务未启动。隔离实例初始化时服务器进程异常退出（signal 11），因此本报告不把预期结果冒充为实测结果。启动系统 MySQL 服务后运行工程入口即可生成完整执行记录和自动核验记录。

## 三 数据库设计

实验建立 `branch`、`customer`、`account`、`loan`、`depositor`、`borrower` 六个业务表，以及触发器审计表 `account_audit`。各表均使用 InnoDB；主键、外键、非空约束和金额非负检查共同保证数据完整性。

InnoDB 按主键聚集组织数据，因此 `account(account_number)` 主键承担聚集索引作用。另在账户支行、贷款支行和账户余额字段建立二级 B-tree 索引，并执行一次余额索引的删除与重建，以对应题目中的索引操作。

## 四 实验内容与步骤

1. 执行 `01_schema.sql` 重建数据库、基本表、约束和索引。
2. 执行 `02_data.sql`，在事务内装载 8 个支行、13 个客户、7 个账户、8 笔贷款以及存款人与借款人关系。
3. 执行 `03_dml.sql`，完成插入、更新、删除并回滚，验证可重复执行性。
4. 执行 `04_queries.sql`，完成投影、选择、排序、模糊匹配、并交差、聚集、分组、空值、相关子查询、关系除法、内外连接和执行计划分析。
5. 执行 `05_views_triggers.sql`，创建三个视图和余额变更审计触发器，并在事务内验证后回滚。
6. 执行 `verify.sql`，核对表数、记录数、视图、触发器、索引和外键数量。

## 五 关键 SQL 与分析

### 复杂查询

“找出在 Brooklyn 的所有支行都有账户的客户”采用双重 `NOT EXISTS` 表达关系除法：不存在某个 Brooklyn 支行，使该客户在该支行不存在账户。该写法能够正确处理支行集合并保持关系语义清晰。

```sql
SELECT DISTINCT d.customer_name
FROM depositor d
WHERE NOT EXISTS (
  SELECT 1 FROM branch br
  WHERE br.branch_city = 'Brooklyn'
    AND NOT EXISTS (
      SELECT 1 FROM depositor d2
      JOIN account a2 ON a2.account_number = d2.account_number
      WHERE d2.customer_name = d.customer_name
        AND a2.branch_name = br.branch_name
    )
);
```

### 视图

`customer1` 汇总账户客户与支行；`all_customer` 使用 `UNION` 汇总存款与贷款客户；`loan_view` 演示视图列重命名。视图封装连接逻辑，但不复制基础表数据。

### 触发器

`trg_account_balance_audit` 在账户余额更新后写入旧值、新值和时间。通过 MySQL 的空安全等于运算符 `<=>` 判断变化，避免普通比较遇到空值时产生未知结果。

### 方言差异

- MySQL 不支持 SQL Server 的 `CREATE CLUSTERED INDEX`；InnoDB 主键天然为聚集索引。
- MySQL 8.0 不支持 `FULL OUTER JOIN`；脚本使用左连接与右连接的 `UNION ALL` 模拟。
- SQL Server 的 `SELECT ... INTO newtable` 在 MySQL 中应改为 `CREATE TABLE newtable AS SELECT ...`。
- 触发器脚本需要 `DELIMITER` 临时修改语句终止符。

## 六 结果与核验

运行 `./run_experiment.sh` 后，应生成：

- `exp1/results/experiment_output.txt`：SQL、查询结果和执行计划的完整记录。
- `exp1/results/verification.txt`：每项实际值与期望值的核验记录。

核验期望为：7 个基本表、8 个支行、13 个客户、7 个账户、8 笔贷款、7 条存款关系、7 条借款关系、3 个视图、1 个触发器、3 个命名索引和 6 个外键。只有全部实际值等于期望值，脚本才输出 `ALL CHECKS PASSED`。

## 七 问题分析与结论

本次工程已完成 MySQL 版 SQL 脚本、可重复运行入口和自动核验逻辑。实施中发现本机 MySQL 客户端虽然可用，但服务器服务未启动；以普通用户初始化隔离实例时，`mysqld 8.0.46` 在启动组件阶段发生 signal 11。该问题属于运行环境，而不是 SQL 语句错误。解决方式是从系统设置启动已安装的 MySQL 服务，或修复/重装服务器后再运行入口脚本。

从设计上看，主外键和检查约束能够阻止孤立关系及负金额；事务使 DML 演示不污染基准数据；视图复用连接逻辑；触发器提供余额变更审计。启动服务并通过自动核验后，即可形成最终可提交的实验执行证据。
