-- 切换到学习用的数据库
CREATE DATABASE IF NOT EXISTS db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db;

DROP TABLE IF EXISTS `account`;

-- 事务: 事务的四大特性: 原子性, 一致性, 隔离性, 持久性
-- 转账的操作
CREATE TABLE `account` (
  `id`     INT PRIMARY KEY AUTO_INCREMENT,
  `name`   VARCHAR(20),
  `salary` DECIMAL(10, 2)
);
-- 添加数据
INSERT INTO `account` (`name`, `salary`) VALUES ('张三', 1000),
                                                ('李四', 1000);

-- 查看 MySQL 是否开启自动提交事务, @@autocommit 的值为 1 表示开启, 0 表示关闭
SELECT @@autocommit;
-- 关闭自动提交事务
SET autocommit = 0;

BEGIN; -- 开启事务
UPDATE `account` SET `salary` = `salary` - 500 WHERE `name` = '张三';
UPDATE `account` SET `salary` = `salary` + 500 WHERE `name` = '李四';
SELECT * FROM `account`;
COMMIT; -- 提交事务

-- 事务原理 (InnoDB): 事务中的修改会写入 undo/redo 日志并更新内存中的数据页;
-- COMMIT 时按 innodb_flush_log_at_trx_commit 将 redo 日志刷盘, 数据页由后台线程异步刷盘
BEGIN;
UPDATE `account` SET `salary` = `salary` - 500 WHERE `name` = '张三';
-- 出现异常, 在整体的事务中, 只要有一个操作失败, 整个事务都会回滚
UPDATE `account` SET `salary` = `salary` + 500 WHERE `name` = '李四';
SELECT * FROM `account`;
ROLLBACK; -- 回滚事务

BEGIN;
UPDATE `account` SET `salary` = `salary` - 500 WHERE `name` = '张三';
SAVEPOINT a; -- 设置保存点
UPDATE `account` SET `salary` = `salary` + 500 WHERE `name` = '李四';
-- 第二条 SQL 出现异常, 回滚到保存点, 第一条 SQL 仍然有效
ROLLBACK TO a; -- 回滚到保存点
COMMIT; -- 提交事务, 只有第一条 SQL 生效

/*
事务的隔离级别:
  - READ UNCOMMITTED: 一个事务可以读取另一个事务未提交的数据, 可能会导致脏读
    脏读是指一个事务读取到了另一个事务未提交的数据, 可能会导致数据不一致的问题
  - READ COMMITTED: 一个事务只能读取另一个事务已提交的数据, 可以避免脏读
  - REPEATABLE READ: InnoDB 默认隔离级别, 在同一事务中多次执行普通 SELECT 时基于首次快照读创建的 ReadView 读取一致快照, 可以避免不可重复读
    不可重复读是指在一个事务中, 多次读取同一数据时, 读取到的数据可能不同, 这通常是因为在两次读取之间, 另一个事务修改了该数据
  - SERIALIZABLE: 最高的隔离级别, 读操作会被隐式加上共享锁 (相当于 FOR SHARE), 读写互相阻塞, 可以避免幻读
    幻读是指在一个事务中, 当它多次执行相同的查询时, 结果集却不同, 这通常是因为在两次查询之间, 另一个事务插入了新的数据, 导致结果集发生变化
    补充: InnoDB 在默认的 REPEATABLE READ 级别下, 普通 SELECT 走 MVCC 快照读, 当前读 (加锁读/更新) 会通过临键锁 (Next-Key Lock) 阻止插入, 幻读主要出现在同一事务中混用快照读与当前读的场景
 */

-- 设置全局的隔离级别为 READ COMMITTED, 可以避免脏读的发生
-- 不建议设置全局的隔离级别, 因为会影响之后新建的所有连接 (已建立的连接不受影响)
SET GLOBAL TRANSACTION ISOLATION LEVEL READ COMMITTED;

-- 设置当前会话的隔离级别为 REPEATABLE READ, 可以避免不可重复读的发生, MySQL 默认的隔离级别
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;

-- 设置当前会话的隔离级别为 SERIALIZABLE, 可以避免幻读的发生
SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;

-- 查看当前会话的隔离级别
SELECT @@transaction_isolation;

-- 查看全局的隔离级别
SELECT @@global.transaction_isolation;

-- 恢复默认设置, 避免影响后续的脚本
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ; -- 恢复当前会话的隔离级别
SET GLOBAL TRANSACTION ISOLATION LEVEL REPEATABLE READ;  -- 恢复全局的隔离级别 (只对之后新建的连接生效)
SET autocommit = 1;                                      -- 恢复自动提交
