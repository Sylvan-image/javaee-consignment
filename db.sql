-- =====================================================================
-- 奢侈品寄售鉴定平台（T15） 数据库初始化脚本
-- 库名：consignment   字符集：utf8mb4   排序规则：utf8mb4_general_ci   引擎：InnoDB
-- 兼容：MySQL 8.0.13 / 8.0.43（不使用 CHECK 约束、不使用 FOREIGN KEY，只建普通索引）
-- 用法：mysql -uroot -p < db.sql
-- 说明：脚本可重复执行；每次执行都会重建 18 张表并重灌初始化数据
-- 状态机：0 待寄出 → 1 已签收 → 2 鉴定中 → 3 真品/待选择 或 4 假货/待退回
--         3 → 5 存档在仓待售 或 6 已退回自售；4 → 6；5 → 7 已售出 或 6
-- 费用：鉴定费一次性；真品在仓期间按月产生仓储滞留费 + 养护费
-- =====================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE DATABASE IF NOT EXISTS `consignment`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;

USE `consignment`;

DROP TABLE IF EXISTS `customer_service`;
DROP TABLE IF EXISTS `cart`;
DROP TABLE IF EXISTS `fee_bill`;
DROP TABLE IF EXISTS `storage_record`;
DROP TABLE IF EXISTS `fee_rule`;
DROP TABLE IF EXISTS `settlement`;
DROP TABLE IF EXISTS `payment`;
DROP TABLE IF EXISTS `order_fee`;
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
  `create_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `is_deleted`  TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_role_code` (`role_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='角色字典';

-- ---------------------------------------------------------------------
-- 2. user 账号与身份（普通用户既是买家也是卖家）
-- ---------------------------------------------------------------------
CREATE TABLE `user` (
  `id`              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username`        VARCHAR(50)     NOT NULL                COMMENT '登录名',
  `password`        CHAR(32)        NOT NULL                COMMENT '密码：MD5(CONCAT(salt, 明文))',
  `salt`            CHAR(16)        NOT NULL                COMMENT '盐，每人固定 16 位',
  `phone`           VARCHAR(20)     NOT NULL                COMMENT '手机号',
  `real_name`       VARCHAR(50)     NULL                    COMMENT '真实姓名或昵称',
  `avatar`          VARCHAR(255)    NULL                    COMMENT '头像 URL',
  `role_id`         BIGINT UNSIGNED NOT NULL                COMMENT '角色ID：1 管理员 2 鉴定师 3 普通用户',
  `status`          TINYINT         NOT NULL DEFAULT 1      COMMENT '状态：0 禁用 1 正常',
  `last_login_time` DATETIME        NULL,
  `create_time`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `is_deleted`      TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_username` (`username`),
  UNIQUE KEY `uk_user_phone` (`phone`),
  KEY `idx_user_role_id` (`role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='账号与身份';

-- ---------------------------------------------------------------------
-- 3. brand 品牌字典
-- ---------------------------------------------------------------------
CREATE TABLE `brand` (
  `id`            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `brand_name_cn` VARCHAR(50)     NOT NULL,
  `brand_name_en` VARCHAR(50)     NOT NULL,
  `logo_url`      VARCHAR(255)    NULL,
  `sort_no`       INT             NOT NULL DEFAULT 0,
  `create_time`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `is_deleted`    TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_brand_brand_name_en` (`brand_name_en`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='品牌字典';

-- ---------------------------------------------------------------------
-- 4. category 品类字典
-- ---------------------------------------------------------------------
CREATE TABLE `category` (
  `id`            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `category_name` VARCHAR(50)     NOT NULL,
  `sort_no`       INT             NOT NULL DEFAULT 0,
  `create_time`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `is_deleted`    TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_category_category_name` (`category_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='品类字典';

-- ---------------------------------------------------------------------
-- 5. consignment_order 寄售单（含鉴定分支、在仓与成交信息）
-- ---------------------------------------------------------------------
CREATE TABLE `consignment_order` (
  `id`             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `order_no`       VARCHAR(32)     NOT NULL                COMMENT '寄售单号，唯一',
  `seller_id`      BIGINT UNSIGNED NOT NULL                COMMENT '寄售人 user.id',
  `item_name`      VARCHAR(100)    NOT NULL                COMMENT '物品名称',
  `brand_id`       BIGINT UNSIGNED NULL,
  `category_id`    BIGINT UNSIGNED NULL,
  `expected_price` DECIMAL(10,2)   NOT NULL DEFAULT 0.00   COMMENT '卖家期望价（元）',
  `item_desc`      VARCHAR(500)    NULL,
  `status`         TINYINT         NOT NULL DEFAULT 0      COMMENT '0 待寄出 1 已签收 2 鉴定中 3 真品-待选择 4 假货-待退回 5 存档在仓待售 6 已退回自售 7 已售出 8 已取消',
  `auth_result`    TINYINT         NULL                    COMMENT '鉴定结论：1 真品 2 假货',
  `storage_choice` TINYINT         NULL                    COMMENT '真品去向：1 存档在仓待售 2 退回自售',
  `in_stock_time`  DATETIME        NULL                    COMMENT '入仓时间',
  `sold_time`      DATETIME        NULL                    COMMENT '售出时间',
  `sale_price`     DECIMAL(10,2)   NULL                    COMMENT '成交价（元）',
  `appraised_price` DECIMAL(10,2)  NULL                    COMMENT '平台估价（元）：鉴定师给出、管理员审核通过后卖家可见',
  `appraisal_status` TINYINT       NULL                    COMMENT '平台估价状态：0 待审核 1 已通过 2 已驳回',
  `appraised_by`   BIGINT UNSIGNED NULL                    COMMENT '给出估价的鉴定师 user.id',
  `appraisal_time` DATETIME        NULL                    COMMENT '给出估价时间',
  `receive_time`   DATETIME        NULL                    COMMENT '签收时间',
  `pickup_address` VARCHAR(255)    NULL                    COMMENT '上门取件地址（省市区+详细地址）',
  `pickup_time`    VARCHAR(100)    NULL                    COMMENT '预约上门时间（日期+时段）',
  `return_tracking_no` VARCHAR(64)  NULL                    COMMENT '退回寄件单号：管理员回寄时填写，卖家可见',
  `remark`         VARCHAR(200)    NULL,
  `create_time`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `is_deleted`     TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_consignment_order_order_no` (`order_no`),
  KEY `idx_consignment_order_seller_id` (`seller_id`),
  KEY `idx_consignment_order_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='寄售单';

-- ---------------------------------------------------------------------
-- 6. authentication 鉴定记录
-- ---------------------------------------------------------------------
CREATE TABLE `authentication` (
  `id`               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `consignment_id`   BIGINT UNSIGNED NOT NULL,
  `authenticator_id` BIGINT UNSIGNED NOT NULL,
  `result`           TINYINT         NOT NULL DEFAULT 0    COMMENT '0 待复核 1 真品 2 假货',
  `auth_time`        DATETIME        NULL,
  `evidence_url`     VARCHAR(255)    NULL,
  `remark`           VARCHAR(200)    NULL,
  `condition_grade`  VARCHAR(20)     NULL                    COMMENT '成色：如 98新/95新/9成新（鉴定结论给出）',
  `defect_desc`      VARCHAR(500)    NULL                    COMMENT '瑕疵描述（鉴定结论给出，上架时带入商品）',
  `create_time`      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time`      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `is_deleted`       TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_authentication_consignment_id` (`consignment_id`),
  KEY `idx_authentication_authenticator_id` (`authenticator_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='鉴定记录';

-- ---------------------------------------------------------------------
-- 7. product 商品
-- ---------------------------------------------------------------------
CREATE TABLE `product` (
  `id`             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `product_no`     VARCHAR(32)     NOT NULL                COMMENT '商品编号，唯一',
  `title`          VARCHAR(100)    NOT NULL,
  `brand_id`       BIGINT UNSIGNED NOT NULL,
  `category_id`    BIGINT UNSIGNED NOT NULL,
  `consignment_id` BIGINT UNSIGNED NULL                    COMMENT '来源寄售单；自营为空',
  `price`          DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
  `original_price` DECIMAL(10,2)   NULL,
  `stock`          INT             NOT NULL DEFAULT 1,
  `cover_url`      VARCHAR(255)    NULL,
  `description`    TEXT            NULL,
  `condition_grade` VARCHAR(20)    NULL                    COMMENT '成色：如 全新/95新/9成新',
  `defect_desc`    VARCHAR(500)    NULL                    COMMENT '瑕疵描述：如 边角轻微磨损、配件缺失',
  `status`         TINYINT         NOT NULL DEFAULT 1      COMMENT '0 已下架 1 已上架 2 已售出',
  `publish_time`   DATETIME        NULL,
  `create_time`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `is_deleted`     TINYINT         NOT NULL DEFAULT 0,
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
  `id`          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `product_id`  BIGINT UNSIGNED NOT NULL,
  `image_url`   VARCHAR(255)    NOT NULL,
  `is_main`     TINYINT         NOT NULL DEFAULT 0,
  `sort_no`     INT             NOT NULL DEFAULT 0,
  `create_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `is_deleted`  TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_product_image_product_id` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='商品图集';

-- ---------------------------------------------------------------------
-- 9. fee_rule 计费规则
-- ---------------------------------------------------------------------
CREATE TABLE `fee_rule` (
  `id`          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `fee_code`    VARCHAR(32)     NOT NULL                COMMENT 'APPRAISAL / STORAGE / CARE',
  `fee_name`    VARCHAR(50)     NOT NULL,
  `amount`      DECIMAL(10,2)   NOT NULL DEFAULT 0.00   COMMENT '金额（元）',
  `unit`        TINYINT         NOT NULL DEFAULT 1      COMMENT '1 一次性 2 按月',
  `remark`      VARCHAR(200)    NULL,
  `create_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `is_deleted`  TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_fee_rule_fee_code` (`fee_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='计费规则';

-- ---------------------------------------------------------------------
-- 10. fee_bill 费用账单（鉴定费 / 仓储滞留费 / 养护费）
-- ---------------------------------------------------------------------
CREATE TABLE `fee_bill` (
  `id`             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `bill_no`        VARCHAR(48)     NOT NULL                COMMENT '账单号，唯一；同一单同一期不重复生成',
  `consignment_id` BIGINT UNSIGNED NOT NULL,
  `seller_id`      BIGINT UNSIGNED NOT NULL,
  `fee_type`       TINYINT         NOT NULL                COMMENT '1 鉴定费 2 仓储滞留费 3 养护费',
  `amount`         DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
  `period`         VARCHAR(7)      NOT NULL                COMMENT '账期 YYYY-MM；一次性费用为 ONCE',
  `status`         TINYINT         NOT NULL DEFAULT 0      COMMENT '0 待支付 1 已支付',
  `pay_time`       DATETIME        NULL,
  `remark`         VARCHAR(200)    NULL,
  `create_time`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `is_deleted`     TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_fee_bill_bill_no` (`bill_no`),
  KEY `idx_fee_bill_seller_id` (`seller_id`),
  KEY `idx_fee_bill_consignment_id` (`consignment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='费用账单';

-- ---------------------------------------------------------------------
-- 11. storage_record 在仓记录
-- ---------------------------------------------------------------------
CREATE TABLE `storage_record` (
  `id`                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `consignment_id`      BIGINT UNSIGNED NOT NULL,
  `product_id`          BIGINT UNSIGNED NULL,
  `in_time`             DATETIME        NOT NULL,
  `out_time`            DATETIME        NULL,
  `monthly_storage_fee` DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
  `monthly_care_fee`    DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
  `last_billed_period`  VARCHAR(7)      NULL                COMMENT '最后一次出账的月份',
  `status`              TINYINT         NOT NULL DEFAULT 1  COMMENT '1 在仓 0 已出库',
  `create_time`         DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_storage_consignment_id` (`consignment_id`),
  KEY `idx_storage_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='在仓记录（按月计仓储与养护费）';

-- ---------------------------------------------------------------------
-- 12. cart 购物车
-- ---------------------------------------------------------------------
CREATE TABLE `cart` (
  `id`          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`     BIGINT UNSIGNED NOT NULL,
  `product_id`  BIGINT UNSIGNED NOT NULL,
  `quantity`    INT             NOT NULL DEFAULT 1,
  `create_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `is_deleted`  TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_cart_user_product` (`user_id`, `product_id`),
  KEY `idx_cart_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='购物车';

-- ---------------------------------------------------------------------
-- 13. customer_service 人工客服工单
-- ---------------------------------------------------------------------
CREATE TABLE `customer_service` (
  `id`          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`     BIGINT UNSIGNED NOT NULL,
  `subject`     VARCHAR(100)    NOT NULL,
  `content`     VARCHAR(1000)   NOT NULL,
  `status`      TINYINT         NOT NULL DEFAULT 0      COMMENT '0 待回复 1 已回复',
  `reply`       VARCHAR(1000)   NULL,
  `create_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `reply_time`  DATETIME        NULL,
  `is_deleted`  TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_customer_service_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='人工客服工单';

-- ---------------------------------------------------------------------
-- 14. orders 买家订单
-- ---------------------------------------------------------------------
CREATE TABLE `orders` (
  `id`           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_no`     VARCHAR(32)     NOT NULL,
  `user_id`      BIGINT UNSIGNED NOT NULL,
  `total_amount` DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
  `status`       TINYINT         NOT NULL DEFAULT 0      COMMENT '0 待支付 1 已支付/待发货 2 已完成 3 已取消 4 运输中 5 已签收',
  `receiver_address` VARCHAR(255) NULL                   COMMENT '买家收货地址（下单时填写）',
  `receiver_phone`   VARCHAR(20)  NULL                   COMMENT '买家联系电话（下单时填写）',
  `pay_time`     DATETIME        NULL,
  `finish_time`  DATETIME        NULL,
  `tracking_no`  VARCHAR(64)     NULL                    COMMENT '快递单号：由管理员发货时填写，买家只读',
  `remark`       VARCHAR(200)    NULL,
  `create_time`  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time`  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `is_deleted`   TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_orders_order_no` (`order_no`),
  KEY `idx_orders_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='买家订单';

-- ---------------------------------------------------------------------
-- 15. order_item 订单明细
-- ---------------------------------------------------------------------
CREATE TABLE `order_item` (
  `id`            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_id`      BIGINT UNSIGNED NOT NULL,
  `product_id`    BIGINT UNSIGNED NOT NULL,
  `product_title` VARCHAR(100)    NOT NULL,
  `price`         DECIMAL(10,2)   NOT NULL,
  `quantity`      INT             NOT NULL DEFAULT 1,
  `subtotal`      DECIMAL(10,2)   NOT NULL,
  `create_time`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `is_deleted`    TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_order_item_order_id` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='订单明细';

-- ---------------------------------------------------------------------
-- 15b. order_fee 买家订单费用明细（小票明细落库，鉴定费必收）
-- ---------------------------------------------------------------------
CREATE TABLE `order_fee` (
  `id`          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_id`    BIGINT UNSIGNED NOT NULL,
  `fee_code`    VARCHAR(32)     NOT NULL                COMMENT 'APPRAISAL / STORAGE / CARE',
  `fee_name`    VARCHAR(50)     NOT NULL,
  `amount`      DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
  `create_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_fee_order_code` (`order_id`, `fee_code`),
  KEY `idx_order_fee_order_id` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='买家订单费用明细';

-- ---------------------------------------------------------------------
-- 16. payment 支付流水
-- ---------------------------------------------------------------------
CREATE TABLE `payment` (
  `id`          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_id`    BIGINT UNSIGNED NOT NULL,
  `pay_no`      VARCHAR(32)     NOT NULL,
  `pay_method`  TINYINT         NOT NULL DEFAULT 1      COMMENT '1 支付宝 2 微信 3 银行卡',
  `amount`      DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
  `status`      TINYINT         NOT NULL DEFAULT 0      COMMENT '0 待支付 1 支付成功 2 支付失败',
  `pay_time`    DATETIME        NULL,
  `create_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `is_deleted`  TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_payment_pay_no` (`pay_no`),
  KEY `idx_payment_order_id` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='支付流水';

-- ---------------------------------------------------------------------
-- 17. settlement 结算单（含佣金字段）
-- ---------------------------------------------------------------------
CREATE TABLE `settlement` (
  `id`              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `settlement_no`   VARCHAR(32)     NOT NULL,
  `consignment_id`  BIGINT UNSIGNED NOT NULL,
  `order_id`        BIGINT UNSIGNED NOT NULL,
  `seller_id`       BIGINT UNSIGNED NOT NULL,
  `amount`          DECIMAL(10,2)   NOT NULL DEFAULT 0.00 COMMENT '卖家实收（元）',
  `commission`      DECIMAL(10,2)   NOT NULL DEFAULT 0.00 COMMENT '平台佣金（元）',
  `status`          TINYINT         NOT NULL DEFAULT 0    COMMENT '0 待结算 1 已结算',
  `settle_time`     DATETIME        NULL,
  `remark`          VARCHAR(200)    NULL,
  `create_time`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `is_deleted`      TINYINT         NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_settlement_settlement_no` (`settlement_no`),
  KEY `idx_settlement_consignment_id` (`consignment_id`),
  KEY `idx_settlement_order_id` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='结算单';

-- =====================================================================
-- 初始化数据
-- 账号密码统一为 123456：password = MD5(CONCAT(salt, '123456'))
-- =====================================================================

INSERT INTO `role` (`id`, `role_code`, `role_name`, `remark`) VALUES
(1, 'admin',         '管理员',   '系统管理员，可管理商品、鉴定、费用与订单'),
(2, 'authenticator', '鉴定师',   '负责寄售单的实物鉴定与结论出具'),
(3, 'user',          '普通用户', '可寄售、可购买，拥有独立的用户端前台');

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

-- 追加演示鉴定师：鉴定中心可指定的人选，供管理员在鉴定工单「平台估价」面板选择（密码统一 123456）
INSERT INTO `user` (`id`, `username`, `password`, `salt`, `phone`, `real_name`, `avatar`, `role_id`, `status`) VALUES
(16, 'auth02', MD5(CONCAT('s2t3u4v5w6x7y8z9', '123456')), 's2t3u4v5w6x7y8z9', '13800000016', '林鉴', NULL, 2, 1),
(17, 'auth03', MD5(CONCAT('j1k2l3m4n5o6p7q8', '123456')), 'j1k2l3m4n5o6p7q8', '13800000017', '何鉴', NULL, 2, 1);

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
(1, '包袋', 1), (2, '皮具', 2), (3, '腕表', 3),
(4, '珠宝', 4), (5, '服饰', 5), (6, '鞋履', 6);

-- 计费规则：鉴定费一次性；在仓期间按月计仓储滞留费 + 养护费
INSERT INTO `fee_rule` (`id`, `fee_code`, `fee_name`, `amount`, `unit`, `remark`) VALUES
(1, 'APPRAISAL', '鉴定费',     199.00, 1, '每件寄售品出具鉴定结论时一次性收取，真假均收'),
(2, 'STORAGE',   '仓储滞留费',  80.00, 2, '真品选择存档在仓后按月收取'),
(3, 'CARE',      '养护费',      50.00, 2, '在仓商品清洁与保养，按月收取');

-- 寄售单 29 条（status 已按新状态机填写；36 为待上架演示单）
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
(16, 'XS20260910016', 6, '路易威登 Speedy 25 老花', 1, 1, 9800.00, '95 新，拉链顺滑', 7, '2026-09-11 10:00:00', '鉴定为真，存档后已售出', '2026-09-10 09:40:00'),
(17, 'XS20260902017', 3, '香奈儿 Classic Flap 中号 黑金', 2, 1, 45000.00, '99 新，全套附件', 7, '2026-09-03 14:20:00', '鉴定为真，存档后已售出', '2026-09-02 10:30:00'),
(18, 'XS20260820018', 4, '爱马仕 Picotin 18 金棕', 3, 1, 26000.00, '97 新，含防尘袋', 7, '2026-08-21 16:00:00', '鉴定为真，存档后已售出', '2026-08-20 15:10:00'),
(19, 'XS20260808019', 5, '古驰 Dionysus 中号 酒神包', 4, 1, 15800.00, '9 成新，链条完好', 7, '2026-08-09 11:40:00', '鉴定为真，存档后已售出', '2026-08-08 13:20:00'),
(20, 'XS20260722020', 6, '普拉达 Galleria 中号 黑', 5, 1, 13500.00, '96 新，含防尘袋', 7, '2026-07-23 09:30:00', '鉴定为真，存档后已售出', '2026-07-22 14:50:00'),
(21, 'XS20260705021', 3, '迪奥 Lady Dior 迷你 粉', 6, 1, 36000.00, '98 新，配全套包装', 5, '2026-07-06 15:20:00', '鉴定为真，存档在仓待售', '2026-07-05 10:40:00'),
(22, 'XS20260625022', 4, '路易威登 Zippy 拉链钱包 老花', 1, 2, 5800.00, '95 新，内里干净', 5, '2026-06-26 10:10:00', '鉴定为真，存档在仓待售', '2026-06-25 09:00:00'),
(23, 'XS20260612023', 5, '香奈儿 珍珠长项链', 2, 4, 8800.00, '98 新，含盒', 3, '2026-06-13 14:00:00', '鉴定为真，等待卖家选择存档或退回', '2026-06-12 11:20:00'),
(24, 'XS20261015024', 6, '古驰 老爹鞋 38 码', 4, 6, 4200.00, '95 新，鞋盒齐全', 4, '2026-10-16 11:00:00', '鉴定为假货，仅收取鉴定费，待退回', '2026-10-15 16:30:00'),
(25, 'XS20261002025', 3, '香奈儿 19 腰包 黑', 2, 1, 12000.00, '99 新，含防尘袋', 4, '2026-10-03 10:20:00', '走线与五金不符，判定为仿品', '2026-10-02 09:10:00'),
(26, 'XS20260918026', 4, '路易威登 丝质窄巾 黑', 1, 5, 2600.00, '98 新，无吊牌', 6, '2026-09-19 15:30:00', '鉴定为假货，已退回自售', '2026-09-18 14:00:00'),
(27, 'XS20260828027', 5, '爱马仕 H 扣皮带 95cm', 3, 2, 5600.00, '95 新，孔位有使用痕迹', 6, '2026-08-29 10:50:00', '扣头刻字工艺不符，已退回', '2026-08-28 16:20:00'),
(28, 'XS20260730028', 6, '普拉达 尼龙双肩包 黑', 5, 1, 7800.00, '9 成新，肩带有磨损', 6, '2026-07-31 09:40:00', '序列号无法验证，已退回', '2026-07-30 11:00:00'),
-- 待上架演示单：真品、卖家已同意上架（status 5）、已有平台估价，但尚未生成商品，用于演示工作台第三阶段
(36, 'XS20261215036', 15, '卡地亚 Tank Must 腕表', 7, 3, 32000.00, '98 新，石英机芯，含原盒', 5, '2026-12-10 10:00:00', '鉴定为真，存档在仓待上架', '2026-12-09 09:30:00');

-- 补齐鉴定结论、去向、成交价与入仓时间
UPDATE consignment_order SET auth_result = 1 WHERE id BETWEEN 16 AND 23;
UPDATE consignment_order SET auth_result = 2 WHERE id BETWEEN 24 AND 28;
UPDATE consignment_order SET storage_choice = 1 WHERE id BETWEEN 16 AND 22;
UPDATE consignment_order SET in_stock_time = '2026-07-01 10:00:00' WHERE id IN (21, 22);
UPDATE consignment_order SET sale_price = expected_price, sold_time = '2026-09-28 10:00:00' WHERE id BETWEEN 16 AND 20;
-- 待上架演示单补齐：真品结论、已存档在仓、平台估价已通过审核
UPDATE consignment_order SET auth_result = 1, storage_choice = 1,
  in_stock_time = '2026-12-10 10:00:00', appraised_price = 29800.00,
  appraisal_status = 1, appraised_by = 2, appraisal_time = '2026-12-11 10:00:00'
WHERE id = 36;

-- 补齐上门取件地址与预约时段（专员上门取件，卖家不填快递单号；管理员寄售单列表可见）
UPDATE consignment_order SET
  pickup_address = CASE seller_id
    WHEN 3 THEN '上海市静安区南京西路 1266 号恒隆广场 2 座 1801'
    WHEN 4 THEN '北京市朝阳区建国路 87 号 SKP 公寓 3-1202'
    WHEN 5 THEN '杭州市西湖区延安路 385 号嘉里中心 1-902'
    WHEN 6 THEN '广州市天河区珠江新城华夏路 10 号富力中心 2205'
    WHEN 15 THEN '深圳市南山区科苑南路 2888 号华润城 5-1601'
    ELSE '上海市黄浦区淮海中路 300 号香港新世界大厦 12F' END,
  pickup_time = CONCAT(DATE_FORMAT(DATE_ADD(create_time, INTERVAL 1 DAY), '%Y-%m-%d'), ' ',
                       IF(id % 2 = 0, '10:00-12:00', '14:00-16:00'))
WHERE pickup_address IS NULL AND is_deleted = 0;

-- 鉴定记录 18 条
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
(15, 26, 2, 2, '2026-09-19 15:30:00', '水洗标与正品不符，判定为仿品', '2026-09-19 15:30:00'),
(16, 27, 2, 2, '2026-08-29 15:30:00', '扣头刻字工艺不符，判定为仿品', '2026-08-29 10:50:00'),
(17, 28, 2, 2, '2026-07-31 15:30:00', '序列号无法验证，判定为仿品', '2026-07-31 09:40:00'),
-- 待上架演示单的鉴定结论（成色 / 瑕疵只在这里录一次）
(20, 36, 2, 1, '2026-12-10 15:00:00', '机芯编号与官方记录一致，判定为真品', '2026-12-10 10:00:00');

UPDATE authentication SET condition_grade = '98新', defect_desc = '表带有轻微使用痕迹，表壳与表盘完好' WHERE id = 20;

-- 商品 13 件（图片为站内静态图）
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

-- 演示成色/瑕疵：二手奢侈品孤品的核心展示字段
UPDATE `product` SET `condition_grade`='95新', `defect_desc`='包角轻微磨损，五金完好' WHERE id=1;
UPDATE `product` SET `condition_grade`='9成新', `defect_desc`='侧面有轻微划痕，配防尘袋' WHERE id=2;
UPDATE `product` SET `condition_grade`='98新', `defect_desc`='无明显瑕疵，附件齐全' WHERE id=3;
UPDATE `product` SET `condition_grade`='95新', `defect_desc`='链条轻微氧化' WHERE id=4;
UPDATE `product` SET `condition_grade`='9成新', `defect_desc`='边角轻微磨损' WHERE id=5;
UPDATE `product` SET `condition_grade`='95新', `defect_desc`='无明显瑕疵' WHERE id=6;
UPDATE `product` SET `condition_grade`='98新', `defect_desc`='内里有轻微使用痕迹' WHERE id=7;
UPDATE `product` SET `condition_grade`='95新', `defect_desc`='无明显瑕疵' WHERE id=8;
UPDATE `product` SET `condition_grade`='95新', `defect_desc`='表带轻微划痕' WHERE id=9;
UPDATE `product` SET `condition_grade`='98新', `defect_desc`='附件齐全，无明显瑕疵' WHERE id=10;
UPDATE `product` SET `condition_grade`='9成新', `defect_desc`='表面有轻微划痕' WHERE id=11;
UPDATE `product` SET `condition_grade`='95新', `defect_desc`='鞋底轻微磨损，仅试穿' WHERE id=12;
UPDATE `product` SET `condition_grade`='98新', `defect_desc`='无明显瑕疵' WHERE id=13;

INSERT INTO `product_image` (`id`, `product_id`, `image_url`, `is_main`, `sort_no`) VALUES
(1, 1, '/static/img/products/bag-lv.jpg', 1, 0), (2, 2, '/static/img/products/bag-chanel.jpg', 1, 0),
(3, 3, '/static/img/products/bag-hermes.jpg', 1, 0), (4, 4, '/static/img/products/bag-gucci.jpg', 1, 0),
(5, 5, '/static/img/products/bag-prada.jpg', 1, 0), (6, 6, '/static/img/products/bag-dior.jpg', 1, 0),
(7, 7, '/static/img/products/wallet-lv.jpg', 1, 0), (8, 8, '/static/img/products/wallet-chanel.jpg', 1, 0),
(9, 9, '/static/img/products/watch-cartier.jpg', 1, 0), (10, 10, '/static/img/products/watch-rolex.jpg', 1, 0),
(11, 11, '/static/img/products/jewelry-gucci.jpg', 1, 0), (12, 12, '/static/img/products/shoes-gucci.jpg', 1, 0),
(13, 13, '/static/img/products/scarf-lv.jpg', 1, 0), (14, 1, '/static/img/products/bag-lv.jpg', 0, 1),
(15, 2, '/static/img/products/bag-chanel.jpg', 0, 1);

-- 在仓记录：21 / 22 已存档在仓，按月出账
INSERT INTO `storage_record` (`id`, `consignment_id`, `product_id`, `in_time`, `out_time`, `monthly_storage_fee`, `monthly_care_fee`, `last_billed_period`, `status`) VALUES
(1, 21, 6, '2026-07-15 10:40:00', NULL, 80.00, 50.00, '2026-11', 1),
(2, 22, 7, '2026-06-30 14:00:00', NULL, 80.00, 50.00, '2026-11', 1);

-- 费用账单：13 张鉴定费 + 4 张在仓月费
INSERT INTO `fee_bill` (`id`, `bill_no`, `consignment_id`, `seller_id`, `fee_type`, `amount`, `period`, `status`, `pay_time`, `remark`) VALUES
(1,  'FB00001601', 16, 6, 1, 199.00, 'ONCE', 1, '2026-09-11 17:00:00', '鉴定费（真品）'),
(2,  'FB00001701', 17, 3, 1, 199.00, 'ONCE', 1, '2026-09-03 17:00:00', '鉴定费（真品）'),
(3,  'FB00001801', 18, 4, 1, 199.00, 'ONCE', 1, '2026-08-21 17:00:00', '鉴定费（真品）'),
(4,  'FB00001901', 19, 5, 1, 199.00, 'ONCE', 1, '2026-08-09 17:00:00', '鉴定费（真品）'),
(5,  'FB00002001', 20, 6, 1, 199.00, 'ONCE', 1, '2026-07-23 17:00:00', '鉴定费（真品）'),
(6,  'FB00002101', 21, 3, 1, 199.00, 'ONCE', 1, '2026-07-06 17:00:00', '鉴定费（真品）'),
(7,  'FB00002201', 22, 4, 1, 199.00, 'ONCE', 1, '2026-06-26 17:00:00', '鉴定费（真品）'),
(8,  'FB00002301', 23, 5, 1, 199.00, 'ONCE', 0, NULL, '鉴定费（真品）· 待支付'),
(9,  'FB00002401', 24, 6, 1, 199.00, 'ONCE', 0, NULL, '鉴定费（假货，仅此一项）'),
(10, 'FB00002501', 25, 3, 1, 199.00, 'ONCE', 0, NULL, '鉴定费（假货，仅此一项）'),
(11, 'FB00002601', 26, 4, 1, 199.00, 'ONCE', 1, '2026-09-19 17:00:00', '鉴定费（假货）'),
(12, 'FB00002701', 27, 5, 1, 199.00, 'ONCE', 1, '2026-08-29 17:00:00', '鉴定费（假货）'),
(13, 'FB00002801', 28, 6, 1, 199.00, 'ONCE', 1, '2026-07-31 17:00:00', '鉴定费（假货）'),
(14, 'FB00002102202611', 21, 3, 2, 80.00, '2026-11', 0, NULL, '2026-11 仓储滞留费'),
(15, 'FB00002103202611', 21, 3, 3, 50.00, '2026-11', 0, NULL, '2026-11 养护费'),
(16, 'FB00002202202611', 22, 4, 2, 80.00, '2026-11', 0, NULL, '2026-11 仓储滞留费'),
(17, 'FB00002203202611', 22, 4, 3, 50.00, '2026-11', 0, NULL, '2026-11 养护费');

-- 购物车 / 客服工单
INSERT INTO `cart` (`id`, `user_id`, `product_id`, `quantity`) VALUES
(1, 7, 6, 1), (2, 7, 9, 1);

INSERT INTO `customer_service` (`id`, `user_id`, `subject`, `content`, `status`, `reply`, `reply_time`) VALUES
(1, 7, '鉴定进度咨询', '我的寄售单 XS20261126001 大概什么时候能出鉴定结论？', 1, '您好，签收后 3 个工作日内出具结论，可在「我的寄售」查看进度。', '2026-11-27 10:00:00'),
(2, 8, '在仓费用说明', '真品选择存档后，仓储费和养护费是怎么计算的？', 0, NULL, NULL);

-- 订单 / 明细 / 支付 / 结算
INSERT INTO `orders` (`id`, `order_no`, `user_id`, `total_amount`, `status`, `pay_time`, `finish_time`, `remark`) VALUES
(1, 'DD20260920001', 7, 9800.00, 2, '2026-09-20 10:30:00', '2026-09-24 15:00:00', '已完成'),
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

INSERT INTO `payment` (`id`, `order_id`, `pay_no`, `pay_method`, `amount`, `status`, `pay_time`) VALUES
(1, 1, 'PAY20260920001', 1, 9800.00, 1, '2026-09-20 10:29:30'),
(2, 2, 'PAY20260912002', 2, 45000.00, 1, '2026-09-12 20:09:10'),
(3, 3, 'PAY20260828003', 1, 26000.00, 1, '2026-08-28 09:14:20'),
(4, 4, 'PAY20260815004', 3, 15800.00, 1, '2026-08-15 19:39:50'),
(5, 5, 'PAY20261124005', 1, 96000.00, 1, '2026-11-24 21:04:10'),
(6, 6, 'PAY20261122006', 2, 16100.00, 1, '2026-11-22 12:29:40'),
(7, 7, 'PAY20261118007', 1, 36000.00, 1, '2026-11-18 09:59:30');

-- 结算：佣金 10%，amount 为卖家实收（成交价 × 90%）
INSERT INTO `settlement` (`id`, `settlement_no`, `consignment_id`, `order_id`, `seller_id`, `amount`, `commission`, `status`, `settle_time`, `remark`) VALUES
(1, 'JS20260928001', 16, 1, 6, 8820.00, 980.00, 1, '2026-09-28 10:00:00', '已完成结算，佣金 10%'),
(2, 'JS20260920002', 17, 2, 3, 40500.00, 4500.00, 1, '2026-09-20 10:00:00', '已完成结算，佣金 10%'),
(3, 'JS20260905003', 18, 3, 4, 23400.00, 2600.00, 1, '2026-09-05 10:00:00', '已完成结算，佣金 10%'),
(4, 'JS20260823004', 19, 4, 5, 14220.00, 1580.00, 1, '2026-08-23 10:00:00', '已完成结算，佣金 10%'),
(5, 'JS20261130005', 20, 5, 6, 12150.00, 1350.00, 0, NULL, '待结算，佣金 10%');

-- =====================================================================
-- ============================================================
-- 补充演示商品（纯增量；图片来自品牌官网商品卡图；品牌均在 brand 字典内）
-- 回滚：DELETE FROM product_image WHERE product_id BETWEEN 21 AND 32;
--       DELETE FROM product WHERE id BETWEEN 21 AND 32;
-- ============================================================
INSERT INTO `product` (`id`, `product_no`, `title`, `brand_id`, `category_id`, `consignment_id`, `price`, `original_price`, `stock`, `cover_url`, `description`, `condition_grade`, `defect_desc`, `status`, `publish_time`) VALUES
(21, 'P20261214001', '路易威登 Highline 老花手提包', 1, 1, NULL, 21800.00, 26800.00, 1, '/static/img/products/site-lv-01.jpg', 'Monogram 老花帆布配牛皮饰边，S-lock 锁扣，可手提可肩背。', '95新', '包角轻微磨损，五金完好', 1, '2026-12-14 10:00:00'),
(22, 'P20261214002', '路易威登 Highline 黑色皮革手提包', 1, 1, NULL, 23500.00, 28500.00, 1, '/static/img/products/site-lv-02.jpg', '黑色粒面牛皮，金色 S-lock 锁扣与链条装饰。', '98新', '无明显瑕疵，附件齐全', 1, '2026-12-14 10:05:00'),
(23, 'P20261214003', '香奈儿 Classic Flap 中号 黑金', 2, 1, NULL, 49800.00, 58000.00, 1, '/static/img/products/site-chanel-01.jpg', '黑色菱格纹小羊皮，金色双 C 扣与皮穿链条。', '95新', '链条轻微氧化，包型完好', 1, '2026-12-14 10:10:00'),
(24, 'P20261214004', '香奈儿 Classic Flap 中号 黑金', 2, 1, NULL, 39800.00, 58000.00, 1, '/static/img/products/site-chanel-01.jpg', '同款不同成色的独立孤品；黑色菱格纹小羊皮，金色双 C 扣。', '85新', '边角磨损明显，内里有使用痕迹', 1, '2026-12-14 10:15:00'),
(25, 'P20261214005', '香奈儿 CHANEL 25 大号手袋 黑', 2, 1, NULL, 46000.00, 54000.00, 1, '/static/img/products/site-chanel-02.jpg', '黑色菱格纹小牛皮，抽绳造型配皮穿链条与双 C 吊饰。', '98新', '无明显瑕疵', 1, '2026-12-14 10:20:00'),
(26, 'P20261214006', '爱马仕 Chaine d Ancre 棕色皮手提包', 3, 1, NULL, 32000.00, 38000.00, 1, '/static/img/products/site-hermes-01.jpg', '深棕色光滑小牛皮，锚链银色金属扣，弧形肩带。', '95新', '肩带轻微使用痕迹', 1, '2026-12-14 10:25:00'),
(27, 'P20261214007', '爱马仕 帆布拼皮水桶包 灰黑', 3, 2, NULL, 16800.00, 21000.00, 1, '/static/img/products/site-hermes-02.jpg', '灰色帆布配黑色小牛皮底，抽绳与挂锁细节。', '9成新', '帆布有轻微污渍，五金完好', 1, '2026-12-14 10:30:00'),
(28, 'P20261214008', '古驰 GG 印花双色真丝围巾', 4, 5, NULL, 3800.00, 4800.00, 1, '/static/img/products/site-gucci-01.jpg', '双色 GG 印花真丝，棕粉拼色，可做围巾或披肩。', '95新', '无明显瑕疵', 1, '2026-12-14 10:35:00'),
(29, 'P20261214009', '古驰 Gucci 字样金色项链', 4, 4, NULL, 3200.00, 4200.00, 1, '/static/img/products/site-gucci-02.jpg', '金色金属链配 Gucci 草写字样吊坠。', '9成新', '链扣有轻微划痕', 1, '2026-12-14 10:40:00'),
(30, 'P20261214010', '卡地亚 Juste un Clou 玫瑰金镶钻戒指', 7, 4, NULL, 18500.00, 23000.00, 1, '/static/img/products/site-cartier-01.jpg', '18K 玫瑰金钉子造型镶钻款，附证书。', '98新', '无明显瑕疵，附件齐全', 1, '2026-12-14 10:45:00'),
(31, 'P20261214011', '卡地亚 Juste un Clou 玫瑰金镶钻戒指', 7, 4, NULL, 15200.00, 23000.00, 1, '/static/img/products/site-cartier-02.jpg', '同款不同成色的独立孤品，18K 玫瑰金镶钻钉子戒指。', '85新', '表面有细密划痕，镶钻完好', 1, '2026-12-14 10:50:00'),
(32, 'P20261214012', '劳力士 Datejust 36 绿盘 白金钢', 8, 3, NULL, 78000.00, 92000.00, 1, '/static/img/products/site-rolex-01.jpg', '蚝式恒动日志型 36，绿色表盘，狗牙圈，五珠链。', '95新', '表带轻微划痕，走时正常', 1, '2026-12-14 10:55:00');

INSERT INTO `product_image` (`id`, `product_id`, `image_url`, `is_main`, `sort_no`) VALUES
(16, 21, '/static/img/products/site-lv-01.jpg', 1, 0),
(17, 22, '/static/img/products/site-lv-02.jpg', 1, 0),
(18, 23, '/static/img/products/site-chanel-01.jpg', 1, 0),
(19, 24, '/static/img/products/site-chanel-01.jpg', 1, 0),
(20, 25, '/static/img/products/site-chanel-02.jpg', 1, 0),
(21, 26, '/static/img/products/site-hermes-01.jpg', 1, 0),
(22, 27, '/static/img/products/site-hermes-02.jpg', 1, 0),
(23, 28, '/static/img/products/site-gucci-01.jpg', 1, 0),
(24, 29, '/static/img/products/site-gucci-02.jpg', 1, 0),
(25, 30, '/static/img/products/site-cartier-01.jpg', 1, 0),
(26, 31, '/static/img/products/site-cartier-02.jpg', 1, 0),
(27, 32, '/static/img/products/site-rolex-01.jpg', 1, 0);

-- 自检：重复执行后逐项核对行数（与 README 的数据口径一致）
-- =====================================================================
SELECT 'role' AS `表`, COUNT(*) AS `行数` FROM `role`
UNION ALL SELECT 'user', COUNT(*) FROM `user`
UNION ALL SELECT 'brand', COUNT(*) FROM `brand`
UNION ALL SELECT 'category', COUNT(*) FROM `category`
UNION ALL SELECT 'fee_rule', COUNT(*) FROM `fee_rule`
UNION ALL SELECT 'consignment_order', COUNT(*) FROM `consignment_order`
UNION ALL SELECT 'authentication', COUNT(*) FROM `authentication`
UNION ALL SELECT 'product', COUNT(*) FROM `product`
UNION ALL SELECT 'product_image', COUNT(*) FROM `product_image`
UNION ALL SELECT 'fee_bill', COUNT(*) FROM `fee_bill`
UNION ALL SELECT 'storage_record', COUNT(*) FROM `storage_record`
UNION ALL SELECT 'cart', COUNT(*) FROM `cart`
UNION ALL SELECT 'customer_service', COUNT(*) FROM `customer_service`
UNION ALL SELECT 'orders', COUNT(*) FROM `orders`
UNION ALL SELECT 'order_item', COUNT(*) FROM `order_item`
UNION ALL SELECT 'order_fee', COUNT(*) FROM `order_fee`
UNION ALL SELECT 'payment', COUNT(*) FROM `payment`
UNION ALL SELECT 'settlement', COUNT(*) FROM `settlement`;

SET FOREIGN_KEY_CHECKS = 1;
