package com.example.consignment.service;

import com.example.consignment.entity.Authentication;
import com.example.consignment.entity.ConsignmentOrder;
import com.example.consignment.entity.User;
import com.github.pagehelper.PageInfo;

import java.util.List;

public interface AuthenticationService {

    PageInfo<Authentication> listPage(int pageNum, int pageSize);

    Authentication getById(Long id);

    /** 工作台唯一入口：按寄售单取鉴定记录，没有则返回只带 consignmentId 的空记录。 */
    Authentication getOrInitByConsignmentId(Long consignmentId);

    void add(Authentication authentication);

    void update(Authentication authentication);

    void delete(Long id);

    List<ConsignmentOrder> listConsignments();

    List<User> listAuthenticators();
}
