package com.example.consignment.service.impl;

import com.example.consignment.entity.User;
import com.example.consignment.mapper.UserMapper;
import com.example.consignment.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.HexFormat;
import java.util.regex.Pattern;

@Service
public class UserServiceImpl implements UserService {

    private static final String SALT_CHARS = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";

    /** 用户名：2-20 位纯中文，或 2-20 位纯英文字母（不得含数字、空格、符号）。 */
    private static final Pattern USERNAME_PATTERN =
            Pattern.compile("^(?:[\\u4e00-\\u9fa5]{2,20}|[A-Za-z]{2,20})$");
    /** 中国大陆手机号：1 开头，第二位 3-9，共 11 位。 */
    private static final Pattern PHONE_PATTERN = Pattern.compile("^1[3-9]\\d{9}$");
    /** 姓名/昵称：2-20 位中文，或纯英文字母（可用单个空格分隔多段）。 */
    private static final Pattern REAL_NAME_PATTERN =
            Pattern.compile("^(?:[\\u4e00-\\u9fa5]{2,20}|[A-Za-z]{2,30}(?: [A-Za-z]{2,30})*)$");
    /** 密码不允许空白字符。 */
    private static final Pattern PASSWORD_PATTERN = Pattern.compile("^\\S+$");

    private static final int PASSWORD_MIN = 6;
    private static final int PASSWORD_MAX = 32;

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
        if (!md5Hex(user.getSalt() + password).equalsIgnoreCase(user.getPassword())) {
            return null;
        }
        return user;
    }

    @Override
    @Transactional
    public void register(User user) {
        if (user == null) {
            throw new IllegalArgumentException("注册信息不能为空");
        }
        String username = trim(user.getUsername());
        String phone = trim(user.getPhone());
        String realName = trim(user.getRealName());
        validateUsername(username);
        validatePassword(user.getPassword());
        validatePhone(phone);
        validateRealName(realName);
        if (userMapper.selectByUsername(username) != null) {
            throw new IllegalArgumentException("用户名已存在");
        }
        String salt = randomSalt();
        user.setUsername(username);
        user.setPhone(phone);
        user.setRealName(realName);
        user.setSalt(salt);
        user.setPassword(md5Hex(salt + user.getPassword()));
        user.setRoleId(3L);
        user.setStatus(1);
        user.setIsDeleted(0);
        try {
            userMapper.insert(user);
        } catch (DataIntegrityViolationException ex) {
            // user.uk_user_phone 唯一约束：转成可读的校验提示，避免落到 500 页
            throw new IllegalArgumentException("手机号已被注册，请更换后重试");
        }
    }

    @Override
    public User profile(Long userId) {
        return userMapper.selectById(userId);
    }

    @Override
    @Transactional
    public void updateProfile(Long userId, String phone, String realName, String avatar) {
        String checkedPhone = trim(phone);
        String checkedRealName = trim(realName);
        validatePhone(checkedPhone);
        validateRealName(checkedRealName);
        try {
            if (userMapper.updateProfile(userId, checkedPhone, checkedRealName, avatar) == 0) {
                throw new IllegalArgumentException("用户不存在");
            }
        } catch (DataIntegrityViolationException ex) {
            throw new IllegalArgumentException("手机号已被其他账号使用，请更换后重试");
        }
    }

    @Override
    @Transactional
    public void changePassword(Long userId, String oldPassword, String newPassword) {
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new IllegalArgumentException("用户不存在");
        }
        if (oldPassword == null || !md5Hex(user.getSalt() + oldPassword).equalsIgnoreCase(user.getPassword())) {
            throw new IllegalArgumentException("原密码不正确");
        }
        validatePassword(newPassword);
        userMapper.updatePassword(userId, md5Hex(user.getSalt() + newPassword));
    }

    // ---------------- 强制校验：Service 层不信任前端 ----------------

    private void validateUsername(String value) {
        if (value.isEmpty()) {
            throw new IllegalArgumentException("用户名不能为空");
        }
        if (!USERNAME_PATTERN.matcher(value).matches()) {
            throw new IllegalArgumentException("用户名仅支持 2-20 位纯中文或纯英文字母，不能包含数字、空格或符号");
        }
    }

    private void validatePassword(String value) {
        if (value == null || value.isEmpty()) {
            throw new IllegalArgumentException("密码不能为空");
        }
        if (value.length() < PASSWORD_MIN || value.length() > PASSWORD_MAX) {
            throw new IllegalArgumentException("密码长度需为 6-32 位");
        }
        if (!PASSWORD_PATTERN.matcher(value).matches()) {
            throw new IllegalArgumentException("密码不能包含空格或换行等空白字符");
        }
    }

    private void validatePhone(String value) {
        if (value.isEmpty()) {
            throw new IllegalArgumentException("手机号不能为空");
        }
        if (!PHONE_PATTERN.matcher(value).matches()) {
            throw new IllegalArgumentException("手机号需为 11 位中国大陆号码（1 开头）");
        }
    }

    private void validateRealName(String value) {
        if (value.isEmpty()) {
            throw new IllegalArgumentException("姓名/昵称不能为空，请填写中文名或纯英文名");
        }
        if (!REAL_NAME_PATTERN.matcher(value).matches()) {
            throw new IllegalArgumentException("姓名/昵称仅支持 2-20 位中文，或纯英文字母（可用空格分隔）");
        }
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    @Override
    @Transactional
    public void setStatus(Long userId, Integer status) {
        if (!Integer.valueOf(0).equals(status) && !Integer.valueOf(1).equals(status)) {
            throw new IllegalArgumentException("账号状态参数不合法");
        }
        if (userMapper.updateStatus(userId, status) == 0) {
            throw new IllegalArgumentException("用户不存在或不是普通账户");
        }
    }

    @Override
    @Transactional
    public void resetPassword(Long userId) {
        User user = userMapper.selectById(userId);
        if (user == null || user.getSalt() == null || user.getSalt().isEmpty()) {
            throw new IllegalArgumentException("用户不存在或缺少密码盐");
        }
        userMapper.updatePassword(userId, md5Hex(user.getSalt() + "123456"));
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
