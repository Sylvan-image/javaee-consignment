package com.example.consignment.mapper;

import com.example.consignment.entity.Authentication;

import java.util.List;

public interface AuthenticationMapper {

    List<Authentication> selectAll();

    Authentication selectById(Long id);

    /** 一个寄售单只对应一个工作台：按寄售单取其唯一有效鉴定记录。 */
    Authentication selectByConsignmentId(Long consignmentId);

    int insert(Authentication authentication);

    int update(Authentication authentication);

    int logicalDelete(Long id);
}
