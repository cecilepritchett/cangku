-- ============================================================
--  仓储进销存管理系统（WMS） 建库 + 建表 + 演示数据
--  数据表：
--    product      商品档案
--    supplier     供应商档案
--    stock_record 出入库记录（关联商品与供应商）
--    sys_user     登录用户（BCrypt 哈希存密码，自带随机盐）
--  执行：mysql -uroot -p < wms_db.sql  或在 Navicat 中运行
-- ============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE DATABASE IF NOT EXISTS `wms_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE `wms_db`;

-- ----------------------------
-- 登录用户表
-- ----------------------------
DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `username` varchar(50) NOT NULL COMMENT '登录名',
  `password` varchar(100) NOT NULL COMMENT 'BCrypt 哈希（60 字符，自带随机盐）',
  `name` varchar(50) DEFAULT NULL COMMENT '显示姓名',
  `role` varchar(20) DEFAULT 'keeper' COMMENT '角色 admin/keeper',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_username`(`username`)
) ENGINE = InnoDB COMMENT = '系统登录用户表';

-- 演示账号：admin / admin123，keeper / keeper123（BCrypt 哈希，每次生成结果不同、自带随机盐）
INSERT INTO `sys_user` (`username`, `password`, `name`, `role`) VALUES
('admin',  '$2a$10$hbrIqE8UVX8Pw7ULF/W8xuSKqKVmWJFdM5P5WmyyYR5hMD/zHW4uu', '系统管理员', 'admin'),
('keeper', '$2a$10$UPoQoY5LOMEUT0PMpuEW/eDa07xadO7/m5hJQW.g5Xs7w51dV.FsK', '仓管员小李', 'keeper');

-- ----------------------------
-- 商品表
-- ----------------------------
DROP TABLE IF EXISTS `product`;
CREATE TABLE `product` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `sku_no` varchar(30) NOT NULL COMMENT '商品编码',
  `name` varchar(100) NOT NULL COMMENT '商品名称',
  `spec` varchar(100) DEFAULT NULL COMMENT '规格',
  `category` varchar(50) DEFAULT NULL COMMENT '分类',
  `unit` varchar(20) DEFAULT '个' COMMENT '计量单位',
  `price` decimal(10, 2) DEFAULT 0.00 COMMENT '单价',
  `stock` int DEFAULT 0 COMMENT '当前库存',
  `min_stock` int DEFAULT 10 COMMENT '库存预警阈值',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_sku_no`(`sku_no`),
  INDEX `idx_category`(`category`)
) ENGINE = InnoDB COMMENT = '商品表';

INSERT INTO `product` (`sku_no`, `name`, `spec`, `category`, `unit`, `price`, `stock`, `min_stock`) VALUES
('SKU0001', 'ThinkPad T14 笔记本', 'i5/16G/512G', '数码配件', '台', 4999.00, 25, 10),
('SKU0002', '无线鼠标 M185', '黑色', '数码配件', '个', 59.90, 8, 20),
('SKU0003', '机械键盘 K840', '青轴', '数码配件', '个', 199.00, 40, 15),
('SKU0004', 'A4 复印纸', '70g 500张', '办公用品', '包', 22.50, 120, 50),
('SKU0005', '中性笔', '0.5mm 黑', '办公用品', '支', 2.00, 300, 100),
('SKU0006', '订书机', '标准型', '办公用品', '个', 15.00, 5, 10),
('SKU0007', '墨盒 HP 803', '黑色', '耗材', '个', 89.00, 18, 10),
('SKU0008', '硒鼓 CF218A', '黑色', '耗材', '个', 260.00, 3, 8),
('SKU0009', '网线 CAT6', '2米', '数码配件', '根', 12.00, 60, 20),
('SKU0010', '文件夹 A4', '蓝色', '办公用品', '个', 6.50, 90, 30),
('SKU0011', '标签纸', '100张/包', '耗材', '包', 18.00, 22, 15),
('SKU0012', 'USB-C 扩展坞', '7合1', '数码配件', '个', 129.00, 14, 10);

-- ----------------------------
-- 供应商表
-- ----------------------------
DROP TABLE IF EXISTS `supplier`;
CREATE TABLE `supplier` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `supplier_no` varchar(30) NOT NULL COMMENT '供应商编号',
  `name` varchar(100) NOT NULL COMMENT '供应商名称',
  `contact` varchar(50) DEFAULT NULL COMMENT '联系人',
  `phone` varchar(30) DEFAULT NULL COMMENT '联系电话',
  `address` varchar(200) DEFAULT NULL COMMENT '地址',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_supplier_no`(`supplier_no`)
) ENGINE = InnoDB COMMENT = '供应商表';

INSERT INTO `supplier` (`supplier_no`, `name`, `contact`, `phone`, `address`) VALUES
('SUP001', '深圳华强电子', '陈经理', '13800000001', '深圳市福田区华强北'),
('SUP002', '广州办公汇', '刘主管', '13800000002', '广州市天河区'),
('SUP003', '东莞耗材工厂', '王厂长', '13800000003', '东莞市南城'),
('SUP004', '杭州数码港', '赵经理', '13800000004', '杭州市西湖区'),
('SUP005', '佛山文具批发', '孙老板', '13800000005', '佛山市禅城区');

-- ----------------------------
-- 出入库记录表（中间表，关联 商品 x 供应商）
-- ----------------------------
DROP TABLE IF EXISTS `stock_record`;
CREATE TABLE `stock_record` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `product_id` int NOT NULL COMMENT '商品ID',
  `supplier_id` int NOT NULL COMMENT '供应商ID',
  `type` tinyint NOT NULL COMMENT '1入库 2出库',
  `quantity` int NOT NULL COMMENT '数量',
  `unit_price` decimal(10, 2) DEFAULT 0.00 COMMENT '单价',
  `amount` decimal(12, 2) DEFAULT 0.00 COMMENT '金额=数量*单价',
  `operator` varchar(50) DEFAULT NULL COMMENT '经办人',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  PRIMARY KEY (`id`),
  INDEX `idx_product`(`product_id`),
  INDEX `idx_supplier`(`supplier_id`),
  INDEX `idx_type_time`(`type`, `create_time`),
  CONSTRAINT `fk_record_product` FOREIGN KEY (`product_id`) REFERENCES `product` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_record_supplier` FOREIGN KEY (`supplier_id`) REFERENCES `supplier` (`id`) ON DELETE CASCADE
) ENGINE = InnoDB COMMENT = '出入库记录表';

INSERT INTO `stock_record` (`product_id`, `supplier_id`, `type`, `quantity`, `unit_price`, `amount`, `operator`, `create_time`) VALUES
(1, 1, 1, 30, 4999.00, 149970.00, '系统管理员', '2026-11-02 09:15:00'),
(1, 4, 2, 5,  4999.00, 24995.00,  '仓管员小李', '2026-11-05 14:20:00'),
(2, 1, 1, 50, 59.90,   2995.00,   '系统管理员', '2026-11-03 10:00:00'),
(2, 4, 2, 42, 59.90,   2515.80,   '仓管员小李', '2026-11-08 16:40:00'),
(3, 1, 1, 40, 199.00,  7960.00,   '系统管理员', '2026-11-04 11:30:00'),
(4, 2, 1, 200, 22.50,  4500.00,   '系统管理员', '2026-11-06 09:00:00'),
(4, 2, 2, 80, 22.50,   1800.00,   '仓管员小李', '2026-11-10 15:00:00'),
(5, 5, 1, 500, 2.00,   1000.00,   '系统管理员', '2026-11-07 10:20:00'),
(5, 5, 2, 200, 2.00,   400.00,    '仓管员小李', '2026-11-12 13:10:00'),
(6, 2, 1, 20, 15.00,   300.00,    '系统管理员', '2026-11-08 09:40:00'),
(6, 2, 2, 15, 15.00,   225.00,    '仓管员小李', '2026-11-15 17:00:00'),
(7, 3, 1, 30, 89.00,   2670.00,   '系统管理员', '2026-11-09 11:00:00'),
(7, 3, 2, 12, 89.00,   1068.00,   '仓管员小李', '2026-11-18 10:30:00'),
(8, 3, 1, 15, 260.00,  3900.00,   '系统管理员', '2026-11-10 14:00:00'),
(8, 3, 2, 12, 260.00,  3120.00,   '仓管员小李', '2026-11-20 16:00:00'),
(9, 1, 1, 80, 12.00,   960.00,    '系统管理员', '2026-11-11 09:20:00'),
(9, 4, 2, 20, 12.00,   240.00,    '仓管员小李', '2026-11-22 11:45:00'),
(10, 5, 1, 120, 6.50,  780.00,    '系统管理员', '2026-11-12 10:10:00'),
(10, 5, 2, 30, 6.50,   195.00,    '仓管员小李', '2026-11-25 14:30:00'),
(11, 3, 1, 40, 18.00,  720.00,    '系统管理员', '2026-11-13 15:20:00'),
(11, 3, 2, 18, 18.00,  324.00,    '仓管员小李', '2026-11-28 09:50:00'),
(12, 4, 1, 25, 129.00, 3225.00,   '系统管理员', '2026-11-14 13:40:00'),
(12, 4, 2, 11, 129.00, 1419.00,   '仓管员小李', '2026-12-01 10:15:00');

SET FOREIGN_KEY_CHECKS = 1;