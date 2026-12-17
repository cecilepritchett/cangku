package org.example.service;

import org.example.entity.SysUser;

public interface SysUserService {

    /** 校验用户名 + 明文密码，成功返回用户（不含密码），失败返回 null */
    SysUser login(String username, String rawPassword);
}