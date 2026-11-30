package com.example.consignment.mapper;

import com.example.consignment.entity.User;

public interface UserMapper {

    User selectByUsername(String username);

    int insert(User user);
}
