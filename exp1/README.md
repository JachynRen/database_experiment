# 实验 1 SQL 实验工程

本工程使用 MySQL 8.0 完成银行数据库上的 DDL、DML、索引、查询、视图和触发器实验。脚本可重复执行，不依赖图形化客户端。

## 文件说明

- `sql/01_schema.sql`：创建数据库、基本表、约束和索引
- `sql/02_data.sql`：装载实验数据
- `sql/03_dml.sql`：可回滚的增删改实验
- `sql/04_queries.sql`：基础、集合、聚集、复杂和连接查询
- `sql/05_views_triggers.sql`：视图和触发器
- `run_experiment.sh`：一键重建数据库并生成实验记录
- `verify.sql`：核验表、数据、视图、索引、触发器和外键
- `results/`：运行后产生的执行与核验记录

## 运行方法

先启动 MySQL Server，再执行：

```bash
cd exp1
./run_experiment.sh
```

默认通过 `/tmp/mysql.sock` 使用 root 用户连接。也可指定参数：

```bash
MYSQL_SOCKET=/path/to/mysql.sock MYSQL_USER=root MYSQL_PASSWORD='密码' ./run_experiment.sh
```

成功时末尾显示 `ALL CHECKS PASSED`。InnoDB 按主键聚集存储，`account_number` 主键对应 SQL Server 示例中的聚集索引；工程另建支行字段的二级 B-tree 索引用于查询计划实验。
