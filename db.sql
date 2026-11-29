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
-- 初始化数据
-- 账号密码统一为 123456：password = MD5(CONCAT(salt, '123456'))
-- 示例：admin 的 salt='a1b2c3d4e5f6g7h8'，MD5('a1b2c3d4e5f6g7h8123456')
-- =====================================================================

INSERT INTO `role` (`id`, `role_code`, `role_name`, `remark`) VALUES
(1, 'admin',         '管理员',   '系统管理员，可管理商品、鉴定与订单'),
(2, 'authenticator', '鉴定师',   '负责寄售单的实物鉴定'),
(3, 'user',          '普通用户', '既可以寄售也可以购买');

INSERT INTO `user` (`id`, `username`, `password`, `salt`, `phone`, `real_name`, `avatar`, `role_id`, `status`) VALUES
(1, 'admin',    MD5(CONCAT('a1b2c3d4e5f6g7h8', '123456')), 'a1b2c3d4e5f6g7h8', '13800000001', '系统管理员', NULL, 1, 1),
(2, 'auth01',   MD5(CONCAT('z9y8x7w6v5u4t3s2', '123456')), 'z9y8x7w6v5u4t3s2', '13800000002', '王鉴定',     NULL, 2, 1),
(3, 'seller01', MD5(CONCAT('q1w2e3r4t5y6u7i8', '123456')), 'q1w2e3r4t5y6u7i8', '13800000003', '李佳',       NULL, 3, 1),
(4, 'seller02', MD5(CONCAT('m9n8b7v6c5x4z3l2', '123456')), 'm9n8b7v6c5x4z3l2', '13800000004', '陈曦',       NULL, 3, 1),
(5, 'buyer01',  MD5(CONCAT('p0o9i8u7y6t5r4e3', '123456')), 'p0o9i8u7y6t5r4e3', '13800000005', '张伟',       NULL, 3, 1),
(6, 'buyer02',  MD5(CONCAT('k1j2h3g4f5d6s7a8', '123456')), 'k1j2h3g4f5d6s7a8', '13800000006', '刘敏',       NULL, 3, 1);

INSERT INTO `brand` (`id`, `brand_name_cn`, `brand_name_en`, `logo_url`, `sort_no`) VALUES
(1, '路易威登', 'Louis Vuitton', NULL, 1),
(2, '香奈儿',   'Chanel',        NULL, 2),
(3, '爱马仕',   'Hermès',        NULL, 3),
(4, '古驰',     'Gucci',         NULL, 4),
(5, '普拉达',   'Prada',         NULL, 5),
(6, '迪奥',     'Dior',          NULL, 6);

INSERT INTO `category` (`id`, `category_name`, `sort_no`) VALUES
(1, '包袋', 1),
(2, '皮具', 2),
(3, '腕表', 3),
(4, '珠宝', 4),
(5, '服饰', 5),
(6, '鞋履', 6);

-- 寄售单：覆盖 待收件 / 已收件 / 鉴定中 / 已通过 / 已退回
INSERT INTO `consignment_order` (`id`, `order_no`, `seller_id`, `item_name`, `brand_id`, `category_id`, `expected_price`, `item_desc`, `status`, `receive_time`, `remark`) VALUES
(1, 'XS20261120001', 3, '香奈儿 Classic Flap 中号 鱼子酱牛皮', 2, 1, 30000.00, '95 新，含防尘袋与盒子', 0, NULL,                  '等待卖家寄出'),
(2, 'XS20261121002', 3, '爱马仕 Birkin 30 金棕色 Togo 皮',     3, 1, 90000.00, '98 新，附件齐全',       1, '2026-11-21 15:00:00', '已签收待鉴定'),
(3, 'XS20261122003', 4, '路易威登 Neverfull MM 老花托特包',    1, 1, 10000.00, '9 成新，内衬有轻微使用痕迹', 2, '2026-11-22 15:00:00', '鉴定师处理中'),
(4, 'XS20261123004', 4, '爱马仕 Birkin 30 金棕色 Togo 皮',     3, 1, 120000.00, '99 新，全套附件',      3, '2026-11-23 15:00:00', '鉴定为真，已生成商品上架'),
(5, 'XS20261124005', 3, '路易威登 Keepall 45 旅行袋',          1, 2, 12000.00, '95 新，五金完好',       3, '2026-11-24 15:00:00', '鉴定为真，已生成商品上架'),
(6, 'XS20261125006', 4, '古驰 GG Marmont 链条包',              4, 1, 8000.00,  '98 新，含防尘袋',       4, '2026-11-25 15:00:00', '鉴定为假货，已退回卖家');

-- 鉴定记录：覆盖 真品 / 假货 / 待复核
INSERT INTO `authentication` (`id`, `consignment_id`, `authenticator_id`, `result`, `auth_time`, `remark`) VALUES
(1, 4, 2, 1, '2026-11-24 14:00:00', '包身走线、五金、序列号均符合正品特征'),
(2, 6, 2, 2, '2026-11-25 16:30:00', '走线与五金工艺不符，判定为仿品'),
(3, 3, 2, 0, NULL,                  '等待二次复核'),
(4, 5, 2, 1, '2026-11-25 11:00:00', '鉴定为真，可上架');

-- 商品：覆盖 已上架 / 已下架 / 已售出
INSERT INTO `product` (`id`, `product_no`, `title`, `brand_id`, `category_id`, `consignment_id`, `price`, `original_price`, `stock`, `cover_url`, `description`, `status`, `publish_time`) VALUES
(1, 'P20261129001', '路易威登 Neverfull MM 老花托特包',   1, 1, NULL, 12800.00, 15000.00, 1, 'https://picsum.photos/seed/lv-neverfull/800/600', '经典老花帆布，通勤容量大。', 1, '2026-11-20 09:00:00'),
(2, 'P20261129002', '香奈儿 Classic Flap 中号 鱼子酱牛皮',  2, 1, NULL, 42800.00, 52000.00, 1, 'https://picsum.photos/seed/chanel-cf/800/600',    '鱼子酱牛皮，金属双 C 扣。', 1, '2026-11-20 09:10:00'),
(3, 'P20261129003', '爱马仕 Birkin 30 金棕色 Togo 皮',      3, 1, 4,    128000.00, 150000.00, 0, 'https://picsum.photos/seed/hermes-birkin/800/600', '寄售商品，鉴定通过后上架，已售出。', 2, '2026-11-24 17:00:00'),
(4, 'P20261129004', '古驰 GG Marmont 链条包',              4, 1, NULL, 9800.00, 12000.00, 1, 'https://picsum.photos/seed/gucci-marmont/800/600', '经典双 G 浮雕，暂时下架补拍图。', 0, NULL),
(5, 'P20261129005', '普拉达 Saffiano 皮革钱包',            5, 2, NULL, 3200.00, 4000.00, 1, 'https://picsum.photos/seed/prada-wallet/800/600', '十字纹牛皮，长款钱包。', 1, '2026-11-21 10:00:00'),
(6, 'P20261129006', '迪奥 Lady Dior 中号 藤格纹',          6, 1, NULL, 32800.00, 38000.00, 1, 'https://picsum.photos/seed/dior-lady/800/600',    '藤格纹小羊皮，含肩带。', 1, '2026-11-21 10:10:00'),
(7, 'P20261129007', '路易威登 Keepall 45 旅行袋',          1, 2, 5,    15600.00, 18000.00, 0, 'https://picsum.photos/seed/lv-keepall/800/600',   '寄售商品，鉴定通过后上架，已售出。', 2, '2026-11-25 12:00:00'),
(8, 'P20261129008', '香奈儿 珍珠长项链',                   2, 4, NULL, 8800.00, 10500.00, 1, 'https://picsum.photos/seed/chanel-pearl/800/600', '复古珍珠长项链，可绕两圈。', 1, '2026-11-22 11:00:00');

INSERT INTO `product_image` (`id`, `product_id`, `image_url`, `is_main`, `sort_no`) VALUES
(1, 1, 'https://picsum.photos/seed/lv-neverfull/800/600',   1, 0),
(2, 1, 'https://picsum.photos/seed/lv-neverfull-2/800/600', 0, 1),
(3, 2, 'https://picsum.photos/seed/chanel-cf/800/600',       1, 0),
(4, 3, 'https://picsum.photos/seed/hermes-birkin/800/600',   1, 0),
(5, 4, 'https://picsum.photos/seed/gucci-marmont/800/600',   1, 0),
(6, 5, 'https://picsum.photos/seed/prada-wallet/800/600',    1, 0),
(7, 6, 'https://picsum.photos/seed/dior-lady/800/600',       1, 0),
(8, 7, 'https://picsum.photos/seed/lv-keepall/800/600',      1, 0),
(9, 8, 'https://picsum.photos/seed/chanel-pearl/800/600',    1, 0),
(10, 8, 'https://picsum.photos/seed/chanel-pearl-2/800/600', 0, 1);

-- 订单：覆盖 待支付 / 已支付 / 已完成
INSERT INTO `orders` (`id`, `order_no`, `user_id`, `total_amount`, `status`, `pay_time`, `finish_time`, `remark`) VALUES
(1, 'DD20261126001', 5, 128000.00, 2, '2026-11-26 10:30:00', '2026-11-28 15:00:00', '已完成，等待结算给卖家'),
(2, 'DD20261127002', 6, 15600.00,  1, '2026-11-27 20:10:00', NULL,                  '已支付，待发货'),
(3, 'DD20261128003', 5, 12000.00,  0, NULL,                  NULL,                  '待支付'),
(4, 'DD20261129004', 6, 42800.00,  1, '2026-11-29 09:15:00', NULL,                  '已支付');

INSERT INTO `order_item` (`id`, `order_id`, `product_id`, `product_title`, `price`, `quantity`, `subtotal`) VALUES
(1, 1, 3, '爱马仕 Birkin 30 金棕色 Togo 皮',       128000.00, 1, 128000.00),
(2, 2, 7, '路易威登 Keepall 45 旅行袋',             15600.00, 1, 15600.00),
(3, 3, 5, '普拉达 Saffiano 皮革钱包',               3200.00,  1, 3200.00),
(4, 3, 8, '香奈儿 珍珠长项链',                      8800.00,  1, 8800.00),
(5, 4, 2, '香奈儿 Classic Flap 中号 鱼子酱牛皮',     42800.00, 1, 42800.00);

INSERT INTO `payment` (`id`, `order_id`, `pay_no`, `pay_method`, `amount`, `status`, `pay_time`) VALUES
(1, 1, 'PAY20261126001', 1, 128000.00, 1, '2026-11-26 10:29:30'),
(2, 2, 'PAY20261127002', 2, 15600.00,  1, '2026-11-27 20:09:50'),
(3, 3, 'PAY20261128003', 1, 12000.00,  0, NULL);

INSERT INTO `settlement` (`id`, `settlement_no`, `consignment_id`, `order_id`, `seller_id`, `amount`, `status`, `settle_time`, `remark`) VALUES
(1, 'JS20261128001', 4, 1, 4, 115200.00, 1, '2026-11-28 16:00:00', '按成交价 90% 结算给卖家'),
(2, 'JS20261129002', 5, 2, 3, 14040.00,  1, '2026-11-29 10:00:00', '按成交价 90% 结算给卖家');

SET FOREIGN_KEY_CHECKS = 1;
