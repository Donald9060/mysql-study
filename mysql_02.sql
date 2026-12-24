-- mysql_01 末尾删除了 db 数据库, 这里重新创建并切换
CREATE DATABASE IF NOT EXISTS db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db;

-- 判断表是否存在并删除 (同时清理重命名后的 student, 保证脚本可重复执行)
DROP TABLE IF EXISTS `stu`;
DROP TABLE IF EXISTS `student`;

-- `` 防止与关键字冲突, COMMENT 设置注释
CREATE TABLE `stu` (
  `id`      INT         COMMENT '学号',
  `name`    VARCHAR(20) COMMENT '姓名',
  `age`     INT         COMMENT '年龄',
  `gender`  TINYINT     COMMENT '1=男, 2=女',
  `math`    INT         COMMENT '数学成绩',
  `english` INT         COMMENT '英语成绩'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生表';

-- 查看表结构
DESC `stu`;
-- 查看某个数据库的所有表
SHOW TABLES;
-- 查看某个表的定义信息
SHOW CREATE TABLE `stu`;

-- 添加字段
ALTER TABLE `stu` ADD `birthday` DATE COMMENT '生日' AFTER `gender`;
ALTER TABLE `stu` ADD COLUMN `address` VARCHAR(20) COMMENT '地址' FIRST;
-- 修改字段名
ALTER TABLE `stu` CHANGE `birthday` `birth` DATE;
-- 修改字段类型
ALTER TABLE `stu` MODIFY `birth` DATETIME;
-- 删除字段
ALTER TABLE `stu` DROP `address`;
-- 修改表名
ALTER TABLE `stu` RENAME TO `student`;
-- 修改表的字符集, 只修改表的默认字符集, 影响之后新增的列, 已有列不变;
-- 需要转换已有列的数据时使用: ALTER TABLE `student` CONVERT TO CHARACTER SET utf8mb4;
ALTER TABLE `student` CHARACTER SET utf8mb4;

-- 插入所有字段
INSERT INTO `student` VALUES (1, '张三', 20, 1, '1999-01-01', 90, 80);
-- 插入部分字段
INSERT INTO `student` (`id`, `name`, `age`) VALUES (2, '李四', 21);
-- 插入多条记录
INSERT INTO `student` VALUES (3, '王五', 22, 1, '1998-01-01', 85, 75),
                             (4, '赵六', 23, 2, '1997-01-01', 95, 85),
                             (5, '王五', 100, 1, '1999-01-01', 100, 100);
-- 查询所有字段, 不建议使用 * 查询
-- 因为会查询所有字段, 包括不需要的字段, 影响性能
SELECT * FROM `student`;

DROP TABLE IF EXISTS `student_bak`;
-- 创建 student 表的备份表, 只复制表结构
CREATE TABLE `student_bak` LIKE `student`;
-- 将 student 表的数据复制到 student_bak 表
INSERT INTO `student_bak` SELECT * FROM `student`;
-- 将 student 表的数据复制到 student_bak 表, 并指定字段
INSERT INTO `student_bak` (`id`, `name`) SELECT `id`, `name` FROM `student`;
SELECT * FROM `student_bak`;

-- 不带条件修改所有记录, 将所有学生的年龄改为 20 (不建议使用)
UPDATE `student` SET `age` = 20;
-- 带条件修改记录, 将 id 为 1 的学生年龄改为 18
UPDATE `student` SET `age` = 18 WHERE `id` = 1;
-- 一次修改多个字段, 将 id 为 1 的学生的数学成绩改为 100, 英语成绩改为 90
UPDATE `student` SET `math` = 100, `english` = 90 WHERE `id` = 1;
-- 带条件删除记录, 删除 id 为 1 的学生
DELETE FROM `student` WHERE `id` = 1;
-- 不带条件删除所有记录 (不建议使用)
DELETE FROM `student`;
-- 删除表中所有记录, 但保留表结构, 一般用于清空表数据, 速度快, 无法回滚
TRUNCATE TABLE `student`;

-- 重新插入完整的数据, 供后面的查询示例使用
INSERT INTO `student` VALUES (1, '张三', 20, 1, '1999-01-01', 90, 80);
INSERT INTO `student` (`id`, `name`, `age`) VALUES (2, '李四', 21);
INSERT INTO `student` VALUES (3, '王五', 22, 1, '1998-01-01', 85, 75),
                             (4, '赵六', 23, 2, '1997-01-01', 95, 85),
                             (5, '王五', 100, 1, '1999-01-01', 100, 100);

-- 查询所有学生的姓名和年龄
SELECT `name`, `age` FROM `student`;
-- 使用 AS 为字段取别名
SELECT `name` AS 姓名, `age` AS 年龄 FROM `student`;
-- 使用 AS 为表取别名
SELECT `stu`.`name`, `stu`.`age` FROM `student` AS `stu`;
-- 插入多条重复记录
INSERT INTO `student` VALUES (1, '张三', 20, 1, '1999-01-01', 90, 80),
                             (1, '张三', 18, 1, '2024-01-01', 100, 100);
-- 去掉重复记录, DISTINCT 不能单独使用, 必须和 SELECT 一起使用
SELECT DISTINCT `name` FROM `student`;

-- 给 math 加 5
SELECT *, `math` + 5 FROM `student`;
SELECT *, `math` + `english` AS 总成绩 FROM `student`;
-- 查询 math 大于 90 的学生
SELECT * FROM `student` WHERE `math` > 90;
-- 查询 english 小于或等于 80 的学生
SELECT * FROM `student` WHERE `english` <= 80;
-- 查询 age 等于 18 的学生
SELECT * FROM `student` WHERE `age` = 18;
-- 查询 age 不等于 18 的学生, 注意: 不等于的写法有两种
SELECT * FROM `student` WHERE `age` != 18;
SELECT * FROM `student` WHERE `age` <> 18;
-- 查询 age 大于 18 且 math 大于 90 的学生
SELECT * FROM `student` WHERE `age` > 18 AND `math` > 90;
-- 查询 age 大于 18 或 math 大于 90 的学生
SELECT * FROM `student` WHERE `age` > 18 OR `math` > 90;
-- 查询 id 为 3 或 4 的学生
SELECT * FROM `student` WHERE `id` IN (3, 4);
SELECT * FROM `student` WHERE `id` = 3 OR `id` = 4;
-- 查询 id 不为 3 或 4 的学生
SELECT * FROM `student` WHERE `id` NOT IN (3, 4);
-- 查询 english 大于等于 75, 且小于等于 85 的学生
SELECT * FROM `student` WHERE `english` BETWEEN 75 AND 85;
SELECT * FROM `student` WHERE `english` >= 75 AND `english` <= 85;

-- 查询姓 张 的学生
SELECT * FROM `student` WHERE `name` LIKE '张%';
-- 查询名为 张三 的学生
SELECT * FROM `student` WHERE `name` LIKE '张三';
-- 查询名字中包含 四 的学生
SELECT * FROM `student` WHERE `name` LIKE '%四%';
-- 查询姓 张, 且姓名有两个字的学生
SELECT * FROM `student` WHERE `name` LIKE '张_';
