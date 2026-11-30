package com.example.consignment.mapper;

import com.example.consignment.entity.Authentication;

import java.util.List;

public interface AuthenticationMapper {

    List<Authentication> selectAll();

    Authentication selectById(Long id);

    int insert(Authentication authentication);

    int update(Authentication authentication);

    int logicalDelete(Long id);
}
