-- 切换到学习用的数据库
CREATE DATABASE IF NOT EXISTS db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db;

DROP TABLE IF EXISTS `teacher`;
DROP TABLE IF EXISTS `emp`;
DROP TABLE IF EXISTS `dept`;

-- 约束
CREATE TABLE `teacher` (
  `id`   INT PRIMARY KEY AUTO_INCREMENT, -- 主键, 自增长, 唯一, 非空
  `name` VARCHAR(20) NOT NULL -- 非空
);

DESC `teacher`;
-- 主键自增长, 插入数据时不需要指定 id
INSERT INTO `teacher` (`name`) VALUES ('张三'), ('李四'), ('王五');
SELECT * FROM `teacher`;

-- 修改主键为非自增长
ALTER TABLE `teacher` MODIFY `id` INT;
-- 删除主键
ALTER TABLE `teacher` DROP PRIMARY KEY;
-- 添加主键
ALTER TABLE `teacher` ADD PRIMARY KEY (`id`);

DROP TABLE IF EXISTS `teacher`;

-- 指定主键起始值
CREATE TABLE `teacher` (
  `id`   INT PRIMARY KEY AUTO_INCREMENT, -- 主键, 自增长, 唯一, 非空
  `name` VARCHAR(20) NOT NULL -- 非空
) AUTO_INCREMENT = 100;
INSERT INTO `teacher` (`name`) VALUES ('张三'), ('李四'), ('王五');

-- 外键约束
-- 创建部门表, 主表约束别人的表
CREATE TABLE `dept` (
  `id`   INT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(20)
);
-- 创建员工表, 从表被别人约束的表
CREATE TABLE `emp` (
  `id`      INT PRIMARY KEY AUTO_INCREMENT,
  `name`    VARCHAR(20),
  `dept_id` INT, -- 外键对应主表的主键
  CONSTRAINT `emp_dept_id_fk` FOREIGN KEY (`dept_id`) REFERENCES `dept`(`id`) -- 外键约束, 关联部门表的 id 字段
);
-- DROP TABLE `dept`; -- 无法删除, 因为 emp 表依赖于 dept 表
-- 添加部门
INSERT INTO `dept` VALUES (NULL, '研发部'),
                          (NULL, '市场部'),
                          (NULL, '财务部');
-- 添加员工
INSERT INTO `emp` VALUES (NULL, '张三', 1),
                         (NULL, '李四', 2),
                         (NULL, '王五', 3);
-- INSERT INTO `emp` VALUES (NULL, '赵六', 4); -- 无法添加, 因为 dept 表中没有 id 为 4 的记录
-- 删除外键约束
ALTER TABLE `emp` DROP FOREIGN KEY `emp_dept_id_fk`;
-- 在 emp 表中添加外键约束
ALTER TABLE `emp` ADD CONSTRAINT `emp_dept_id_fk` FOREIGN KEY (`dept_id`) REFERENCES `dept`(`id`);

-- 删除 emp 表, 重新创建, 添加级联更新和级联删除
DROP TABLE IF EXISTS `emp`;

CREATE TABLE `emp` (
  `id`      INT PRIMARY KEY AUTO_INCREMENT,
  `name`    VARCHAR(20),
  `dept_id` INT,
  CONSTRAINT `emp_dept_id_fk` FOREIGN KEY (`dept_id`) REFERENCES `dept`(`id`) ON UPDATE CASCADE ON DELETE CASCADE
);
-- 添加员工
INSERT INTO `emp` VALUES (NULL, '张三', 1),
                         (NULL, '李四', 2),
                         (NULL, '王五', 3);

-- 把部门表中 id 等于 1 的部门改成 id 等于 10
UPDATE `dept` SET `id` = 10 WHERE `id` = 1; -- 主表的主键更新, 从表的外键也会更新
SELECT * FROM `emp`;
SELECT * FROM `dept`;

-- 删除部门表中 id 等于 2 的部门, 会删除 emp 表中 dept_id 等于 2 的员工
DELETE FROM `dept` WHERE `id` = 2; -- 主表的主键删除, 从表关联的记录也会被删除
