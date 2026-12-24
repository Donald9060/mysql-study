-- 切换到学习用的数据库
CREATE DATABASE IF NOT EXISTS db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db;

DROP TABLE IF EXISTS `emp`;
DROP TABLE IF EXISTS `dept`;

-- 多表查询
-- 创建部门表
CREATE TABLE `dept` (
  `id`   INT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(20)
);

-- 插入部门数据
INSERT INTO `dept` (`name`) VALUES ('研发部'),
                                   ('市场部'),
                                   ('财务部');

-- 创建员工表
CREATE TABLE `emp` (
  `id`        INT PRIMARY KEY AUTO_INCREMENT,
  `name`      VARCHAR(20),
  `gender`    TINYINT,
  `salary`    DECIMAL(10, 2),
  `join_date` DATE,
  `dept_id`   INT,
  FOREIGN KEY (`dept_id`) REFERENCES `dept`(`id`)
);

-- 插入员工数据
INSERT INTO `emp` (`name`, `gender`, `salary`, `join_date`, `dept_id`) VALUES ('张三', 1, 10000, '2020-01-01', 1),
                                                                              ('李四', 1, 8000, '2020-02-01', 2),
                                                                              ('王五', 2, 9000, '2020-03-01', 3),
                                                                              ('赵六', 2, 11000, '2020-04-01', 1),
                                                                              ('田七', 1, 12000, '2020-05-01', 2),
                                                                              ('周八', 1, 13000, '2020-06-01', 3),
                                                                              ('吴九', 2, 14000, '2020-07-01', 1),
                                                                              ('郑十', 2, 15000, '2020-08-01', 2),
                                                                              ('钱十一', 1, 16000, '2020-09-01', 3),
                                                                              ('孙十二', 1, 17000, '2020-10-01', 1);

-- 查询所有的员工和所有的部门
SELECT * FROM `emp`, `dept`;
-- 设置过滤条件
SELECT * FROM `emp`, `dept` WHERE `emp`.`dept_id` = `dept`.`id`;
-- 内连接查询
SELECT `emp`.`name` AS 姓名, `dept`.`name` AS 部门 FROM `emp` INNER JOIN `dept` ON `emp`.`dept_id` = `dept`.`id`;

-- 确定查询条件
SELECT * FROM `emp` `e` INNER JOIN `dept` `d` ON `e`.`dept_id` = `d`.`id` WHERE `e`.`name` = '张三';
-- 确定查询字段
SELECT `e`.`id` AS 编号, `e`.`name` AS 姓名, `e`.`gender` AS 性别, `e`.`salary` AS 薪资, `d`.`name` AS 部门
FROM `emp` `e` INNER JOIN `dept` `d` ON `e`.`dept_id` = `d`.`id` WHERE `e`.`name` = '张三';

-- 在部门表中增加一个人事部
INSERT INTO `dept` (`name`) VALUES ('人事部');
SELECT * FROM `dept`;
SELECT * FROM `dept` `d` INNER JOIN `emp` `e` ON `e`.`dept_id` = `d`.`id`;
-- 左外连接查询
SELECT * FROM `dept` `d` LEFT OUTER JOIN `emp` `e` ON `e`.`dept_id` = `d`.`id`;

-- 在员工表中增加一个员工, 但是没有部门
INSERT INTO `emp` VALUES (NULL, '老六', 1, 10000, '2020-01-01', NULL);
SELECT * FROM `emp` `e` INNER JOIN `dept` `d` ON `e`.`dept_id` = `d`.`id`;
-- 右外连接查询
SELECT * FROM `dept` `d` RIGHT OUTER JOIN `emp` `e` ON `e`.`dept_id` = `d`.`id`;

-- 子查询
SELECT `id` FROM `dept` WHERE `name` = '研发部';
SELECT * FROM `emp` WHERE `dept_id` = 1;
SELECT * FROM `emp` WHERE `dept_id` = (SELECT `id` FROM `dept` WHERE `name` = '研发部');

-- 查询最高工资
SELECT MAX(`salary`) AS 最高工资 FROM `emp`;
-- 查询最高工资的员工
SELECT * FROM `emp` WHERE `salary` = (SELECT MAX(`salary`) FROM `emp`);
-- 查询平均工资
SELECT AVG(`salary`) AS 平均工资 FROM `emp`;
-- 查询少于平均工资的员工
SELECT * FROM `emp` WHERE `salary` < (SELECT AVG(`salary`) FROM `emp`);

-- 查询薪资 > 15000 的员工所在的部门
SELECT `name` FROM `dept` WHERE `id` IN (SELECT `dept_id` FROM `emp` WHERE `salary` > 15000);

-- 查询 2020-05-01 之后入职的员工和部门信息
SELECT * FROM `dept` `d`, (SELECT * FROM `emp` WHERE `join_date` > '2020-05-01') `e` WHERE `d`.`id` = `e`.`dept_id`;
SELECT * FROM `emp` `e` INNER JOIN `dept` `d` ON `e`.`dept_id` = `d`.`id` WHERE `e`.`join_date` > '2020-05-01';
