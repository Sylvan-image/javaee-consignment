package com.example.consignment.service;

import com.example.consignment.entity.ConsignmentOrder;
import com.example.consignment.entity.ConsignmentQuery;
import com.example.consignment.entity.User;
import com.github.pagehelper.PageInfo;

import java.util.List;
import java.util.Set;

public interface ConsignmentOrderService {

    PageInfo<ConsignmentOrder> listPage(ConsignmentQuery query, int pageNum, int pageSize);

    ConsignmentOrder getById(Long id);

    void add(ConsignmentOrder order, User seller);

    void update(ConsignmentOrder order);

    void changeStatus(Long id, Integer targetStatus);

    void delete(Long id);

    Set<Integer> allowedNextStatuses(Integer currentStatus);

    List<com.example.consignment.entity.Brand> listBrands();

    List<com.example.consignment.entity.Category> listCategories();
}
