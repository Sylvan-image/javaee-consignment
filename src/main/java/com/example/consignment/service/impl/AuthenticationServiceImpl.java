package com.example.consignment.service.impl;

import com.example.consignment.entity.Authentication;
import com.example.consignment.entity.ConsignmentOrder;
import com.example.consignment.entity.ConsignmentQuery;
import com.example.consignment.entity.User;
import com.example.consignment.mapper.AuthenticationMapper;
import com.example.consignment.mapper.UserMapper;
import com.example.consignment.service.AuthenticationService;
import com.example.consignment.service.ConsignmentOrderService;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class AuthenticationServiceImpl implements AuthenticationService {

    private final AuthenticationMapper authenticationMapper;
    private final UserMapper userMapper;
    private final ConsignmentOrderService consignmentOrderService;

    @Autowired
    public AuthenticationServiceImpl(AuthenticationMapper authenticationMapper,
                                     UserMapper userMapper,
                                     ConsignmentOrderService consignmentOrderService) {
        this.authenticationMapper = authenticationMapper;
        this.userMapper = userMapper;
        this.consignmentOrderService = consignmentOrderService;
    }

    @Override
    public PageInfo<Authentication> listPage(int pageNum, int pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        return new PageInfo<>(authenticationMapper.selectAll());
    }

    @Override
    public Authentication getById(Long id) {
        return authenticationMapper.selectById(id);
    }

    @Override
    public void add(Authentication authentication) {
        validate(authentication);
        authentication.setAuthTime(resolveAuthTime(authentication.getResult()));
        authentication.setIsDeleted(0);
        authenticationMapper.insert(authentication);
        syncConsignmentResult(authentication);
    }

    @Override
    public void update(Authentication authentication) {
        validate(authentication);
        authentication.setAuthTime(resolveAuthTime(authentication.getResult()));
        if (authenticationMapper.update(authentication) == 0) {
            throw new IllegalArgumentException("鉴定记录不存在");
        }
        syncConsignmentResult(authentication);
    }

    @Override
    public void delete(Long id) {
        if (authenticationMapper.logicalDelete(id) == 0) {
            throw new IllegalArgumentException("鉴定记录不存在");
        }
    }

    @Override
    public List<ConsignmentOrder> listConsignments() {
        return consignmentOrderService.listPage(new ConsignmentQuery(), 1, 1000).getList();
    }

    @Override
    public List<User> listAuthenticators() {
        return userMapper.selectByRoleId(2L);
    }

    private void validate(Authentication authentication) {
        if (authentication == null || authentication.getConsignmentId() == null) {
            throw new IllegalArgumentException("请选择寄售单");
        }
        if (authentication.getAuthenticatorId() == null) {
            throw new IllegalArgumentException("请选择鉴定师");
        }
        if (authentication.getResult() == null) {
            throw new IllegalArgumentException("请选择鉴定结论");
        }
        if (consignmentOrderService.getById(authentication.getConsignmentId()) == null) {
            throw new IllegalArgumentException("寄售单不存在");
        }
    }

    private LocalDateTime resolveAuthTime(Integer result) {
        return Integer.valueOf(0).equals(result) ? null : LocalDateTime.now();
    }

    private void syncConsignmentResult(Authentication authentication) {
        Integer result = authentication.getResult();
        if (!Integer.valueOf(1).equals(result) && !Integer.valueOf(2).equals(result)) {
            return;
        }
        ConsignmentOrder order = consignmentOrderService.getById(authentication.getConsignmentId());
        if (order != null && Integer.valueOf(2).equals(order.getStatus())) {
            consignmentOrderService.changeStatus(order.getId(), Integer.valueOf(1).equals(result) ? 3 : 4);
        }
    }
}
