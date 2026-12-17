package org.example.service.impl;

import org.example.entity.SysUser;
import org.example.mapper.SysUserMapper;
import org.example.service.SysUserService;
import org.mindrot.jbcrypt.BCrypt;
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
        // BCrypt 校验：库中哈希自带随机盐和计算成本，checkpw 会从哈希里取出盐后计算比对
        boolean matched;
        try {
            matched = BCrypt.checkpw(rawPassword, user.getPassword());
        } catch (IllegalArgumentException e) {
            // 库中不是合法 BCrypt 哈希（例如遗留的 MD5 数据）时按登录失败处理
            logger.warn("密码哈希格式非法 username={}", username);
            return null;
        }
        if (matched) {
            user.setPassword(null); // 不把密码哈希带回会话 / 前端
            return user;
        }
        logger.warn("登录失败：密码错误 username={}", username);
        return null;
    }
}