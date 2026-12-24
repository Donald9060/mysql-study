-- 切换到学习用的数据库
CREATE DATABASE IF NOT EXISTS db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db;

-- 准备 student 表和测试数据, 保证本脚本可独立重复执行
DROP TABLE IF EXISTS `student`;
CREATE TABLE `student` (
  `id`      INT         COMMENT '学号',
  `name`    VARCHAR(20) COMMENT '姓名',
  `age`     INT         COMMENT '年龄',
  `gender`  TINYINT     COMMENT '1=男, 2=女',
  `birth`   DATETIME    COMMENT '生日',
  `math`    INT         COMMENT '数学成绩',
  `english` INT         COMMENT '英语成绩'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生表';

INSERT INTO `student` VALUES (1, '张三', 20, 1, '1999-01-01', 90, 80);
INSERT INTO `student` (`id`, `name`, `age`) VALUES (2, '李四', 21);
INSERT INTO `student` VALUES (3, '王五', 22, 1, '1998-01-01', 85, 75),
                             (4, '赵六', 23, 2, '1997-01-01', 95, 85),
                             (5, '王五', 100, 1, '1999-01-01', 100, 100),
                             (1, '张三', 20, 1, '1999-01-01', 90, 80),
                             (1, '张三', 18, 1, '2024-01-01', 100, 100);

-- 查询所有数据, 按照 age 降序排序
SELECT * FROM `student` ORDER BY `age` DESC;
-- 组合排序
-- 查询所有数据, 在 age 相同的情况下, 按照 math 升序排序
SELECT * FROM `student` ORDER BY `age` DESC, `math` ASC;

-- 聚合函数
-- COUNT(列名): 统计这一列有多少条记录, 别名 AS 可以省略
SELECT COUNT(`id`) AS 总人数 FROM `student`; -- 统计 id 列有多少条记录
SELECT COUNT(*) AS 总人数 FROM `student`;  -- * 代表整行, 统计的是行数
-- IFNULL(列名, 替换值): 如果列值为 NULL, 则替换为替换值 (李四的 math 为 NULL, 可观察替换效果)
SELECT `name`, IFNULL(`math`, 0) AS 数学成绩, `math` FROM `student`;
SELECT COUNT(`math`) AS 有效成绩人数, COUNT(IFNULL(`math`, 0)) AS 总人数 FROM `student`;
-- 查询 age 大于 20 的人数
SELECT COUNT(*) AS 总人数 FROM `student` WHERE `age` > 20;

-- 查询 math 总分
SELECT SUM(`math`) AS 总分 FROM `student`;
-- 查询 math 平均分, 保留两位小数, 并且四舍五入
SELECT ROUND(AVG(`math`), 2) AS 平均分 FROM `student`;
-- 查询 math 最高分
SELECT MAX(`math`) AS 最高分 FROM `student`;
-- 查询 math 最低分
SELECT MIN(`math`) AS 最低分 FROM `student`;

-- 分组查询, 需要将分组字段也查询出来, 否则看不到属于哪个分组
-- 按性别进行分组, 求男生和女生数学的平均分
SELECT `gender` AS 性别, AVG(`math`) AS 数学 FROM `student` GROUP BY `gender`;
-- 按性别进行分组, 求男生和女生的人数
SELECT `gender` AS 性别, COUNT(*) AS 人数 FROM `student` GROUP BY `gender`;
-- 查询 age > 20 的人, 按性别进行分组, 统计每组的人数, 并且只显示人数大于 1 的数据
SELECT `gender` AS 性别, COUNT(*) AS 人数 FROM `student` WHERE `age` > 20 GROUP BY `gender` HAVING 人数 > 1;

-- 查询学生表中数据, 从第 3 条开始显示, 显示 6 条
SELECT * FROM `student` LIMIT 2, 6; -- LIMIT 限制查询记录的条数, 第一个参数是开始的索引, 第二个参数是显示的条数
-- 如果第一个参数是 0, 可以省略
SELECT * FROM `student` LIMIT 6;
