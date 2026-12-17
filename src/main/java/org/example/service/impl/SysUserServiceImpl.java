package org.example.service.impl;

import org.example.entity.SysUser;
import org.example.mapper.SysUserMapper;
import org.example.service.SysUserService;
import org.example.util.MD5Util;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

@Service
public class SysUserServiceImpl implements SysUserService {

    private static final Logger logger = LoggerFactory.getLogger(SysUserServiceImpl.class);

    @Autowired
    private SysUserMapper sysUserMapper;

    @Override
    public SysUser login(String username, String rawPassword) {
        if (!StringUtils.hasText(username) || !StringUtils.hasText(rawPassword)) {
            return null;
        }
        SysUser user = sysUserMapper.selectByUsername(username.trim());
        if (user == null) {
            return null;
        }
        // 用同样的盐对输入密码做哈希，再与库中密文比对（不明文比对）
        if (MD5Util.salted(rawPassword).equals(user.getPassword())) {
            user.setPassword(null); // 不把密码带回会话 / 前端
            return user;
        }
        logger.warn("登录失败：密码错误 username={}", username);
        return null;
    }
}