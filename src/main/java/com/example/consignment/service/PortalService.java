package com.example.consignment.service;

import com.example.consignment.entity.ConsignmentOrder;
import com.example.consignment.entity.User;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

/** 用户端前台 + 费用 + 交易链的业务入口。 */
public interface PortalService {

    List<Map<String, Object>> mall(Long brandId, Long categoryId, String keyword);

    Map<String, Object> product(Long id);

    List<Map<String, Object>> brands();

    List<Map<String, Object>> categories();

    void addToCart(Long userId, Long productId);

    List<Map<String, Object>> cart(Long userId);

    void removeCart(Long userId, Long productId);

    /** 购物车结算，返回订单 id；鉴定费必收，storage/care 由买家勾选后叠加。 */
    Long checkout(Long userId, String receiverAddress, String receiverPhone);

    /** 订单费用明细（小票留痕）。 */
    List<Map<String, Object>> orderFees(Long orderId);

    /** 管理员：全部普通账户 */
    List<Map<String, Object>> allUsers();

    /** 管理员：全部普通用户订单 */
    List<Map<String, Object>> allOrders();

    List<Map<String, Object>> orders(Long userId);

    Map<String, Object> order(Long orderId);

    List<Map<String, Object>> orderItems(Long orderId);

    /** 模拟支付：写支付流水、置商品售出、关在仓记录、生成结算单。 */
    void pay(Long orderId, Long userId);

    /** 下单后登记快递单号（仅订单本人可填）。 */
    /** 管理员发货：写入快递单号并把待发货订单推进到运输中。 */
    void adminShip(Long orderId, String trackingNo);

    /** 买家确认收货：仅订单本人在运输中(4)可推进到已签收(5)。 */
    void buyerReceive(Long orderId, Long userId);

    /** 鉴定结论出具后：记录结论、生成鉴定费账单、推进状态到 3/4。 */
    void onAuthenticated(Long consignmentId, Integer result);

    /** 真品二选一：1 存档在仓待售（生成商品 + 在仓记录 + 当月账单）；2 退回自售。 */
    void chooseStorage(Long consignmentId, Long userId, Integer choice);

    /** 管理员上架真品：必须指定封面图、挂牌价、成色与瑕疵，缺图一律拒绝。 */
    void publishByAdmin(Long consignmentId, String coverUrl, BigDecimal listPrice,
                        String conditionGrade, String defectDesc);

    /** 查询寄售单当前状态（供鉴定工单判断是否可上架）。 */
    Integer consignmentStatus(Long consignmentId);

    /** 寄售单详情（期望价 / 平台估价 / 状态等），供鉴定结论页展示。 */
    Map<String, Object> consignment(Long consignmentId);

    /** 该寄售单已上架生成的商品（含挂牌价、成色、瑕疵、封面图），供鉴定工单信息区展示。 */
    Map<String, Object> productByConsignment(Long consignmentId);

    /** 按月批量出账，返回新建账单数；同一单同一期不会重复生成。 */
    int generateMonthlyBills(String period);

    List<Map<String, Object>> bills(Long userId);

    List<Map<String, Object>> allBills();

    void payBill(Long billId, Long userId);

    /** 结算单列表：sellerId 为 null 查全部（管理员），否则只查该卖家。 */
    List<Map<String, Object>> settlements(Long sellerId);

    /** 管理员确认结算：待结算 → 已结算，并写入结算时间。 */
    void confirmSettlement(Long settlementId);

    List<Map<String, Object>> myConsignments(Long userId);

    void submitConsignment(ConsignmentOrder order, User seller);

    void submitTicket(Long userId, String subject, String content);

    List<Map<String, Object>> tickets(Long userId);

    List<Map<String, Object>> allTickets();

    void replyTicket(Long id, String reply);

    List<Map<String, Object>> feeRules();

    List<Map<String, Object>> activeStorage();
}
