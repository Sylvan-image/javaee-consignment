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

import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Service
public class ConsignmentOrderServiceImpl implements ConsignmentOrderService {

    private static final Map<Integer, Set<Integer>> ALLOWED_TRANSITIONS = Map.of(
            0, Set.of(1),
            1, Set.of(2),
            2, Set.of(3, 4),
            3, Set.of(),
            4, Set.of()
    );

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
    public void add(ConsignmentOrder order, User seller) {
        if (order.getItemName() == null || order.getItemName().isBlank()) {
            throw new IllegalArgumentException("物品名称不能为空");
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
    public void update(ConsignmentOrder order) {
        if (consignmentOrderMapper.update(order) == 0) {
            throw new IllegalArgumentException("寄售单不存在");
        }
    }

    @Override
    public void changeStatus(Long id, Integer targetStatus) {
        ConsignmentOrder order = consignmentOrderMapper.selectById(id);
        if (order == null) {
            throw new IllegalArgumentException("寄售单不存在");
        }
        Set<Integer> allowed = allowedNextStatuses(order.getStatus());
        if (targetStatus == null || !allowed.contains(targetStatus)) {
            throw new IllegalArgumentException("非法状态跳转");
        }
        LocalDateTime receiveTime = Integer.valueOf(1).equals(targetStatus) ? LocalDateTime.now() : null;
        if (consignmentOrderMapper.updateStatus(id, targetStatus, receiveTime) == 0) {
            throw new IllegalArgumentException("寄售单不存在");
        }
    }

    @Override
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
    public List<Brand> listBrands() {
        return brandService.listAll();
    }

    @Override
    public List<Category> listCategories() {
        return categoryMapper.selectAll();
    }

    private String generateOrderNo() {
        String timestamp = LocalDateTime.now().format(ORDER_NO_FORMATTER);
        return "XS" + timestamp + String.format("%02d", random.nextInt(100));
    }
}
