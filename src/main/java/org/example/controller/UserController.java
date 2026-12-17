package org.example.controller;

import org.example.entity.SysUser;
import org.example.service.SysUserService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.Map;

@Controller
@RequestMapping("/user")
public class UserController {

    private static final Logger logger = LoggerFactory.getLogger(UserController.class);

    @Autowired
    private SysUserService sysUserService;

    @PostMapping("/login")
    @ResponseBody
    public Map<String, Object> login(String username, String password, HttpSession session) {
        Map<String, Object> result = new HashMap<>();
        try {
            SysUser user = sysUserService.login(username, password);
            if (user != null) {
                session.setAttribute("user", user);
                result.put("code", 1);
                result.put("msg", "登录成功");
                logger.info("登录成功：{}", username);
            } else {
                result.put("code", 0);
                result.put("msg", "用户名或密码错误");
            }
        } catch (Exception e) {
            logger.error("登录异常", e);
            result.put("code", -1);
            result.put("msg", "系统异常");
        }
        return result;
    }

    @PostMapping("/logout")
    @ResponseBody
    public Map<String, Object> logout(HttpSession session) {
        session.invalidate();
        Map<String, Object> result = new HashMap<>();
        result.put("code", 1);
        result.put("msg", "已退出");
        return result;
    }
}