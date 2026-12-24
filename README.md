# mysql-study

## 1. 数据库相关概念

### 1.1 数据库

- 存储和管理数据的仓库，数据以有组织的方式进行存储
- 数据库英文名是 `Database`，简称 `DB`

### 1.2 数据库管理系统

- 管理数据库的大型软件
- 数据库管理系统英文名是 `Database Management System`，简称 `DBMS`

### 1.3 SQL

- 结构化查询语言（`Structured Query Language`），是一种用于查询，操作和管理数据库的语言
- SQL 是关系型数据库的标准语言，但不同数据库实现存在差异

### 1.4 常见的关系型数据库管理系统

| 数据库 | 开发公司/组织 | 类型 | 特点 | 适用场景 |
| ---------------- | ---------------------------- | ------------- | ---------------------------------------------------------------------- | ------------------------------------- |
| **MySQL** | MySQL AB → Oracle | 开源 RDBMS | 轻量级、易用、跨平台、社区活跃；在读操作上性能优异 | 网站后台、互联网应用、中小型系统 |
| **Oracle** | Oracle Corporation | 商业 RDBMS | 高性能、高可用性、安全性强；支持分布式处理和复杂事务；功能最全面 | 大型企业级应用、金融、电信、政府系统 |
| **SQL Server** | Microsoft | 商业 RDBMS | 与 Windows 生态紧密结合；支持 T-SQL，强事务处理，图形化管理工具 | 企业信息系统，ERP，数据仓库，Web 应用 |
| **PostgreSQL** | 开源社区（UC Berkeley 起源） | 开源 ORDBMS | 功能强大，支持复杂查询，事务完整性，多版本并发控制（MVCC）；扩展性极佳 | 科研，金融，GIS，复杂数据处理系统 |

## 2. MySQL

### 2.1 安装 MySQL

```bash
docker pull mysql:8.4.13
```

### 2.2 启动 MySQL 容器

```bash
docker run -d \
  --name mysql \
  --restart=unless-stopped \
  -p 3306:3306 \
  -e MYSQL_ROOT_PASSWORD=root \
  -v $HOME/mysql/data:/var/lib/mysql \
  -v $HOME/mysql/conf:/etc/mysql/conf.d \
  mysql:8.4.13
```

> **注意**：MySQL 8.4 官方镜像基于 Oracle Linux 9，不再提供 `-bookworm` 等 Debian 变体标签；
> `$HOME/mysql/...` 会在 shell 中自动展开为当前用户的家目录（如 `/home/xxx/mysql/...`），命令可直接复制使用；
> `docker-compose.yml` 中请改写为 `${HOME}/mysql/...`；
> 生产环境建议使用固定路径（如 `/opt/mysql/data`），不依赖某个用户的家目录；
> 挂载 `/etc/mysql/conf.d` 时，确保宿主机目录下的配置文件后缀为 `.cnf`，否则不会被 MySQL 识别

在宿主机配置目录中创建 `my.cnf` 配置示例：

```ini
[mysqld]
# 主从复制或集群环境中必须配置 server-id, 每个节点的 server-id 必须唯一
server-id=1

# 基础设置
skip-name-resolve                   # 禁用 DNS 解析, 加快连接速度
character-set-server=utf8mb4        # 字符集
collation-server=utf8mb4_0900_ai_ci # 排序规则

# 网络
port=3306                           # 监听端口
bind-address=0.0.0.0                # 绑定所有 IP 地址, 允许远程连接 (不建议在生产环境中使用)

# 安全
local-infile=0                      # 禁止加载本地文件, 防止潜在的安全漏洞

# 性能优化
default_storage_engine=InnoDB
innodb_buffer_pool_size=1G          # 建议设置为物理内存的 60-70%
innodb_redo_log_capacity=512M       # 重做日志总容量, MySQL 8.0.30+ 推荐用法, 替代已废弃的 innodb_log_file_size
innodb_log_buffer_size=16M          # 重做日志缓冲区的大小
innodb_flush_log_at_trx_commit=1    # 每次事务提交时写入日志并刷盘, 保证事务安全
innodb_buffer_pool_instances=1      # 缓冲池实例的数量, 每 GB 内存建议设置为 1 个实例
innodb_file_per_table=1             # 每个表独立存储在文件中, 方便管理和备份

# 连接优化
max_connections=500                 # 根据业务并发调整
wait_timeout=300                    # 连接超时, 避免僵尸连接
interactive_timeout=300             # 交互超时

# 日志
# log_error=/var/lib/mysql/mysql-error.log  # 容器环境建议保持默认 (输出到 stderr), 以便通过 docker logs 查看
slow_query_log=1
slow_query_log_file=/var/lib/mysql/mysql-slow.log
long_query_time=2                   # 超过 2 秒的查询记录下来
log_queries_not_using_indexes=1     # 记录未使用索引的查询

# 其他优化
tmp_table_size=256M                 # 临时表的最大大小
max_heap_table_size=256M            # 最大堆表的大小
```

## 3. SQL 脚本目录

按学习顺序编号，每个文件对应一个主题：

| 文件 | 主题 |
| ----------------------------------- | --------------------------------------------------- |
| [`mysql_01.sql`](mysql_01.sql) | 数据库创建与操作（CREATE/DROP/SHOW/USE DATABASE） |
| [`mysql_02.sql`](mysql_02.sql) | 表的创建与操作，CRUD，查询条件 |
| [`mysql_03.sql`](mysql_03.sql) | 排序、聚合函数、分组、分页 |
| [`mysql_04.sql`](mysql_04.sql) | 主键与外键、级联更新/删除 |
| [`mysql_05.sql`](mysql_05.sql) | 一对多 & 多对多关系建模 |
| [`mysql_06.sql`](mysql_06.sql) | 多表查询（内/外连接、子查询） |
| [`mysql_07.sql`](mysql_07.sql) | 常用函数（日期，字符串，数学，CASE/IF） |
| [`mysql_08.sql`](mysql_08.sql) | 事务（ACID，隔离级别） |
| [`mysql_09.sql`](mysql_09.sql) | 索引（创建/查看/失效）与存储过程批量造数 |
| [`mysql_10.sql`](mysql_10.sql) | 时区与 TIMESTAMP |
