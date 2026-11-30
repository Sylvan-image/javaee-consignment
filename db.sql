-- =====================================================================
-- 奢侈品寄售鉴定平台（T15） 数据库初始化脚本
-- 库名：consignment   字符集：utf8mb4   排序规则：utf8mb4_general_ci   引擎：InnoDB
-- 兼容：MySQL 8.0.13 / 8.0.43（不使用 CHECK 约束、不使用 FOREIGN KEY，只建普通索引）
-- 用法：mysql -uroot -p < db.sql
-- 说明：脚本可重复执行；每次执行都会重建 12 张表并重灌初始化数据
-- =====================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE DATABASE IF NOT EXISTS `consignment`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;

USE `consignment`;

DROP TABLE IF EXISTS `settlement`;
DROP TABLE IF EXISTS `payment`;
DROP TABLE IF EXISTS `order_item`;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `authentication`;
DROP TABLE IF EXISTS `consignment_order`;
DROP TABLE IF EXISTS `product_image`;
DROP TABLE IF EXISTS `product`;
DROP TABLE IF EXISTS `category`;
DROP TABLE IF EXISTS `brand`;
DROP TABLE IF EXISTS `user`;
DROP TABLE IF EXISTS `role`;

-- ---------------------------------------------------------------------
-- 1. role 角色字典
-- ---------------------------------------------------------------------
CREATE TABLE `role` (
  `id`          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `role_code`   VARCHAR(32)     NOT NULL                COMMENT '角色编码：admin / authenticator / user',
  `role_name`   VARCHAR(50)     NOT NULL                COMMENT '角色名称',
  `remark`      VARCHAR(200)    NULL                    COMMENT '备注',
  `create_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `is_deleted`  TINYINT         NOT NULL DEFAULT 0      COMMENT '逻辑删除：0 正常 1 已删除',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_role_code` (`role_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='角色字典';

-- ---------------------------------------------------------------------
-- 2. user 账号与身份
-- ---------------------------------------------------------------------
CREATE TABLE `user` (
  `id`              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username`        VARCHAR(50)     NOT NULL                COMMENT '登录名',
  `password`        CHAR(32)        NOT NULL                COMMENT '密码：MD5(CONCAT(salt, 明文))，小写十六进制',
  `salt`            CHAR(16)        NOT NULL                COMMENT '盐，每人固定 16 位',
  `phone`           VARCHAR(20)     NOT NULL                COMMENT '手机号',
  `real_name`       VARCHAR(50)     NULL                    COMMENT '真实姓名或昵称',
  `avatar`          VARCHAR(255)    NULL                    COMMENT '头像 URL',
  `role_id`         BIGINT UNSIGNED NOT NULL                COMMENT '角色ID：1 管理员 2 鉴定师 3 普通用户',
  `status`          TINYINT         NOT NULL DEFAULT 1      COMMENT '状态：0 禁用 1 正常',
  `last_login_time` DATETIME        NULL                    COMMENT '最后登录时间',
  `create_time`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `is_deleted`      TINYINT         NOT NULL DEFAULT 0      COMMENT '逻辑删除：0 正常 1 已删除',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_username` (`username`),
  UNIQUE KEY `uk_user_phone` (`phone`),
  KEY `idx_user_role_id` (`role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='账号与身份';

-- ---------------------------------------------------------------------
-- 3. brand 品牌字典
-- ---------------------------------------------------------------------
CREATE TABLE `brand` (
  `id`            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `brand_name_cn` VARCHAR(50)     NOT NULL                COMMENT '品牌中文名',
  `brand_name_en` VARCHAR(50)     NOT NULL                COMMENT '品牌英文名',
  `logo_url`      VARCHAR(255)    NULL                    COMMENT '品牌 Logo URL',
  `sort_no`       INT             NOT NULL DEFAULT 0      COMMENT '排序号，越小越靠前',
  `create_time`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `is_deleted`    TINYINT         NOT NULL DEFAULT 0      COMMENT '逻辑删除：0 正常 1 已删除',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_brand_brand_name_en` (`brand_name_en`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='品牌字典';

-- ---------------------------------------------------------------------
-- 4. category 品类字典
-- ---------------------------------------------------------------------
CREATE TABLE `category` (
  `id`            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `category_name` VARCHAR(50)     NOT NULL                COMMENT '品类名称',
  `sort_no`       INT             NOT NULL DEFAULT 0      COMMENT '排序号，越小越靠前',
  `create_time`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `is_deleted`    TINYINT         NOT NULL DEFAULT 0      COMMENT '逻辑删除：0 正常 1 已删除',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_category_category_name` (`category_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='品类字典';

-- ---------------------------------------------------------------------
-- 5. consignment_order 寄售单
-- ---------------------------------------------------------------------
CREATE TABLE `consignment_order` (
  `id`             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `order_no`       VARCHAR(32)     NOT NULL                COMMENT '寄售单号，唯一',
  `seller_id`      BIGINT UNSIGNED NOT NULL                COMMENT '寄售人 user.id',
  `item_name`      VARCHAR(100)    NOT NULL                COMMENT '物品名称',
  `brand_id`       BIGINT UNSIGNED NULL                    COMMENT '品牌 brand.id',
  `category_id`    BIGINT UNSIGNED NULL                    COMMENT '品类 category.id',
  `expected_price` DECIMAL(10,2)   NOT NULL DEFAULT 0.00   COMMENT '卖家期望价（元）',
  `item_desc`      VARCHAR(500)    NULL                    COMMENT '物品描述（成色、附件等）',
  `status`         TINYINT         NOT NULL DEFAULT 0      COMMENT '状态：0 待收件 1 已收件 2 鉴定中 3 已通过 4 已退回',
  `receive_time`   DATETIME        NULL                    COMMENT '收件时间',
  `remark`         VARCHAR(200)    NULL                    COMMENT '备注',
  `create_time`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `is_deleted`     TINYINT         NOT NULL DEFAULT 0      COMMENT '逻辑删除：0 正常 1 已删除',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_consignment_order_order_no` (`order_no`),
  KEY `idx_consignment_order_seller_id` (`seller_id`),
  KEY `idx_consignment_order_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='寄售单';

-- ---------------------------------------------------------------------
-- 6. authentication 鉴定记录
-- ---------------------------------------------------------------------
CREATE TABLE `authentication` (
  `id`               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `consignment_id`   BIGINT UNSIGNED NOT NULL                COMMENT '寄售单 consignment_order.id',
  `authenticator_id` BIGINT UNSIGNED NOT NULL                COMMENT '鉴定师 user.id',
  `result`           TINYINT         NOT NULL DEFAULT 0      COMMENT '结论：0 待复核 1 真品 2 假货',
  `auth_time`        DATETIME        NULL                    COMMENT '鉴定时间',
  `evidence_url`     VARCHAR(255)    NULL                    COMMENT '鉴定凭证图片 URL',
  `remark`           VARCHAR(200)    NULL                    COMMENT '鉴定意见',
  `create_time`      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time`      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `is_deleted`       TINYINT         NOT NULL DEFAULT 0      COMMENT '逻辑删除：0 正常 1 已删除',
  PRIMARY KEY (`id`),
  KEY `idx_authentication_consignment_id` (`consignment_id`),
  KEY `idx_authentication_authenticator_id` (`authenticator_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='鉴定记录';

-- ---------------------------------------------------------------------
-- 7. product 商品
-- ---------------------------------------------------------------------
CREATE TABLE `product` (
  `id`             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `product_no`     VARCHAR(32)     NOT NULL                COMMENT '商品编号，唯一',
  `title`          VARCHAR(100)    NOT NULL                COMMENT '商品标题',
  `brand_id`       BIGINT UNSIGNED NOT NULL                COMMENT '品牌 brand.id',
  `category_id`    BIGINT UNSIGNED NOT NULL                COMMENT '品类 category.id',
  `consignment_id` BIGINT UNSIGNED NULL                    COMMENT '来源寄售单 consignment_order.id；自营为空',
  `price`          DECIMAL(10,2)   NOT NULL DEFAULT 0.00   COMMENT '售价（元）',
  `original_price` DECIMAL(10,2)   NULL                    COMMENT '原价/专柜价（元）',
  `stock`          INT             NOT NULL DEFAULT 1      COMMENT '库存，寄售品固定为 1',
  `cover_url`      VARCHAR(255)    NULL                    COMMENT '封面图 URL',
  `description`    TEXT            NULL                    COMMENT '商品描述',
  `status`         TINYINT         NOT NULL DEFAULT 1      COMMENT '状态：0 已下架 1 已上架 2 已售出',
  `publish_time`   DATETIME        NULL                    COMMENT '上架时间',
  `create_time`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `is_deleted`     TINYINT         NOT NULL DEFAULT 0      COMMENT '逻辑删除：0 正常 1 已删除',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_product_product_no` (`product_no`),
  KEY `idx_product_brand_id` (`brand_id`),
  KEY `idx_product_category_id` (`category_id`),
  KEY `idx_product_consignment_id` (`consignment_id`),
  KEY `idx_product_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='商品';

-- ---------------------------------------------------------------------
-- 8. product_image 商品图集
-- ---------------------------------------------------------------------
CREATE TABLE `product_image` (
  `id`          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `product_id`  BIGINT UNSIGNED NOT NULL                COMMENT '商品 product.id',
  `image_url`   VARCHAR(255)    NOT NULL                COMMENT '图片 URL',
  `is_main`     TINYINT         NOT NULL DEFAULT 0      COMMENT '是否主图：0 副图 1 主图',
  `sort_no`     INT             NOT NULL DEFAULT 0      COMMENT '排序号',
  `create_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `is_deleted`  TINYINT         NOT NULL DEFAULT 0      COMMENT '逻辑删除：0 正常 1 已删除',
  PRIMARY KEY (`id`),
  KEY `idx_product_image_product_id` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='商品图集';

-- ---------------------------------------------------------------------
-- 9. orders 买家订单
-- ---------------------------------------------------------------------
CREATE TABLE `orders` (
  `id`           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `order_no`     VARCHAR(32)     NOT NULL                COMMENT '订单号，唯一',
  `user_id`      BIGINT UNSIGNED NOT NULL                COMMENT '买家 user.id',
  `total_amount` DECIMAL(10,2)   NOT NULL DEFAULT 0.00   COMMENT '订单总额（元）',
  `status`       TINYINT         NOT NULL DEFAULT 0      COMMENT '状态：0 待支付 1 已支付 2 已完成 3 已取消',
  `pay_time`     DATETIME        NULL                    COMMENT '支付时间',
  `finish_time`  DATETIME        NULL                    COMMENT '完成时间',
  `remark`       VARCHAR(200)    NULL                    COMMENT '备注',
  `create_time`  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time`  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `is_deleted`   TINYINT         NOT NULL DEFAULT 0      COMMENT '逻辑删除：0 正常 1 已删除',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_orders_order_no` (`order_no`),
  KEY `idx_orders_user_id` (`user_id`),
  KEY `idx_orders_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='买家订单';

-- ---------------------------------------------------------------------
-- 10. order_item 订单明细
-- ---------------------------------------------------------------------
CREATE TABLE `order_item` (
  `id`            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `order_id`      BIGINT UNSIGNED NOT NULL                COMMENT '订单 orders.id',
  `product_id`    BIGINT UNSIGNED NOT NULL                COMMENT '商品 product.id',
  `product_title` VARCHAR(100)    NOT NULL                COMMENT '下单时商品标题快照',
  `price`         DECIMAL(10,2)   NOT NULL                COMMENT '成交单价（元）',
  `quantity`      INT             NOT NULL DEFAULT 1      COMMENT '数量',
  `subtotal`      DECIMAL(10,2)   NOT NULL                COMMENT '小计（元）',
  `create_time`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `is_deleted`    TINYINT         NOT NULL DEFAULT 0      COMMENT '逻辑删除：0 正常 1 已删除',
  PRIMARY KEY (`id`),
  KEY `idx_order_item_order_id` (`order_id`),
  KEY `idx_order_item_product_id` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='订单明细';

-- ---------------------------------------------------------------------
-- 11. payment 支付流水
-- ---------------------------------------------------------------------
CREATE TABLE `payment` (
  `id`          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `order_id`    BIGINT UNSIGNED NOT NULL                COMMENT '订单 orders.id',
  `pay_no`      VARCHAR(32)     NOT NULL                COMMENT '支付流水号，唯一',
  `pay_method`  TINYINT         NOT NULL DEFAULT 1      COMMENT '支付方式：1 支付宝 2 微信 3 银行卡',
  `amount`      DECIMAL(10,2)   NOT NULL DEFAULT 0.00   COMMENT '支付金额（元）',
  `status`      TINYINT         NOT NULL DEFAULT 0      COMMENT '状态：0 待支付 1 支付成功 2 支付失败',
  `pay_time`    DATETIME        NULL                    COMMENT '支付时间',
  `create_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `is_deleted`  TINYINT         NOT NULL DEFAULT 0      COMMENT '逻辑删除：0 正常 1 已删除',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_payment_pay_no` (`pay_no`),
  KEY `idx_payment_order_id` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='支付流水';

-- ---------------------------------------------------------------------
-- 12. settlement 结算单
-- ---------------------------------------------------------------------
CREATE TABLE `settlement` (
  `id`              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `settlement_no`   VARCHAR(32)     NOT NULL                COMMENT '结算单号，唯一',
  `consignment_id`  BIGINT UNSIGNED NOT NULL                COMMENT '寄售单 consignment_order.id',
  `order_id`        BIGINT UNSIGNED NOT NULL                COMMENT '成交订单 orders.id',
  `seller_id`       BIGINT UNSIGNED NOT NULL                COMMENT '卖家 user.id',
  `amount`          DECIMAL(10,2)   NOT NULL DEFAULT 0.00   COMMENT '结算金额（元）',
  `status`          TINYINT         NOT NULL DEFAULT 0      COMMENT '状态：0 待结算 1 已结算',
  `settle_time`     DATETIME        NULL                    COMMENT '结算时间',
  `remark`          VARCHAR(200)    NULL                    COMMENT '备注',
  `create_time`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `is_deleted`      TINYINT         NOT NULL DEFAULT 0      COMMENT '逻辑删除：0 正常 1 已删除',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_settlement_settlement_no` (`settlement_no`),
  KEY `idx_settlement_consignment_id` (`consignment_id`),
  KEY `idx_settlement_order_id` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='结算单';

-- =====================================================================
-- 初始化数据：9 个账号 / 12 张业务表
-- 账号密码统一为 123456：password = MD5(CONCAT(salt, '123456'))
-- 管理员 admin、鉴定师 auth01、卖家 seller01-seller04、买家 buyer01-buyer02
-- =====================================================================

INSERT INTO `role` (`id`, `role_code`, `role_name`, `remark`) VALUES
(1, 'admin',         '管理员',   '系统管理员，可管理商品、鉴定与订单'),
(2, 'authenticator', '鉴定师',   '负责寄售单的实物鉴定'),
(3, 'user',          '普通用户', '既可以寄售也可以购买');

INSERT INTO `user` (`id`, `username`, `password`, `salt`, `phone`, `real_name`, `avatar`, `role_id`, `status`) VALUES
(1, 'admin', MD5(CONCAT('a1b2c3d4e5f6g7h8', '123456')), 'a1b2c3d4e5f6g7h8', '13800000001', '系统管理员', NULL, 1, 1),
(2, 'auth01', MD5(CONCAT('z9y8x7w6v5u4t3s2', '123456')), 'z9y8x7w6v5u4t3s2', '13800000002', '王鉴定', NULL, 2, 1),
(3, 'seller01', MD5(CONCAT('q1w2e3r4t5y6u7i8', '123456')), 'q1w2e3r4t5y6u7i8', '13800000003', '李佳', NULL, 3, 1),
(4, 'seller02', MD5(CONCAT('m9n8b7v6c5x4z3l2', '123456')), 'm9n8b7v6c5x4z3l2', '13800000004', '陈曦', NULL, 3, 1),
(5, 'seller03', MD5(CONCAT('a3b4c5d6e7f8g9h0', '123456')), 'a3b4c5d6e7f8g9h0', '13800000005', '周雨', NULL, 3, 1),
(6, 'seller04', MD5(CONCAT('b4c5d6e7f8g9h0i1', '123456')), 'b4c5d6e7f8g9h0i1', '13800000006', '赵敏', NULL, 3, 1),
(7, 'buyer01', MD5(CONCAT('p0o9i8u7y6t5r4e3', '123456')), 'p0o9i8u7y6t5r4e3', '13800000007', '张伟', NULL, 3, 1),
(8, 'buyer02', MD5(CONCAT('k1j2h3g4f5d6s7a8', '123456')), 'k1j2h3g4f5d6s7a8', '13800000008', '刘敏', NULL, 3, 1),
(9, 'verify_user', MD5(CONCAT('c5d6e7f8g9h0i1j2', '123456')), 'c5d6e7f8g9h0i1j2', '13800000009', '已注销账号', NULL, 3, 0);

INSERT INTO `brand` (`id`, `brand_name_cn`, `brand_name_en`, `logo_url`, `sort_no`) VALUES
(1, '路易威登', 'Louis Vuitton', NULL, 1),
(2, '香奈儿',   'Chanel',        NULL, 2),
(3, '爱马仕',   'Hermès',        NULL, 3),
(4, '古驰',     'Gucci',         NULL, 4),
(5, '普拉达',   'Prada',         NULL, 5),
(6, '迪奥',     'Dior',          NULL, 6),
(7, '卡地亚',   'Cartier',       NULL, 7),
(8, '劳力士',   'Rolex',         NULL, 8);

INSERT INTO `category` (`id`, `category_name`, `sort_no`) VALUES
(1, '包袋', 1),
(2, '皮具', 2),
(3, '腕表', 3),
(4, '珠宝', 4),
(5, '服饰', 5),
(6, '鞋履', 6);

-- 寄售单：28 条，待收件 6 / 已收件 5 / 鉴定中 4 / 已通过 8 / 已退回 5
INSERT INTO `consignment_order` (`id`, `order_no`, `seller_id`, `item_name`, `brand_id`, `category_id`, `expected_price`, `item_desc`, `status`, `receive_time`, `remark`, `create_time`) VALUES
(1, 'XS20261126001', 3, '香奈儿 Classic Flap 中号 鱼子酱牛皮', 2, 1, 30000.00, '95 新，含防尘袋与盒子', 0, NULL, '等待卖家寄出', '2026-11-26 10:20:00'),
(2, 'XS20261125002', 4, '爱马仕 Birkin 30 金棕色 Togo 皮', 3, 1, 90000.00, '98 新，附件齐全', 0, NULL, '等待卖家寄出', '2026-11-25 09:15:00'),
(3, 'XS20261124003', 5, '路易威登 Neverfull MM 老花托特包', 1, 1, 10000.00, '9 成新，内衬有轻微使用痕迹', 0, NULL, '已预约上门取件', '2026-11-24 14:40:00'),
(4, 'XS20261123004', 6, '古驰 GG Marmont 链条包', 4, 1, 8000.00, '98 新，含防尘袋', 0, NULL, '等待卖家寄出', '2026-11-23 16:05:00'),
(5, 'XS20261122005', 3, '迪奥 Lady Dior 中号 藤格纹', 6, 1, 32000.00, '97 新，含肩带', 0, NULL, '等待卖家寄出', '2026-11-22 11:30:00'),
(6, 'XS20261121006', 4, '普拉达 Saffiano 长款钱包', 5, 2, 3200.00, '9 成新，边角轻微磨损', 0, NULL, '等待卖家寄出', '2026-11-21 15:50:00'),
(7, 'XS20261120007', 5, '香奈儿 19 小号手袋 白', 2, 1, 38000.00, '99 新，全套附件', 1, '2026-11-21 15:00:00', '已签收待鉴定', '2026-11-20 10:10:00'),
(8, 'XS20261118008', 6, '路易威登 Keepall 45 旅行袋', 1, 1, 12000.00, '95 新，五金完好', 1, '2026-11-19 14:20:00', '已签收待鉴定', '2026-11-18 09:30:00'),
(9, 'XS20261115009', 3, '爱马仕 Kelly 28 外缝 黑金', 3, 1, 150000.00, '99 新，配全套包装', 1, '2026-11-16 16:40:00', '已签收待鉴定', '2026-11-15 13:00:00'),
(10, 'XS20261112010', 4, '古驰 Ophidia 圆饼包', 4, 1, 6500.00, '95 新，链条完好', 1, '2026-11-13 10:30:00', '已签收待鉴定', '2026-11-12 17:20:00'),
(11, 'XS20261110011', 5, '迪奥 30 Montaigne 链条包', 6, 1, 22000.00, '9 成新，含防尘袋', 1, '2026-11-11 15:10:00', '已签收待鉴定', '2026-11-10 12:00:00'),
(12, 'XS20261108012', 6, '香奈儿 鱼子酱卡包 黑', 2, 2, 4800.00, '98 新，含盒', 2, '2026-11-09 11:00:00', '鉴定师处理中', '2026-11-08 10:40:00'),
(13, 'XS20261106013', 3, '路易威登 Capucines BB 黑', 1, 1, 28000.00, '97 新，五金有细微划痕', 2, '2026-11-07 14:30:00', '鉴定师处理中', '2026-11-06 09:20:00'),
(14, 'XS20261104014', 4, '普拉达 Re-Edition 2005 尼龙包', 5, 1, 9500.00, '99 新，含宽肩带', 2, '2026-11-05 10:00:00', '鉴定师处理中', '2026-11-04 16:10:00'),
(15, 'XS20261102015', 5, '爱马仕 Constance 19 黑金', 3, 1, 88000.00, '98 新，配全套包装', 2, '2026-11-03 15:00:00', '鉴定师处理中', '2026-11-02 11:50:00'),
(16, 'XS20260910016', 6, '路易威登 Speedy 25 老花', 1, 1, 9800.00, '95 新，拉链顺滑', 3, '2026-09-11 10:00:00', '鉴定为真，已生成商品上架', '2026-09-10 09:40:00'),
(17, 'XS20260902017', 3, '香奈儿 Classic Flap 中号 黑金', 2, 1, 45000.00, '99 新，全套附件', 3, '2026-09-03 14:20:00', '鉴定为真，已生成商品上架', '2026-09-02 10:30:00'),
(18, 'XS20260820018', 4, '爱马仕 Picotin 18 金棕', 3, 1, 26000.00, '97 新，含防尘袋', 3, '2026-08-21 16:00:00', '鉴定为真，已生成商品上架', '2026-08-20 15:10:00'),
(19, 'XS20260808019', 5, '古驰 Dionysus 中号 酒神包', 4, 1, 15800.00, '9 成新，链条完好', 3, '2026-08-09 11:40:00', '鉴定为真，已生成商品上架', '2026-08-08 13:20:00'),
(20, 'XS20260722020', 6, '普拉达 Galleria 中号 黑', 5, 1, 13500.00, '96 新，含防尘袋', 3, '2026-07-23 09:30:00', '鉴定为真，已生成商品上架', '2026-07-22 14:50:00'),
(21, 'XS20260705021', 3, '迪奥 Lady Dior 迷你 粉', 6, 1, 36000.00, '98 新，配全套包装', 3, '2026-07-06 15:20:00', '鉴定为真，已生成商品上架', '2026-07-05 10:40:00'),
(22, 'XS20260625022', 4, '路易威登 Zippy 拉链钱包 老花', 1, 2, 5800.00, '95 新，内里干净', 3, '2026-06-26 10:10:00', '鉴定为真，已生成商品上架', '2026-06-25 09:00:00'),
(23, 'XS20260612023', 5, '香奈儿 珍珠长项链', 2, 4, 8800.00, '98 新，含盒', 3, '2026-06-13 14:00:00', '鉴定为真，可上架待定', '2026-06-12 11:20:00'),
(24, 'XS20261015024', 6, '古驰 老爹鞋 38 码', 4, 6, 4200.00, '95 新，鞋盒齐全', 4, '2026-10-16 11:00:00', '鉴定为假货，已退回卖家', '2026-10-15 16:30:00'),
(25, 'XS20261002025', 3, '香奈儿 19 腰包 黑', 2, 1, 12000.00, '99 新，含防尘袋', 4, '2026-10-03 10:20:00', '走线与五金不符，判定为仿品', '2026-10-02 09:10:00'),
(26, 'XS20260918026', 4, '路易威登 丝质窄巾 黑', 1, 5, 2600.00, '98 新，无吊牌', 4, '2026-09-19 15:30:00', '水洗标与正品不符，已退回', '2026-09-18 14:00:00'),
(27, 'XS20260828027', 5, '爱马仕 H 扣皮带 95cm', 3, 2, 5600.00, '95 新，孔位有使用痕迹', 4, '2026-08-29 10:50:00', '扣头刻字工艺不符，已退回', '2026-08-28 16:20:00'),
(28, 'XS20260730028', 6, '普拉达 尼龙双肩包 黑', 5, 1, 7800.00, '9 成新，肩带有磨损', 4, '2026-07-31 09:40:00', '序列号无法验证，已退回', '2026-07-30 11:00:00');

-- 鉴定记录：17 条，真品 8 / 假货 5 / 待复核 4
INSERT INTO `authentication` (`id`, `consignment_id`, `authenticator_id`, `result`, `auth_time`, `remark`, `create_time`) VALUES
(1, 12, 2, 0, NULL, '等待资深鉴定师复核', '2026-11-09 11:00:00'),
(2, 13, 2, 0, NULL, '高价值商品，安排双人复核', '2026-11-07 14:30:00'),
(3, 14, 2, 0, NULL, '待补充实物细节照片', '2026-11-05 10:00:00'),
(4, 15, 2, 0, NULL, '等待二次复核', '2026-11-03 15:00:00'),
(5, 16, 2, 1, '2026-09-11 16:00:00', '皮质纹理与五金刻字符合正品工艺', '2026-09-11 10:00:00'),
(6, 17, 2, 1, '2026-09-03 16:00:00', '序列号与官方记录一致，判定为真品', '2026-09-03 14:20:00'),
(7, 18, 2, 1, '2026-08-21 16:00:00', '走线与内标符合正品标准', '2026-08-21 16:00:00'),
(8, 19, 2, 1, '2026-08-09 16:00:00', '包身走线、五金、序列号均符合正品特征', '2026-08-09 11:40:00'),
(9, 20, 2, 1, '2026-07-23 16:00:00', '皮质纹理与五金刻字符合正品工艺', '2026-07-23 09:30:00'),
(10, 21, 2, 1, '2026-07-06 16:00:00', '序列号与官方记录一致，判定为真品', '2026-07-06 15:20:00'),
(11, 22, 2, 1, '2026-06-26 16:00:00', '走线与内标符合正品标准', '2026-06-26 10:10:00'),
(12, 23, 2, 1, '2026-06-13 16:00:00', '包身走线、五金、序列号均符合正品特征', '2026-06-13 14:00:00'),
(13, 24, 2, 2, '2026-10-16 15:30:00', '序列号无法验证，判定为仿品', '2026-10-16 11:00:00'),
(14, 25, 2, 2, '2026-10-03 15:30:00', '水洗标与正品不符，判定为仿品', '2026-10-03 10:20:00'),
(15, 26, 2, 2, '2026-09-19 15:30:00', '扣头刻字工艺不符，判定为仿品', '2026-09-19 15:30:00'),
(16, 27, 2, 2, '2026-08-29 15:30:00', '走线与五金工艺不符，判定为仿品', '2026-08-29 10:50:00'),
(17, 28, 2, 2, '2026-07-31 15:30:00', '序列号无法验证，判定为仿品', '2026-07-31 09:40:00');

-- 商品：13 件，已上架 7 / 已售出 5 / 已下架 1，六个品类齐全，图片为站内静态图
INSERT INTO `product` (`id`, `product_no`, `title`, `brand_id`, `category_id`, `consignment_id`, `price`, `original_price`, `stock`, `cover_url`, `description`, `status`, `publish_time`) VALUES
(1, 'P20260926001', '路易威登 Speedy 25 老花', 1, 1, 16, 9800.00, 12000.00, 0, '/static/img/products/bag-lv.jpg', '经典老花帆布，25cm 通勤尺寸，五金完好。', 2, '2026-09-13 10:00:00'),
(2, 'P20260905002', '香奈儿 Classic Flap 中号 黑金', 2, 1, 17, 45000.00, 52000.00, 0, '/static/img/products/bag-chanel.jpg', '鱼子酱牛皮，金属双 C 扣，全套附件。', 2, '2026-09-05 09:30:00'),
(3, 'P20260823003', '爱马仕 Picotin 18 金棕', 3, 1, 18, 26000.00, 31000.00, 0, '/static/img/products/bag-hermes.jpg', 'Togo 皮锁扣菜篮子，含防尘袋。', 2, '2026-08-23 15:20:00'),
(4, 'P20260812004', '古驰 Dionysus 中号 酒神包', 4, 1, 19, 15800.00, 19000.00, 0, '/static/img/products/bag-gucci.jpg', 'GG Supreme 帆布，链条可拆卸。', 2, '2026-08-12 11:00:00'),
(5, 'P20260801005', '普拉达 Galleria 中号 黑', 5, 1, 20, 13500.00, 16500.00, 0, '/static/img/products/bag-prada.jpg', '十字纹牛皮，双拉链隔层。', 2, '2026-08-01 09:10:00'),
(6, 'P20260715006', '迪奥 Lady Dior 迷你 粉', 6, 1, 21, 36000.00, 42000.00, 1, '/static/img/products/bag-dior.jpg', '藤格纹羊皮，含肩带与防尘袋。', 1, '2026-07-15 10:40:00'),
(7, 'P20260630007', '路易威登 Zippy 拉链钱包 老花', 1, 2, 22, 5800.00, 7000.00, 1, '/static/img/products/wallet-lv.jpg', '老花涂层帆布，12 卡位。', 1, '2026-06-30 14:00:00'),
(8, 'P20260620008', '香奈儿 鱼子酱卡包 黑', 2, 2, NULL, 4800.00, 5600.00, 1, '/static/img/products/wallet-chanel.jpg', '鱼子酱牛皮，金属双 C 装饰。', 1, '2026-06-20 10:20:00'),
(9, 'P20260720009', '卡地亚 Ballon Bleu 36mm 镶钻', 7, 3, NULL, 42000.00, 51000.00, 1, '/static/img/products/watch-cartier.jpg', '精钢表壳，蓝气球系列，走时正常。', 1, '2026-07-20 16:30:00'),
(10, 'P20260805010', '劳力士 Datejust 36mm 白金钢', 8, 3, NULL, 96000.00, 108000.00, 0, '/static/img/products/watch-rolex.jpg', '狗牙圈，五珠链，含保修卡。', 2, '2026-08-05 11:10:00'),
(11, 'P20260812011', '古驰 互锁 G 戒指 50 号', 4, 4, NULL, 3800.00, 4500.00, 1, '/static/img/products/jewelry-gucci.jpg', '925 银材质，可调节开口。', 1, '2026-08-12 15:40:00'),
(12, 'P20260901012', '古驰 厚底凉鞋 38 码', 4, 6, NULL, 5200.00, 6800.00, 1, '/static/img/products/shoes-gucci.jpg', '粉色皮革，GG 印花，仅试穿。', 0, NULL),
(13, 'P20260901013', '路易威登 丝质窄巾 黑', 1, 5, NULL, 2600.00, 3200.00, 1, '/static/img/products/scarf-lv.jpg', '真丝材质，Catogram 印花。', 1, '2026-09-01 09:50:00');

INSERT INTO `product_image` (`id`, `product_id`, `image_url`, `is_main`, `sort_no`) VALUES
(1, 1, '/static/img/products/bag-lv.jpg', 1, 0),
(2, 2, '/static/img/products/bag-chanel.jpg', 1, 0),
(3, 3, '/static/img/products/bag-hermes.jpg', 1, 0),
(4, 4, '/static/img/products/bag-gucci.jpg', 1, 0),
(5, 5, '/static/img/products/bag-prada.jpg', 1, 0),
(6, 6, '/static/img/products/bag-dior.jpg', 1, 0),
(7, 7, '/static/img/products/wallet-lv.jpg', 1, 0),
(8, 8, '/static/img/products/wallet-chanel.jpg', 1, 0),
(9, 9, '/static/img/products/watch-cartier.jpg', 1, 0),
(10, 10, '/static/img/products/watch-rolex.jpg', 1, 0),
(11, 11, '/static/img/products/jewelry-gucci.jpg', 1, 0),
(12, 12, '/static/img/products/shoes-gucci.jpg', 1, 0),
(13, 13, '/static/img/products/scarf-lv.jpg', 1, 0),
(14, 1, '/static/img/products/bag-lv.jpg', 0, 1),
(15, 2, '/static/img/products/bag-chanel.jpg', 0, 1);

-- 订单：8 笔，已完成 5 / 已支付 2 / 待支付 1
INSERT INTO `orders` (`id`, `order_no`, `user_id`, `total_amount`, `status`, `pay_time`, `finish_time`, `remark`) VALUES
(1, 'DD20260920001', 7, 9800.00, 2, '2026-09-20 10:30:00', '2026-09-24 15:00:00', '已完成，等待结算给卖家'),
(2, 'DD20260912002', 8, 45000.00, 2, '2026-09-12 20:10:00', '2026-09-16 14:20:00', '已完成'),
(3, 'DD20260828003', 7, 26000.00, 2, '2026-08-28 09:15:00', '2026-09-01 11:40:00', '已完成'),
(4, 'DD20260815004', 8, 15800.00, 2, '2026-08-15 19:40:00', '2026-08-19 10:10:00', '已完成'),
(5, 'DD20261124005', 7, 96000.00, 1, '2026-11-24 21:05:00', NULL, '已支付，待发货'),
(6, 'DD20261122006', 8, 16100.00, 2, '2026-11-22 12:30:00', '2026-11-26 09:20:00', '已完成，含两件商品'),
(7, 'DD20261118007', 7, 36000.00, 1, '2026-11-18 10:00:00', NULL, '已支付，待发货'),
(8, 'DD20261126008', 8, 45800.00, 0, NULL, NULL, '待支付');

INSERT INTO `order_item` (`id`, `order_id`, `product_id`, `product_title`, `price`, `quantity`, `subtotal`) VALUES
(1, 1, 1, '路易威登 Speedy 25 老花', 9800.00, 1, 9800.00),
(2, 2, 2, '香奈儿 Classic Flap 中号 黑金', 45000.00, 1, 45000.00),
(3, 3, 3, '爱马仕 Picotin 18 金棕', 26000.00, 1, 26000.00),
(4, 4, 4, '古驰 Dionysus 中号 酒神包', 15800.00, 1, 15800.00),
(5, 5, 10, '劳力士 Datejust 36mm 白金钢', 96000.00, 1, 96000.00),
(6, 6, 5, '普拉达 Galleria 中号 黑', 13500.00, 1, 13500.00),
(7, 6, 13, '路易威登 丝质窄巾 黑', 2600.00, 1, 2600.00),
(8, 7, 6, '迪奥 Lady Dior 迷你 粉', 36000.00, 1, 36000.00),
(9, 8, 9, '卡地亚 Ballon Bleu 36mm 镶钻', 42000.00, 1, 42000.00),
(10, 8, 11, '古驰 互锁 G 戒指 50 号', 3800.00, 1, 3800.00);

-- 支付流水：7 条
INSERT INTO `payment` (`id`, `order_id`, `pay_no`, `pay_method`, `amount`, `status`, `pay_time`) VALUES
(1, 1, 'PAY20260920001', 1, 9800.00, 1, '2026-09-20 10:29:30'),
(2, 2, 'PAY20260912002', 2, 45000.00, 1, '2026-09-12 20:09:10'),
(3, 3, 'PAY20260828003', 1, 26000.00, 1, '2026-08-28 09:14:20'),
(4, 4, 'PAY20260815004', 3, 15800.00, 1, '2026-08-15 19:39:50'),
(5, 5, 'PAY20261124005', 1, 96000.00, 1, '2026-11-24 21:04:10'),
(6, 6, 'PAY20261122006', 2, 16100.00, 1, '2026-11-22 12:29:40'),
(7, 7, 'PAY20261118007', 1, 36000.00, 1, '2026-11-18 09:59:30');

-- 结算单：5 条，佣金 10%
INSERT INTO `settlement` (`id`, `settlement_no`, `consignment_id`, `order_id`, `seller_id`, `amount`, `status`, `settle_time`, `remark`) VALUES
(1, 'JS20260928001', 16, 1, 3, 8820.00, 1, '2026-09-28 10:00:00', '佣金 10%'),
(2, 'JS20260920002', 17, 2, 3, 40500.00, 1, '2026-09-20 10:00:00', '佣金 10%'),
(3, 'JS20260905003', 18, 3, 4, 23400.00, 1, '2026-09-05 10:00:00', '佣金 10%'),
(4, 'JS20260823004', 19, 4, 5, 14220.00, 1, '2026-08-23 10:00:00', '佣金 10%'),
(5, 'JS20261130005', 20, 6, 6, 14490.00, 0, NULL, '待结算，佣金 10%');
