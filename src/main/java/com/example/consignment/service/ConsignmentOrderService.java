package com.example.consignment.service;

import com.example.consignment.entity.ConsignmentOrder;
import com.example.consignment.entity.ConsignmentQuery;
import com.example.consignment.entity.User;
import com.github.pagehelper.PageInfo;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import java.util.Set;

public interface ConsignmentOrderService {

    PageInfo<ConsignmentOrder> listPage(ConsignmentQuery query, int pageNum, int pageSize);

    ConsignmentOrder getById(Long id);

    void add(ConsignmentOrder order, User seller);

    void update(ConsignmentOrder order);

    /**
     * 手动流转（收件 / 送鉴定 / 取消 / 撤仓）。鉴定结论不允许从这里直接写入。
     */
    void changeStatus(Long id, Integer targetStatus);

    /**
     * 仅由鉴定服务调用：2 → 3（真品待选择）或 2 → 4（假货待退回）。
     */
    void applyAuthResult(Long id, Integer result);

    void delete(Long id);

    /** 管理员登记退回寄件单号，供卖家查看物流。 */
    void setReturnTracking(Long id, String trackingNo);

    /** 第一级：鉴定师给出平台估价，状态置 0 待审核。 */
    void submitAppraisal(Long consignmentId, BigDecimal price, Long authenticatorId);

    /** 管理员直接设定/修改平台估价（鉴定中心通信后由管理员选鉴定师并录入价格），即时通过、卖家可见。 */
    void adminSetAppraisal(Long consignmentId, BigDecimal price, Long authenticatorId);

    /** 第二级：管理员审核估价，1 通过后卖家可见，2 驳回可重新给价。 */
    void reviewAppraisal(Long consignmentId, Integer status);

    /** 鉴定工单列表用：已有估价的寄售单及其审核状态。 */
    List<Map<String, Object>> listAppraisals();

    Set<Integer> allowedNextStatuses(Integer currentStatus);

    List<com.example.consignment.entity.Brand> listBrands();

    List<com.example.consignment.entity.Category> listCategories();
}
