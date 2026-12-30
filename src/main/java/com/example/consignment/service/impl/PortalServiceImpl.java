package com.example.consignment.service.impl;

import com.example.consignment.entity.ConsignmentOrder;
import com.example.consignment.entity.User;
import com.example.consignment.mapper.PortalMapper;
import com.example.consignment.service.ConsignmentOrderService;
import com.example.consignment.service.PortalService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.security.SecureRandom;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;

@Service
public class PortalServiceImpl implements PortalService {

    private static final BigDecimal DEFAULT_APPRAISAL = new BigDecimal("199.00");
    private static final BigDecimal DEFAULT_STORAGE = new BigDecimal("80.00");
    private static final BigDecimal DEFAULT_CARE = new BigDecimal("50.00");
    private static final BigDecimal COMMISSION_RATE = new BigDecimal("0.10");

    private final PortalMapper portalMapper;
    private final ConsignmentOrderService consignmentOrderService;
    private final SecureRandom random = new SecureRandom();

    @Autowired
    public PortalServiceImpl(PortalMapper portalMapper,
                             ConsignmentOrderService consignmentOrderService) {
        this.portalMapper = portalMapper;
        this.consignmentOrderService = consignmentOrderService;
    }

    // ---------------- 商品浏览 / 购物车 ----------------
    @Override
    public List<Map<String, Object>> mall(Long brandId, Long categoryId, String keyword) {
        return portalMapper.listOnSale(brandId, categoryId, keyword);
    }

    @Override
    public Map<String, Object> product(Long id) {
        return portalMapper.getProduct(id);
    }

    @Override
    public List<Map<String, Object>> brands() {
        return portalMapper.listBrands();
    }

    @Override
    public List<Map<String, Object>> categories() {
        return portalMapper.listCategories();
    }

    @Override
    @Transactional
    public void addToCart(Long userId, Long productId) {
        // 按唯一商品 ID（独立实物孤品）校验在售与库存，绝不按品牌/款式名称合并或累加数量
        Map<String, Object> product = portalMapper.getProduct(productId);
        if (product == null || intOf(product.get("status")) != 1 || intOf(product.get("stock")) < 1) {
            throw new IllegalArgumentException("该商品当前不可购买");
        }
        portalMapper.addCart(userId, productId);
    }

    @Override
    public List<Map<String, Object>> cart(Long userId) {
        return portalMapper.listCart(userId);
    }

    @Override
    @Transactional
    public void removeCart(Long userId, Long productId) {
        portalMapper.removeCart(userId, productId);
    }

    // ---------------- 下单 / 支付 / 结算 ----------------
    @Override
    @Transactional
    public Long checkout(Long userId, String receiverAddress, String receiverPhone) {
        if (receiverAddress == null || receiverAddress.trim().length() < 5) {
            throw new IllegalArgumentException("请填写完整的收货地址");
        }
        if (receiverPhone == null || !receiverPhone.matches("1[3-9]\\d{9}")) {
            throw new IllegalArgumentException("请填写正确的 11 位联系电话");
        }
        List<Map<String, Object>> items = portalMapper.listCart(userId);
        if (items.isEmpty()) {
            throw new IllegalArgumentException("购物车是空的");
        }
        BigDecimal total = BigDecimal.ZERO;
        for (Map<String, Object> item : items) {
            if (intOf(item.get("productStatus")) != 1) {
                throw new IllegalArgumentException("购物车中有商品已下架或已售出，请移除后再结算");
            }
            // 孤品兜底：每个独立商品 ID 只允许 1 件，杜绝历史脏数量进入订单明细
            if (intOf(item.get("quantity")) != 1) {
                throw new IllegalArgumentException("每件商品都是独立孤品，只能购买 1 件，请先移除异常商品后重试");
            }
            total = total.add(dec(item.get("subtotal")));
        }
        // 买家仅支付商品金额：鉴定费/仓储费/养护费均为卖家寄售侧成本，不进入买家订单
        String orderNo = "DD" + System.currentTimeMillis() + twoDigits();
        portalMapper.insertOrder(userId, orderNo, total, "用户端购物车结算（商品金额，包邮）",
                receiverAddress.trim(), receiverPhone.trim());
        Long orderId = portalMapper.selectOrderId(orderNo);
        if (orderId == null) {
            throw new IllegalStateException("订单创建失败");
        }
        for (Map<String, Object> item : items) {
            portalMapper.insertOrderItem(orderId, lng(item.get("productId")),
                    str(item.get("title")), dec(item.get("price")), intOf(item.get("quantity")));
        }
        portalMapper.insertPayment(orderId, "PAY" + System.currentTimeMillis() + twoDigits(), total, 1);
        portalMapper.clearCart(userId);
        return orderId;
    }

    @Override
    public List<Map<String, Object>> orderFees(Long orderId) {
        return portalMapper.listOrderFees(orderId);
    }

    @Override
    public List<Map<String, Object>> allUsers() {
        return portalMapper.listAllUsers();
    }

    @Override
    public List<Map<String, Object>> allOrders() {
        return portalMapper.listAllOrders();
    }

    @Override
    public List<Map<String, Object>> orders(Long userId) {
        return portalMapper.listOrders(userId);
    }

    @Override
    public Map<String, Object> order(Long orderId) {
        return portalMapper.getOrder(orderId);
    }

    @Override
    public List<Map<String, Object>> orderItems(Long orderId) {
        return portalMapper.listOrderItems(orderId);
    }

    @Override
    @Transactional
    public void adminShip(Long orderId, String trackingNo) {
        String no = trackingNo == null ? "" : trackingNo.trim();
        if (no.isEmpty() || no.length() > 64) {
            throw new IllegalArgumentException("请填写 1–64 位的快递单号");
        }
        if (portalMapper.adminShip(orderId, no) == 0) {
            throw new IllegalArgumentException("订单不存在或不是待发货状态，无法发货");
        }
    }

    @Override
    @Transactional
    public void buyerReceive(Long orderId, Long userId) {
        Map<String, Object> order = portalMapper.getOrder(orderId);
        if (order == null || !Objects.equals(lng(order.get("userId")), userId)) {
            throw new IllegalArgumentException("订单不存在或无权确认收货");
        }
        if (intOf(order.get("status")) != 4) {
            throw new IllegalArgumentException("只有运输中的订单可以确认收货");
        }
        if (portalMapper.adminReceive(orderId) == 0) {
            throw new IllegalArgumentException("订单状态已被改变，请刷新后重试");
        }
    }

    @Override
    @Transactional
    public void pay(Long orderId, Long userId) {
        Map<String, Object> order = portalMapper.getOrder(orderId);
        if (order == null || !Objects.equals(lng(order.get("userId")), userId)) {
            throw new IllegalArgumentException("订单不存在或无权操作");
        }
        if (intOf(order.get("status")) != 0) {
            throw new IllegalArgumentException("该订单不是待支付状态");
        }
        if (portalMapper.updateOrderPaid(orderId) == 0) {
            throw new IllegalStateException("订单状态已被改变，请刷新后重试");
        }
        portalMapper.updatePaymentPaid(orderId);
        for (Map<String, Object> item : portalMapper.listOrderItems(orderId)) {
            Long productId = lng(item.get("productId"));
            // 只按唯一商品 ID 核销该实体；受影响行数为 0 说明已被别的订单买走，
            // 抛异常让 @Transactional 回滚整个支付（订单状态、支付流水、结算单）
            if (portalMapper.updateProductSold(productId) == 0) {
                throw new IllegalStateException("商品「" + str(item.get("title"))
                        + "」已被其他订单购得，支付未完成，请刷新后重试");
            }
            Map<String, Object> product = portalMapper.getProduct(productId);
            Long consignmentId = product == null ? null : lng(product.get("consignmentId"));
            if (consignmentId == null) {
                continue; // 自营商品无需给卖家结算
            }
            BigDecimal price = dec(item.get("price"));
            if (portalMapper.updateConsignmentSold(consignmentId, price) == 0) {
                continue; // 非在仓状态，避免重复结算
            }
            portalMapper.closeStorage(consignmentId);
            Map<String, Object> cons = portalMapper.getConsignment(consignmentId);
            Long sellerId = cons == null ? null : lng(cons.get("sellerId"));
            if (sellerId == null) {
                continue;
            }
            BigDecimal commission = price.multiply(COMMISSION_RATE).setScale(2, RoundingMode.HALF_UP);
            BigDecimal amount = price.subtract(commission).setScale(2, RoundingMode.HALF_UP);
            portalMapper.insertSettlement("JS" + System.currentTimeMillis() + twoDigits(),
                    consignmentId, orderId, sellerId, amount, commission, "售出结算，平台佣金 10%");
        }
    }

    // ---------------- 鉴定结论 / 费用 ----------------
    @Override
    @Transactional
    public void onAuthenticated(Long consignmentId, Integer result) {
        Map<String, Object> cons = portalMapper.getConsignment(consignmentId);
        if (cons == null) {
            throw new IllegalArgumentException("寄售单不存在");
        }
        Long sellerId = lng(cons.get("sellerId"));
        portalMapper.setAuthResult(consignmentId, result);
        String billNo = "FB" + pad6(consignmentId) + "01";
        createBillIfAbsent(billNo, consignmentId, sellerId, 1,
                fee("APPRAISAL", DEFAULT_APPRAISAL), "ONCE",
                "鉴定费（" + (Integer.valueOf(1).equals(result) ? "真品" : "假货") + "）");
        // 状态推进放在最后：乐观更新失败会回滚上面的账单写入
        consignmentOrderService.applyAuthResult(consignmentId, result);
    }

    @Override
    @Transactional
    public void chooseStorage(Long consignmentId, Long userId, Integer choice) {
        Map<String, Object> cons = portalMapper.getConsignment(consignmentId);
        if (cons == null || !Objects.equals(lng(cons.get("sellerId")), userId)) {
            throw new IllegalArgumentException("无权操作该寄售单");
        }
        if (intOf(cons.get("status")) != 3) {
            throw new IllegalArgumentException("只有「真品·待选择」的寄售单可以选择去向");
        }
        Long sellerId = lng(cons.get("sellerId"));
        if (Integer.valueOf(1).equals(choice)) {
            // 卖家同意上架：状态 3→5「存档在仓待售」+ 开始计费；商品由管理员从鉴定工单一键生成
            if (portalMapper.changeConsignmentStatus(consignmentId, 3, 5) == 0) {
                throw new IllegalStateException("状态已被其他操作改变，请刷新后重试");
            }
            portalMapper.setStorageChoice(consignmentId, 1);
            chargeStorageAndCare(consignmentId, sellerId);
        } else if (Integer.valueOf(2).equals(choice)) {
            // 卖家选择退回：状态 3→6；商品未上架、未入仓，不产生仓储滞留费与养护费，卖家只承担鉴定费
            if (portalMapper.changeConsignmentStatus(consignmentId, 3, 6) == 0) {
                throw new IllegalStateException("状态已被其他操作改变，请刷新后重试");
            }
            portalMapper.setStorageChoice(consignmentId, 2);
        } else {
            throw new IllegalArgumentException("请选择上架或退回");
        }
    }

    @Override
    @Transactional
    public void publishByAdmin(Long consignmentId, String coverUrl, BigDecimal listPrice,
                               String conditionGrade, String defectDesc) {
        Map<String, Object> cons = portalMapper.getConsignment(consignmentId);
        if (cons == null) {
            throw new IllegalArgumentException("寄售单不存在");
        }
        if (intOf(cons.get("status")) != 5) {
            throw new IllegalArgumentException("只有卖家已同意上架（存档在仓）的真品寄售单才能从鉴定工单上架");
        }
        if (!Integer.valueOf(1).equals(intOf(cons.get("authResult")))) {
            throw new IllegalArgumentException("只有鉴定为真的寄售单可以上架");
        }
        if (portalMapper.selectProductIdByConsignment(consignmentId) != null) {
            throw new IllegalStateException("该寄售单已生成商品，请勿重复上架");
        }
        // 铁律：没有选封面图就不允许上架，杜绝「钻戒配包图」这类图文不符
        String image = coverUrl == null ? "" : coverUrl.trim();
        if (!image.startsWith("/static/img/products/") || image.contains("..")) {
            throw new IllegalArgumentException("请先从图片库选择一张封面图后再上架");
        }
        String grade = conditionGrade == null ? "" : conditionGrade.trim();
        String defect = defectDesc == null ? "" : defectDesc.trim();
        if (grade.isEmpty() || defect.isEmpty()) {
            throw new IllegalArgumentException("请填写成色等级与瑕疵描述后再上架");
        }
        BigDecimal price = listPrice != null ? listPrice : dec(cons.get("expectedPrice"));
        if (price == null || price.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("挂牌价必须大于 0");
        }
        String productNo = "P" + System.currentTimeMillis() + twoDigits();
        portalMapper.insertProductFromConsignment(consignmentId, productNo, price, image, grade, defect);
        Long productId = portalMapper.selectProductIdByNo(productNo);
        if (productId != null) {
            portalMapper.bindStorageProduct(consignmentId, productId);
            portalMapper.insertProductImage(productId, image);
        }
    }

    /** 卖家选择上架/退回后开始计费：在仓记录 + 当月账单，全部记在卖家头上；不生成商品。 */
    private void chargeStorageAndCare(Long consignmentId, Long sellerId) {
        String period = currentPeriod();
        BigDecimal storageFee = fee("STORAGE", DEFAULT_STORAGE);
        BigDecimal careFee = fee("CARE", DEFAULT_CARE);
        portalMapper.insertStorage(consignmentId, null, storageFee, careFee, period);
        createBillIfAbsent("FB" + pad6(consignmentId) + "02" + period, consignmentId, sellerId,
                2, storageFee, period, period + " 仓储滞留费");
        createBillIfAbsent("FB" + pad6(consignmentId) + "03" + period, consignmentId, sellerId,
                3, careFee, period, period + " 养护费");
    }

    @Override
    public Integer consignmentStatus(Long consignmentId) {
        Map<String, Object> cons = portalMapper.getConsignment(consignmentId);
        return cons == null ? null : intOf(cons.get("status"));
    }

    @Override
    public Map<String, Object> consignment(Long consignmentId) {
        return portalMapper.getConsignment(consignmentId);
    }

    @Override
    public Map<String, Object> productByConsignment(Long consignmentId) {
        return consignmentId == null ? null : portalMapper.productByConsignment(consignmentId);
    }

    @Override
    public List<Map<String, Object>> settlements(Long sellerId) {
        return portalMapper.listSettlements(sellerId);
    }

    @Override
    @Transactional
    public void confirmSettlement(Long settlementId) {
        if (portalMapper.confirmSettlement(settlementId) == 0) {
            throw new IllegalArgumentException("结算单不存在或已结算");
        }
    }

    @Override
    @Transactional
    public int generateMonthlyBills(String period) {
        String p = (period == null || period.isBlank()) ? currentPeriod() : period.trim();
        int created = 0;
        for (Map<String, Object> sr : portalMapper.listActiveStorage()) {
            String last = str(sr.get("lastBilledPeriod"));
            if (last != null && last.compareTo(p) >= 0) {
                continue;
            }
            Long consignmentId = lng(sr.get("consignmentId"));
            Long sellerId = lng(sr.get("sellerId"));
            BigDecimal storageFee = dec(sr.get("storageFee"));
            BigDecimal careFee = dec(sr.get("careFee"));
            created += createBillIfAbsent("FB" + pad6(consignmentId) + "02" + p, consignmentId, sellerId,
                    2, storageFee, p, p + " 仓储滞留费");
            created += createBillIfAbsent("FB" + pad6(consignmentId) + "03" + p, consignmentId, sellerId,
                    3, careFee, p, p + " 养护费");
            portalMapper.updateStorageBilled(lng(sr.get("id")), p);
        }
        return created;
    }

    @Override
    public List<Map<String, Object>> bills(Long userId) {
        return portalMapper.listBills(userId);
    }

    @Override
    public List<Map<String, Object>> allBills() {
        return portalMapper.listAllBills();
    }

    @Override
    @Transactional
    public void payBill(Long billId, Long userId) {
        Map<String, Object> bill = portalMapper.getBill(billId);
        if (bill == null || !Objects.equals(lng(bill.get("sellerId")), userId)) {
            throw new IllegalArgumentException("账单不存在或无权支付");
        }
        if (intOf(bill.get("status")) != 0) {
            throw new IllegalArgumentException("该账单已支付");
        }
        if (portalMapper.payBill(billId) == 0) {
            throw new IllegalStateException("账单状态已被改变，请刷新后重试");
        }
    }

    // ---------------- 我的寄售 / 客服 ----------------
    @Override
    public List<Map<String, Object>> myConsignments(Long userId) {
        return portalMapper.listMyConsignments(userId);
    }

    @Override
    @Transactional
    public void submitConsignment(ConsignmentOrder order, User seller) {
        consignmentOrderService.add(order, seller);
    }

    @Override
    @Transactional
    public void submitTicket(Long userId, String subject, String content) {
        if (subject == null || subject.isBlank() || content == null || content.isBlank()) {
            throw new IllegalArgumentException("请填写主题与问题描述");
        }
        portalMapper.insertTicket(userId, subject.trim(), content.trim());
    }

    @Override
    public List<Map<String, Object>> tickets(Long userId) {
        return portalMapper.listTickets(userId);
    }

    @Override
    public List<Map<String, Object>> allTickets() {
        return portalMapper.listAllTickets();
    }

    @Override
    @Transactional
    public void replyTicket(Long id, String reply) {
        if (reply == null || reply.isBlank()) {
            throw new IllegalArgumentException("回复内容不能为空");
        }
        portalMapper.replyTicket(id, reply.trim());
    }

    @Override
    public List<Map<String, Object>> feeRules() {
        return portalMapper.listFeeRules();
    }

    @Override
    public List<Map<String, Object>> activeStorage() {
        return portalMapper.listActiveStorage();
    }

    // ---------------- helpers ----------------
    private void addFeeLine(List<Map<String, Object>> lines, String code, String fallbackName,
                            BigDecimal fallbackAmount) {
        Map<String, Object> line = new LinkedHashMap<>();
        line.put("feeCode", code);
        line.put("feeName", feeName(code, fallbackName));
        line.put("amount", fee(code, fallbackAmount));
        lines.add(line);
    }

    private String feeName(String code, String fallback) {
        for (Map<String, Object> rule : portalMapper.listFeeRules()) {
            if (code.equals(str(rule.get("feeCode")))) {
                Object value = rule.get("feeName");
                return value == null ? fallback : str(value);
            }
        }
        return fallback;
    }

    private int createBillIfAbsent(String billNo, Long consignmentId, Long sellerId, int feeType,
                                   BigDecimal amount, String period, String remark) {
        if (portalMapper.countBill(billNo) > 0) {
            return 0;
        }
        return portalMapper.insertFeeBill(billNo, consignmentId, sellerId, feeType, amount, period, remark);
    }

    private BigDecimal fee(String code, BigDecimal fallback) {
        for (Map<String, Object> rule : portalMapper.listFeeRules()) {
            if (code.equals(str(rule.get("feeCode")))) {
                Object value = rule.get("amount");
                return value == null ? fallback : dec(value);
            }
        }
        return fallback;
    }

    private String currentPeriod() {
        return LocalDate.now().format(DateTimeFormatter.ofPattern("yyyy-MM"));
    }

    private String twoDigits() {
        return String.format("%02d", random.nextInt(100));
    }

    private String pad6(Long id) {
        return String.format("%06d", id == null ? 0L : id);
    }

    private static Long lng(Object value) {
        return value == null ? null : ((Number) value).longValue();
    }

    private static int intOf(Object value) {
        return value == null ? -1 : ((Number) value).intValue();
    }

    private static BigDecimal dec(Object value) {
        if (value == null) {
            return BigDecimal.ZERO;
        }
        if (value instanceof BigDecimal) {
            return (BigDecimal) value;
        }
        return new BigDecimal(String.valueOf(value));
    }

    private static String str(Object value) {
        return value == null ? null : String.valueOf(value);
    }
}
