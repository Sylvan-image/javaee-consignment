package com.example.consignment.mapper;

import com.example.consignment.entity.User;
import org.apache.ibatis.annotations.Param;

import java.util.List;

public interface UserMapper {

    User selectByUsername(String username);

    List<User> selectByRoleId(Long roleId);

    User selectById(Long id);

    int insert(User user);

    int updateProfile(@Param("id") Long id, @Param("phone") String phone,
                      @Param("realName") String realName, @Param("avatar") String avatar);

    int updatePassword(@Param("id") Long id, @Param("password") String password);

    /** 管理员封禁/解封：status 0 封禁 1 正常，仅普通用户（role_id=3）。 */
    int updateStatus(@Param("id") Long id, @Param("status") Integer status);
}
