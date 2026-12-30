package com.example.consignment.service.impl;

import com.example.consignment.entity.Brand;
import com.example.consignment.entity.Category;
import com.example.consignment.entity.ConsignmentOrder;
import com.example.consignment.entity.ConsignmentQuery;
import com.example.consignment.entity.User;
import com.example.consignment.mapper.CategoryMapper;
import com.example.consignment.mapper.ConsignmentOrderMapper;
import com.example.consignment.service.BrandService;
import com.example.consignment.service.ConsignmentOrderService;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Service
public class ConsignmentOrderServiceImpl implements ConsignmentOrderService {

    /** 完整状态机：鉴定结论之后仍有「存档在仓 / 退回自售 / 售出」分支，不再是终态。 */
    private static final Map<Integer, Set<Integer>> ALLOWED_TRANSITIONS = Map.of(
            0, Set.of(1, 8),
            1, Set.of(2, 8),
            2, Set.of(3, 4),
            3, Set.of(5, 6),
            4, Set.of(6),
            5, Set.of(7, 6),
            6, Set.of(),
            7, Set.of(),
            8, Set.of()
    );

    /** 后台可手动触发的流转；2 → 3/4 必须由鉴定工单出具结论。 */
    private static final Set<Integer> MANUAL_TARGETS = Set.of(1, 2, 6, 8);

    private static final DateTimeFormatter ORDER_NO_FORMATTER = DateTimeFormatter.ofPattern("yyyyMMddHHmmssSSS");

    private final ConsignmentOrderMapper consignmentOrderMapper;
    private final BrandService brandService;
    private final CategoryMapper categoryMapper;
    private final SecureRandom random = new SecureRandom();

    @Autowired
    public ConsignmentOrderServiceImpl(ConsignmentOrderMapper consignmentOrderMapper,
                                       BrandService brandService,
                                       CategoryMapper categoryMapper) {
        this.consignmentOrderMapper = consignmentOrderMapper;
        this.brandService = brandService;
        this.categoryMapper = categoryMapper;
    }

    @Override
    public PageInfo<ConsignmentOrder> listPage(ConsignmentQuery query, int pageNum, int pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        return new PageInfo<>(consignmentOrderMapper.selectByCondition(query));
    }

    @Override
    public ConsignmentOrder getById(Long id) {
        return consignmentOrderMapper.selectById(id);
    }

    @Override
    @Transactional
    public void add(ConsignmentOrder order, User seller) {
        if (order.getItemName() == null || order.getItemName().isBlank()) {
            throw new IllegalArgumentException("物品名称不能为空");
        }
        if (order.getPickupAddress() == null || order.getPickupAddress().isBlank()) {
            throw new IllegalArgumentException("请填写上门取件地址");
        }
        if (order.getPickupTime() == null || order.getPickupTime().isBlank()) {
            throw new IllegalArgumentException("请填写预约上门时间");
        }
        if (seller == null) {
            throw new IllegalArgumentException("请先登录");
        }
        order.setOrderNo(generateOrderNo());
        order.setSellerId(seller.getId());
        order.setStatus(0);
        order.setIsDeleted(0);
        if (order.getExpectedPrice() == null) {
            order.setExpectedPrice(java.math.BigDecimal.ZERO);
        }
        consignmentOrderMapper.insert(order);
    }

    @Override
    @Transactional
    public void update(ConsignmentOrder order) {
        if (consignmentOrderMapper.update(order) == 0) {
            throw new IllegalArgumentException("寄售单不存在");
        }
    }

    @Override
    @Transactional
    public void changeStatus(Long id, Integer targetStatus) {
        if (targetStatus == null || !MANUAL_TARGETS.contains(targetStatus)) {
            throw new IllegalArgumentException("该流转不允许手动操作，鉴定结论请通过鉴定工单出具");
        }
        ConsignmentOrder order = consignmentOrderMapper.selectById(id);
        if (order == null) {
            throw new IllegalArgumentException("寄售单不存在");
        }
        if (!allowedNextStatuses(order.getStatus()).contains(targetStatus)) {
            throw new IllegalArgumentException("非法状态跳转");
        }
        LocalDateTime receiveTime = Integer.valueOf(1).equals(targetStatus) ? LocalDateTime.now() : null;
        if (consignmentOrderMapper.updateStatus(id, targetStatus, receiveTime, order.getStatus()) == 0) {
            throw new IllegalStateException("状态已被其他操作改变，请刷新后重试");
        }
    }

    @Override
    @Transactional
    public void applyAuthResult(Long id, Integer result) {
        if (!Integer.valueOf(1).equals(result) && !Integer.valueOf(2).equals(result)) {
            return;
        }
        ConsignmentOrder order = consignmentOrderMapper.selectById(id);
        if (order == null || !Integer.valueOf(2).equals(order.getStatus())) {
            return;
        }
        int target = Integer.valueOf(1).equals(result) ? 3 : 4;
        if (consignmentOrderMapper.updateStatus(id, target, null, 2) == 0) {
            throw new IllegalStateException("状态已被其他操作改变，请刷新后重试");
        }
    }

    @Override
    @Transactional
    public void delete(Long id) {
        if (consignmentOrderMapper.logicalDelete(id) == 0) {
            throw new IllegalArgumentException("寄售单不存在");
        }
    }

    @Override
    public Set<Integer> allowedNextStatuses(Integer currentStatus) {
        return ALLOWED_TRANSITIONS.getOrDefault(currentStatus, Set.of());
    }

    @Override
    @Transactional
    public void setReturnTracking(Long id, String trackingNo) {
        String no = trackingNo == null ? "" : trackingNo.trim();
        if (no.isEmpty() || no.length() > 64) {
            throw new IllegalArgumentException("请填写 1–64 位的回寄单号");
        }
        if (consignmentOrderMapper.setReturnTracking(id, no) == 0) {
            throw new IllegalArgumentException("寄售单不存在或不是待退回状态，无法登记回寄");
        }
    }

    @Override
    @Transactional
    public void submitAppraisal(Long consignmentId, BigDecimal price, Long authenticatorId) {
        if (price == null || price.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("平台估价必须大于 0");
        }
        if (consignmentOrderMapper.setAppraisal(consignmentId, price, authenticatorId) == 0) {
            throw new IllegalArgumentException("仅鉴定为真品且已出具最终结论的寄售单可给出平台估价，或估价已通过审核不可修改");
        }
    }

    @Override
    @Transactional
    public void adminSetAppraisal(Long consignmentId, BigDecimal price, Long authenticatorId) {
        if (price == null || price.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("平台估价必须大于 0");
        }
        if (authenticatorId == null) {
            throw new IllegalArgumentException("请选择鉴定师");
        }
        if (consignmentOrderMapper.adminSetAppraisal(consignmentId, price, authenticatorId) == 0) {
            throw new IllegalArgumentException("仅鉴定为真品且已出具最终结论的寄售单可设定平台估价（假货单只产生鉴定费）");
        }
    }

    @Override
    @Transactional
    public void reviewAppraisal(Long consignmentId, Integer status) {
        if (!Integer.valueOf(1).equals(status) && !Integer.valueOf(2).equals(status)) {
            throw new IllegalArgumentException("审核结果只能是 1 通过或 2 驳回");
        }
        if (consignmentOrderMapper.reviewAppraisal(consignmentId, status) == 0) {
            throw new IllegalArgumentException("没有待审核的平台估价");
        }
    }

    @Override
    public List<Map<String, Object>> listAppraisals() {
        return consignmentOrderMapper.listAppraisals();
    }

    @Override
    public List<Brand> listBrands() {
        return brandService.listAll();
    }

    @Override
    public List<Category> listCategories() {
        return categoryMapper.selectAll();
    }

    private String generateOrderNo() {
        return "XS" + LocalDateTime.now().format(ORDER_NO_FORMATTER)
                + String.format("%02d", random.nextInt(100));
    }
}
