-- 切换到学习用的数据库
CREATE DATABASE IF NOT EXISTS db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db;

-- 用于查看 MySQL 数据库中 InnoDB 存储引擎的行级操作统计信息
SHOW GLOBAL STATUS LIKE 'Innodb_rows%';

-- mysql_05 创建的 user_favorite 表有指向 users 的外键, 需要先删除, 否则 users 删不掉
DROP TABLE IF EXISTS `user_favorite`;
DROP TABLE IF EXISTS `users`;
-- password 使用 MD5 只是为了演示索引, 实际项目中应使用 bcrypt 等加盐的慢哈希算法存储密码
CREATE TABLE `users` (
  `id`       INT,
  `username` VARCHAR(20),
  `password` VARCHAR(255),
  `email`    VARCHAR(50)
);

-- 创建存储过程, 实现批量插入数据
-- 采用翻倍复制的方式: 每一轮把已插入的数据复制一份追加 (行数 1 -> 2 -> 4 -> 8 -> ...)
-- 达到 100 万行只需要约 20 条 INSERT, 比逐行插入 100 万次快数十倍; 每轮独立提交, 避免超大事务
DROP PROCEDURE IF EXISTS auto_insert;
DELIMITER $$
CREATE PROCEDURE auto_insert()
BEGIN
  DECLARE cnt  INT DEFAULT 1; -- 已插入的行数
  DECLARE take INT DEFAULT 0; -- 本轮要复制追加的行数
  START TRANSACTION;
  INSERT INTO `users` VALUES (1, 'user1', MD5(1), 'user1@qq.com');
  COMMIT;
  WHILE cnt < 1000000 DO
    SET take = LEAST(cnt, 1000000 - cnt); -- 最后一轮不足翻倍时, 只补齐到 100 万
    START TRANSACTION;
    INSERT INTO `users`
    SELECT `id` + cnt, CONCAT('user', `id` + cnt), MD5(`id` + cnt), CONCAT('user', `id` + cnt, '@qq.com')
    FROM (SELECT `id` FROM `users` WHERE `id` <= take) `t`;
    COMMIT;
    SET cnt = cnt + take;
  END WHILE;
END $$
DELIMITER ;
-- 执行存储过程
CALL auto_insert();

-- 查看存储过程
SHOW CREATE PROCEDURE auto_insert;
-- 删除存储过程
DROP PROCEDURE IF EXISTS auto_insert;

-- 建索引前查询, 此时没有索引, 全表扫描 100 万行, 明显感觉慢
SELECT * FROM `users` WHERE `id` = 22;
SELECT * FROM `users` WHERE `username` = 'user22';
SELECT * FROM `users` WHERE `email` = 'user22@qq.com';
-- 添加索引
ALTER TABLE `users` ADD PRIMARY KEY (`id`);
CREATE INDEX `index_username` ON `users` (`username`);
CREATE UNIQUE INDEX `index_email` ON `users` (`email`);

-- 查看索引
SHOW INDEX FROM `users`;

-- 建索引后再次执行相同的查询, 对比建索引前后的耗时;
-- EXPLAIN 可以看到 type 从 ALL (全表扫描) 变为 const/ref (索引查找)
SELECT * FROM `users` WHERE `id` = 22;
SELECT * FROM `users` WHERE `username` = 'user22';
SELECT * FROM `users` WHERE `email` = 'user22@qq.com';
EXPLAIN SELECT * FROM `users` WHERE `username` = 'user22';

-- 索引失效
SELECT * FROM `users` WHERE `username` LIKE '%user22'; -- 左模糊查询会导致索引失效

-- 删除索引
DROP INDEX `index_username` ON `users`;
DROP INDEX `index_email` ON `users`;
