-- 切换到学习用的数据库
CREATE DATABASE IF NOT EXISTS db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db;

-- 获取当前系统日期和时间
SELECT NOW();
-- 获取当前系统日期
SELECT CURDATE();
-- 获取当前系统时间
SELECT CURTIME();
-- 获取年, 月, 日, 时, 分, 秒
SELECT YEAR(NOW()), MONTH(NOW()), DAY(NOW()), HOUR(NOW()), MINUTE(NOW()), SECOND(NOW());

DROP TABLE IF EXISTS `student`;
CREATE TABLE `student` (
  `id`       INT PRIMARY KEY AUTO_INCREMENT,
  `name`     VARCHAR(20) NOT NULL,
  `birthday` DATE        NOT NULL
);
INSERT INTO `student` (`name`, `birthday`) VALUES ('张三', '2000-01-01'),
                                                  ('李四', '2001-02-02'),
                                                  ('王五', '2002-03-03');

-- CONCAT 连接字符串
SELECT `name` AS 姓名, CONCAT(MONTH(`birthday`), '月', DAY(`birthday`), '日') AS 生日 FROM `student`;

-- mysql_05 创建的 user_favorite 表有指向 users 的外键, 需要先删除, 否则 users 删不掉
DROP TABLE IF EXISTS `user_favorite`;
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id`     INT PRIMARY KEY AUTO_INCREMENT,
  `name`   VARCHAR(20) NOT NULL,
  -- DEFAULT 当插入数据时, 如果没有指定该字段的值, 则使用默认值
  `gender` TINYINT DEFAULT 1,
  `age`    INT NOT NULL
);

INSERT INTO `users` VALUES (NULL, '张三', 1, 20),
                           (NULL, '李四', 1, 21),
                           (NULL, '王五', 1, 22);
INSERT INTO `users` (`name`, `age`) VALUES ('赵六', 23);

-- CASE 表达式
UPDATE `users`
SET `gender` = CASE `gender`
                 WHEN 1 THEN 2
                 WHEN 2 THEN 1
                 ELSE 0
               END
WHERE `id` IN (1, 2);

SELECT `id`,
       `name`,
       CASE `gender`
         WHEN 1 THEN '男'
         WHEN 2 THEN '女'
         ELSE '未知'
       END AS 性别,
       `age`
FROM `users`;

-- IF 函数
SELECT `id`,
       `name`,
       IF(`gender` = 1, '男', '女') AS 性别,
       `age`
FROM `users`;

-- CHAR_LENGTH 和 LENGTH 函数, CHAR_LENGTH 函数返回字符串的字符数, LENGTH 函数返回字符串的字节数
SELECT CHAR_LENGTH('hello'), LENGTH('hello');
SELECT CHAR_LENGTH('你好'), LENGTH('你好');
-- UPPER 函数, 将字符串转换为大写
SELECT UPPER('hello');
-- LOWER 函数, 将字符串转换为小写
SELECT LOWER('HELLO');
-- 截取字符串, 索引从 1 开始
SELECT SUBSTRING('hello', 1, 3);
-- TRIM 函数, 去掉字符串两端的空格
SELECT TRIM(' hello ');
-- 获取随机数
SELECT RAND();
-- 四舍五入
SELECT ROUND(3.1415926, 2);
-- 向下取整
SELECT FLOOR(3.1415926);
-- 向上取整
SELECT CEIL(3.1415926);
-- 截取数字, 保留小数点后两位, 且不四舍五入
SELECT TRUNCATE(3.1415926, 2);
-- 获取最小值
SELECT LEAST(1, 2, 3, 4, 5);
