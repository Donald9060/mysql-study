-- 切换到学习用的数据库
CREATE DATABASE IF NOT EXISTS db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db;

DROP TABLE IF EXISTS `user_favorite`;
DROP TABLE IF EXISTS `travel_line`;
DROP TABLE IF EXISTS `travel_category`;
DROP TABLE IF EXISTS `users`;

-- 一对多, 一个旅游线路分类可以有多个旅游线路
-- 创建旅游线路分类表 travel_category
CREATE TABLE `travel_category` (
  `id`   INT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(20) NOT NULL UNIQUE -- 分类名称, 非空, 唯一
);

-- 添加旅游线路分类数据
INSERT INTO `travel_category` (`name`) VALUES ('国内游'), ('出境游'), ('周边游');
SELECT * FROM `travel_category`;

-- 创建旅游线路表 travel_line
CREATE TABLE `travel_line` (
  `id`          INT PRIMARY KEY AUTO_INCREMENT,
  `name`        VARCHAR(20) NOT NULL,    -- 线路名称, 非空
  `price`       DECIMAL(10, 2) NOT NULL, -- 价格, 非空
  `start_date`  DATE NOT NULL,           -- 出发日期, 非空
  `end_date`    DATE NOT NULL,           -- 结束日期, 非空
  `category_id` INT,                     -- 分类 id
  -- 外键约束, 关联旅游线路分类表的 id 字段, 级联更新和级联删除
  CONSTRAINT `travel_line_category_id_fk` FOREIGN KEY (`category_id`)
    REFERENCES `travel_category`(`id`) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 添加旅游线路数据
INSERT INTO `travel_line` (`name`, `price`, `start_date`, `end_date`, `category_id`) VALUES
  ('北京三日游', 1000, '2021-01-01', '2021-01-03', 1),
  ('上海四日游', 2000, '2021-02-01', '2021-02-04', 1),
  ('广州五日游', 3000, '2021-03-01', '2021-03-05', 1),
  ('纽约七日游', 4000, '2021-04-01', '2021-04-07', 2),
  ('东京六日游', 5000, '2021-05-01', '2021-05-06', 2),
  ('深圳一日游', 6000, '2021-06-01', '2021-06-01', 3),
  ('香港二日游', 7000, '2021-07-01', '2021-07-02', 3);
SELECT * FROM `travel_line`;

-- 多对多, 一个用户收藏多个线路, 多个用户收藏一个线路
-- 创建用户表 users
CREATE TABLE `users` (
  `id`   INT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(20) NOT NULL UNIQUE -- 用户名称, 非空, 唯一
);
-- 添加用户数据
INSERT INTO `users` (`name`) VALUES ('张三'), ('李四'), ('王五');
SELECT * FROM `users`;

-- 创建用户收藏线路表 user_favorite
CREATE TABLE `user_favorite` (
  `user_id`     INT,               -- 用户 id
  `line_id`     INT,               -- 线路 id
  `create_time` DATETIME NOT NULL, -- 收藏时间, 非空
  -- 主键约束, 复合主键, 同一个用户不能重复收藏同一个线路
  PRIMARY KEY (`user_id`, `line_id`),
  -- 外键约束, 关联用户表的 id 字段, 级联更新和级联删除
  CONSTRAINT `user_favorite_user_id_fk` FOREIGN KEY (`user_id`)
    REFERENCES `users`(`id`) ON UPDATE CASCADE ON DELETE CASCADE,
  -- 外键约束, 关联旅游线路表的 id 字段, 级联更新和级联删除
  CONSTRAINT `user_favorite_travel_line_id_fk` FOREIGN KEY (`line_id`)
    REFERENCES `travel_line`(`id`) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 添加用户收藏线路数据
INSERT INTO `user_favorite` (`user_id`, `line_id`, `create_time`) VALUES
  (1, 1, NOW()),
  (1, 2, NOW()),
  (1, 3, NOW()),
  (2, 4, NOW()),
  (2, 5, NOW()),
  (3, 6, NOW()),
  (3, 7, NOW());
SELECT * FROM `user_favorite`;
