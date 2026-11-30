package com.example.consignment.mapper;

import com.example.consignment.entity.User;

public interface UserMapper {

    User selectByUsername(String username);

    java.util.List<User> selectByRoleId(Long roleId);

    int insert(User user);
}
