-- 切换到学习用的数据库
CREATE DATABASE IF NOT EXISTS db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db;

-- 时区持久化设置: 在配置文件 ([mysqld] 下) 添加 default-time-zone='+08:00'(宿主机通常为 /etc/my.cnf, Docker 挂载目录为 /etc/mysql/conf.d/*.cnf)
SELECT @@global.time_zone, @@session.time_zone; -- 查看当前时区设置
-- 动态修改时区 (仅内存生效, 重启失效)
SET GLOBAL time_zone = '+08:00'; -- 设置全局默认时区, 影响之后建立的新连接
SET SESSION time_zone = '+08:00'; -- 设置当前会话时区, 立即生效, 仅影响当前连接

-- mysql_05 创建的 user_favorite 表有指向 users 的外键, 需要先删除, 否则 users 删不掉
DROP TABLE IF EXISTS `user_favorite`;
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id`          INT PRIMARY KEY AUTO_INCREMENT,
  `username`    VARCHAR(20),
  `birthday`    DATE,
  -- TIMESTAMP 特性说明
  --   1. 存储空间为 4 字节 (不含小数秒精度)
  --   2. 写入时: 将当前会话 (Session) 的时区时间转换为 UTC 存储
  --   3. 读取时: 将存储的 UTC 时间转换为当前会话 (Session) 的时区展示
  --   4. 如果会话时区不一致, 读取到的时间会自动变化 (例如跨时区查询)
  --   5. 表示范围: 1970-01-01 00:00:01 UTC~2038-01-19 03:14:07 UTC (2038 年问题), 需要更大范围时使用 DATETIME (MySQL 5.6.4+ 占 5 字节, 存储与时区无关)
  `create_time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `update_time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

INSERT INTO `users` (`username`, `birthday`) VALUES ('张三', '1990-01-01'),
                                                    ('李四', '1991-02-02'),
                                                    ('王五', '1992-03-03');

SELECT * FROM `users`;

-- 切换当前会话时区为 UTC, 观察 TIMESTAMP 字段自动转换, DATE 字段不变
SET SESSION time_zone = '+00:00';
SELECT * FROM `users`;
-- 恢复当前会话时区为东八区
SET SESSION time_zone = '+08:00';
