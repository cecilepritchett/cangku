package org.example.controller;

import org.example.entity.Student;
import org.example.service.StudentService;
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
    private StudentService studentService;

    @PostMapping("/login")
    @ResponseBody
    public Map<String, Object> login(String studentNo, String password, HttpSession session) {
        Map<String, Object> result = new HashMap<>();

        try {
            Student student = studentService.getStudentByNo(studentNo);
            if (student != null) {
                if (password.equals(student.getStudentNo())) {
                    session.setAttribute("student", student);
                    result.put("code", 1);
                    result.put("msg", "登录成功");
                    logger.info("登录成功：{} - {}", studentNo, student.getName());
                } else {
                    result.put("code", 0);
                    result.put("msg", "密码错误");
                }
            } else {
                result.put("code", 0);
                result.put("msg", "学号不存在");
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