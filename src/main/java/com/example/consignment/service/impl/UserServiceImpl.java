package com.example.consignment.service.impl;

import com.example.consignment.entity.User;
import com.example.consignment.mapper.UserMapper;
import com.example.consignment.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.HexFormat;

@Service
public class UserServiceImpl implements UserService {

    private static final String SALT_CHARS = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";

    private final UserMapper userMapper;

    @Autowired
    public UserServiceImpl(UserMapper userMapper) {
        this.userMapper = userMapper;
    }

    @Override
    public User login(String username, String password) {
        if (username == null || username.isBlank() || password == null) {
            return null;
        }
        User user = userMapper.selectByUsername(username.trim());
        if (user == null || !Integer.valueOf(1).equals(user.getStatus())) {
            return null;
        }
        String expected = md5Hex(user.getSalt() + password);
        if (!expected.equalsIgnoreCase(user.getPassword())) {
            return null;
        }
        return user;
    }

    @Override
    public void register(User user) {
        if (user == null || user.getUsername() == null || user.getUsername().isBlank()) {
            throw new IllegalArgumentException("用户名不能为空");
        }
        if (user.getPassword() == null || user.getPassword().isBlank()) {
            throw new IllegalArgumentException("密码不能为空");
        }
        if (user.getPhone() == null || user.getPhone().isBlank()) {
            throw new IllegalArgumentException("手机号不能为空");
        }
        String username = user.getUsername().trim();
        if (userMapper.selectByUsername(username) != null) {
            throw new IllegalArgumentException("用户名已存在");
        }
        String salt = randomSalt();
        user.setUsername(username);
        user.setSalt(salt);
        user.setPassword(md5Hex(salt + user.getPassword()));
        user.setRoleId(3L);
        user.setStatus(1);
        user.setIsDeleted(0);
        userMapper.insert(user);
    }

    private String md5Hex(String input) {
        try {
            MessageDigest digest = MessageDigest.getInstance("MD5");
            return HexFormat.of().formatHex(digest.digest(input.getBytes(StandardCharsets.UTF_8)));
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException("MD5 不可用", ex);
        }
    }

    private String randomSalt() {
        SecureRandom random = new SecureRandom();
        StringBuilder builder = new StringBuilder(16);
        for (int i = 0; i < 16; i++) {
            builder.append(SALT_CHARS.charAt(random.nextInt(SALT_CHARS.length())));
        }
        return builder.toString();
    }
}
