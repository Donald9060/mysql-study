/*
判断数据库是否存在, 不存在则创建
  CHARACTER SET: 设置字符集, utf8mb4 支持所有 Unicode 字符, 每个字符最多 4 字节
  COLLATE: 设置排序规则, utf8mb4_0900_ai_ci 基于 Unicode 9.0, 不区分大小写 (ci) 和重音 (ai);
           中文默认按 Unicode 码位排序而不是拼音, 如需按拼音排序应使用 utf8mb4_zh_0900_as_cs
 */
CREATE DATABASE IF NOT EXISTS db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
-- 查看数据库的创建语句
SHOW CREATE DATABASE db;
-- 查看数据库
SHOW DATABASES;
-- 切换/选择数据库
USE db;
-- 查看当前数据库
SELECT DATABASE();
# 删除数据库 (后续脚本的开头会重新创建并切换到 db)
DROP DATABASE IF EXISTS db;
