package com.example.consignment.service;

import com.example.consignment.entity.User;

public interface UserService {

    User login(String username, String password);

    void register(User user);
}
