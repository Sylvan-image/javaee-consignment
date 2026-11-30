package com.example.consignment.service;

import com.example.consignment.entity.Authentication;
import com.example.consignment.entity.ConsignmentOrder;
import com.example.consignment.entity.User;
import com.github.pagehelper.PageInfo;

import java.util.List;

public interface AuthenticationService {

    PageInfo<Authentication> listPage(int pageNum, int pageSize);

    Authentication getById(Long id);

    void add(Authentication authentication);

    void update(Authentication authentication);

    void delete(Long id);

    List<ConsignmentOrder> listConsignments();

    List<User> listAuthenticators();
}
