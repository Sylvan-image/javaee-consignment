package com.example.consignment.mapper;

import org.apache.ibatis.annotations.Param;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

/**
 * 用户端前台、费用、仓储、交易链的统一数据访问层。
 * 统一以 Map 返回，列名在 XML 中显式起驼峰别名，避免 mapUnderscoreToCamelCase 带来的歧义。
 */
public interface PortalMapper {

    // ---------- 商品浏览 / 购物车 ----------
    List<Map<String, Object>> listOnSale(@Param("brandId") Long brandId,
                                         @Param("categoryId") Long categoryId,
                                         @Param("keyword") String keyword);

    Map<String, Object> getProduct(@Param("id") Long id);

    List<Map<String, Object>> listCart(@Param("userId") Long userId);

    int addCart(@Param("userId") Long userId, @Param("productId") Long productId);

    int removeCart(@Param("userId") Long userId, @Param("productId") Long productId);

    int clearCart(@Param("userId") Long userId);

    // ---------- 下单 / 支付 / 结算 ----------
    int insertOrder(@Param("userId") Long userId, @Param("orderNo") String orderNo,
                    @Param("total") BigDecimal total, @Param("remark") String remark,
                    @Param("receiverAddress") String receiverAddress,
                    @Param("receiverPhone") String receiverPhone);

    Long selectOrderId(@Param("orderNo") String orderNo);

    Map<String, Object> getOrder(@Param("id") Long id);

    int insertOrderItem(@Param("orderId") Long orderId, @Param("productId") Long productId,
                        @Param("title") String title, @Param("price") BigDecimal price,
                        @Param("qty") int qty);

    int insertPayment(@Param("orderId") Long orderId, @Param("payNo") String payNo,
                      @Param("amount") BigDecimal amount, @Param("method") int method);

    int updateOrderPaid(@Param("orderId") Long orderId);

    int updatePaymentPaid(@Param("orderId") Long orderId);

    int updateProductSold(@Param("productId") Long productId);

    int updateConsignmentSold(@Param("consignmentId") Long consignmentId,
                              @Param("price") BigDecimal price);

    int closeStorage(@Param("consignmentId") Long consignmentId);

    int insertSettlement(@Param("settlementNo") String settlementNo,
                         @Param("consignmentId") Long consignmentId,
                         @Param("orderId") Long orderId, @Param("sellerId") Long sellerId,
                         @Param("amount") BigDecimal amount,
                         @Param("commission") BigDecimal commission,
                         @Param("remark") String remark);

    List<Map<String, Object>> listOrders(@Param("userId") Long userId);

    int adminShip(@Param("id") Long id, @Param("trackingNo") String trackingNo);

    int adminReceive(@Param("id") Long id);

    List<Map<String, Object>> listOrderItems(@Param("orderId") Long orderId);

    int insertOrderFee(@Param("orderId") Long orderId, @Param("feeCode") String feeCode,
                       @Param("feeName") String feeName, @Param("amount") BigDecimal amount);

    List<Map<String, Object>> listOrderFees(@Param("orderId") Long orderId);

    List<Map<String, Object>> listAllUsers();

    List<Map<String, Object>> listAllOrders();

    // ---------- 费用规则 / 账单 ----------
    List<Map<String, Object>> listFeeRules();

    int countBill(@Param("billNo") String billNo);

    int insertFeeBill(@Param("billNo") String billNo, @Param("consignmentId") Long consignmentId,
                      @Param("sellerId") Long sellerId, @Param("feeType") int feeType,
                      @Param("amount") BigDecimal amount, @Param("period") String period,
                      @Param("remark") String remark);

    List<Map<String, Object>> listBills(@Param("userId") Long userId);

    List<Map<String, Object>> listAllBills();

    Map<String, Object> getBill(@Param("id") Long id);

    int payBill(@Param("id") Long id);

    int voidBillsByConsignment(@Param("consignmentId") Long consignmentId);

    // ---------- 仓储 / 月结 ----------
    int insertStorage(@Param("consignmentId") Long consignmentId, @Param("productId") Long productId,
                      @Param("storageFee") BigDecimal storageFee,
                      @Param("careFee") BigDecimal careFee, @Param("period") String period);

    Map<String, Object> getStorage(@Param("consignmentId") Long consignmentId);

    /** 管理员上架后把商品 ID 回填到在仓记录。 */
    int bindStorageProduct(@Param("consignmentId") Long consignmentId, @Param("productId") Long productId);

    List<Map<String, Object>> listActiveStorage();

    int updateStorageBilled(@Param("id") Long id, @Param("period") String period);

    // ---------- 真品存档：由寄售单生成商品 ----------
    int insertProductFromConsignment(@Param("consignmentId") Long consignmentId,
                                     @Param("productNo") String productNo,
                                     @Param("price") BigDecimal price,
                                     @Param("coverUrl") String coverUrl,
                                     @Param("conditionGrade") String conditionGrade,
                                     @Param("defectDesc") String defectDesc);

    Long selectProductIdByNo(@Param("productNo") String productNo);

    Long selectProductIdByConsignment(@Param("consignmentId") Long consignmentId);

    // ---------- 寄售单（归属校验 / 状态流转） ----------
    List<Map<String, Object>> listMyConsignments(@Param("sellerId") Long sellerId);

    Map<String, Object> getConsignment(@Param("id") Long id);

    Map<String, Object> productByConsignment(@Param("consignmentId") Long consignmentId);

    int setAuthResult(@Param("id") Long id, @Param("result") int result);

    int changeConsignmentStatus(@Param("id") Long id,
                                @Param("from") int from, @Param("to") int to);

    int setStorageChoice(@Param("id") Long id, @Param("choice") int choice);

    int resetConsignmentAfterAuthDelete(@Param("consignmentId") Long consignmentId);

    int countFinalAuth(@Param("consignmentId") Long consignmentId);

    // ---------- 人工客服工单 ----------
    int insertTicket(@Param("userId") Long userId, @Param("subject") String subject,
                     @Param("content") String content);

    List<Map<String, Object>> listTickets(@Param("userId") Long userId);

    List<Map<String, Object>> listAllTickets();

    int replyTicket(@Param("id") Long id, @Param("reply") String reply);

    // ---------- 个人资料 ----------
    Map<String, Object> getUserById(@Param("id") Long id);

    int updateProfile(@Param("id") Long id, @Param("phone") String phone,
                      @Param("realName") String realName, @Param("avatar") String avatar);

    int updatePassword(@Param("id") Long id, @Param("password") String password);

    // ---------- 商品图集 ----------
    int insertProductImage(@Param("productId") Long productId, @Param("imageUrl") String imageUrl);

    // ---------- 结算单 ----------
    /** sellerId 为 null 时查全部（管理员），否则只查该卖家。 */
    List<Map<String, Object>> listSettlements(@Param("sellerId") Long sellerId);

    int confirmSettlement(@Param("id") Long id);

    // ---------- 字典 ----------
    List<Map<String, Object>> listBrands();

    List<Map<String, Object>> listCategories();
}
