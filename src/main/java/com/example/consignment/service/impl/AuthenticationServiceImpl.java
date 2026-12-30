package com.example.consignment.service.impl;

import com.example.consignment.entity.Authentication;
import com.example.consignment.entity.ConsignmentOrder;
import com.example.consignment.entity.ConsignmentQuery;
import com.example.consignment.entity.User;
import com.example.consignment.mapper.AuthenticationMapper;
import com.example.consignment.mapper.PortalMapper;
import com.example.consignment.mapper.UserMapper;
import com.example.consignment.service.AuthenticationService;
import com.example.consignment.service.ConsignmentOrderService;
import com.example.consignment.service.PortalService;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class AuthenticationServiceImpl implements AuthenticationService {

    private final AuthenticationMapper authenticationMapper;
    private final UserMapper userMapper;
    private final ConsignmentOrderService consignmentOrderService;
    private final PortalService portalService;
    private final PortalMapper portalMapper;

    @Autowired
    public AuthenticationServiceImpl(AuthenticationMapper authenticationMapper,
                                     UserMapper userMapper,
                                     ConsignmentOrderService consignmentOrderService,
                                     PortalService portalService,
                                     PortalMapper portalMapper) {
        this.authenticationMapper = authenticationMapper;
        this.userMapper = userMapper;
        this.consignmentOrderService = consignmentOrderService;
        this.portalService = portalService;
        this.portalMapper = portalMapper;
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
    public Authentication getOrInitByConsignmentId(Long consignmentId) {
        Authentication existing = authenticationMapper.selectByConsignmentId(consignmentId);
        if (existing != null) {
            return existing;
        }
        Authentication blank = new Authentication();
        blank.setConsignmentId(consignmentId);
        blank.setIsDeleted(0);
        return blank;
    }

    @Override
    @Transactional
    public void add(Authentication authentication) {
        validateForConclusion(authentication);
        // 工作台是「出具结论」的唯一入口：新建工单必须给最终结论，
        // 否则状态永远停在 2 鉴定中，卖家侧看不到任何具体结果。
        if (!isFinal(authentication.getResult())) {
            throw new IllegalArgumentException("首次出具请选择「真品」或「假货」；「待复核」只记录意见，不会推进寄售单状态");
        }
        authentication.setAuthTime(resolveAuthTime(authentication.getResult()));
        authentication.setIsDeleted(0);
        authenticationMapper.insert(authentication);
        if (isFinal(authentication.getResult())) {
            portalService.onAuthenticated(authentication.getConsignmentId(), authentication.getResult());
        }
    }

    @Override
    @Transactional
    public void update(Authentication authentication) {
        Authentication old = authenticationMapper.selectById(authentication.getId());
        if (old == null) {
            throw new IllegalArgumentException("鉴定记录不存在");
        }
        if (isFinal(old.getResult())) {
            throw new IllegalArgumentException("已出具结论的鉴定记录不可修改；如需更正请删除后重新出具");
        }
        validateForConclusion(authentication);
        authentication.setAuthTime(resolveAuthTime(authentication.getResult()));
        if (authenticationMapper.update(authentication) == 0) {
            throw new IllegalArgumentException("鉴定记录不存在");
        }
        if (isFinal(authentication.getResult())) {
            portalService.onAuthenticated(authentication.getConsignmentId(), authentication.getResult());
        }
    }

    @Override
    @Transactional
    public void delete(Long id) {
        Authentication record = authenticationMapper.selectById(id);
        if (record == null || authenticationMapper.logicalDelete(id) == 0) {
            throw new IllegalArgumentException("鉴定记录不存在");
        }
        // 删除最终结论时同步回滚寄售单状态并作废该单费用账单，避免脏数据
        if (isFinal(record.getResult())) {
            portalMapper.voidBillsByConsignment(record.getConsignmentId());
            portalMapper.resetConsignmentAfterAuthDelete(record.getConsignmentId());
        }
    }

    @Override
    public List<ConsignmentOrder> listConsignments() {
        // 只允许对「鉴定中」的寄售单出具结论
        ConsignmentQuery query = new ConsignmentQuery();
        query.setStatus(2);
        return consignmentOrderService.listPage(query, 1, 1000).getList();
    }

    @Override
    public List<User> listAuthenticators() {
        return userMapper.selectByRoleId(2L);
    }

    private void validateForConclusion(Authentication authentication) {
        if (authentication == null || authentication.getConsignmentId() == null) {
            throw new IllegalArgumentException("请选择寄售单");
        }
        if (authentication.getAuthenticatorId() == null) {
            throw new IllegalArgumentException("请选择鉴定师");
        }
        if (authentication.getResult() == null) {
            throw new IllegalArgumentException("请选择鉴定结论");
        }
        Integer result = authentication.getResult();
        if (!Integer.valueOf(0).equals(result) && !Integer.valueOf(1).equals(result) && !Integer.valueOf(2).equals(result)) {
            throw new IllegalArgumentException("鉴定结论无效");
        }
        User authenticator = userMapper.selectById(authentication.getAuthenticatorId());
        if (authenticator == null || !Long.valueOf(2L).equals(authenticator.getRoleId())) {
            throw new IllegalArgumentException("鉴定人必须是鉴定师账号");
        }
        ConsignmentOrder order = consignmentOrderService.getById(authentication.getConsignmentId());
        if (order == null) {
            throw new IllegalArgumentException("寄售单不存在");
        }
        if (!Integer.valueOf(2).equals(order.getStatus())) {
            throw new IllegalArgumentException("该寄售单不处于「鉴定中」状态，不能出具结论");
        }
        if (portalMapper.countFinalAuth(authentication.getConsignmentId()) > 0) {
            throw new IllegalArgumentException("该寄售单已出具鉴定结论，不可重复出具");
        }
    }

    private boolean isFinal(Integer result) {
        return Integer.valueOf(1).equals(result) || Integer.valueOf(2).equals(result);
    }

    private LocalDateTime resolveAuthTime(Integer result) {
        return isFinal(result) ? LocalDateTime.now() : null;
    }
}
