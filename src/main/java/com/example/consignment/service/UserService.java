package com.example.consignment.service;

import com.example.consignment.entity.User;

public interface UserService {

    User login(String username, String password);

    void register(User user);

    /** 个人主页：读取当前用户资料。 */
    User profile(Long userId);

    /** 个人主页：修改手机号、昵称、头像。 */
    void updateProfile(Long userId, String phone, String realName, String avatar);

    /** 个人主页：校验原密码后修改密码（MD5 + 每用户盐）。 */
    void changePassword(Long userId, String oldPassword, String newPassword);

    /** 管理员封禁/解封普通用户：status 0 封禁 1 正常。 */
    void setStatus(Long userId, Integer status);

    /** 管理员把用户密码重置为演示密码 123456（按该用户原有盐重新 MD5，不存明文）。 */
    void resetPassword(Long userId);
}
