package org.example.controller;

import org.example.entity.Student;
import org.example.service.StudentService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/student")
public class StudentController {

    private static final Logger logger = LoggerFactory.getLogger(StudentController.class);

    @Autowired
    private StudentService studentService;

    @GetMapping("/list")
    public String listPage() {
        return "student/list";
    }

    @GetMapping("/add")
    public String addPage() {
        return "student/add";
    }

    @GetMapping("/update/{id}")
    public String updatePage(@PathVariable Integer id, Model model) {
        Student student = studentService.getStudentById(id);
        model.addAttribute("student", student);
        return "student/update";
    }

    @GetMapping("/all")
    @ResponseBody
    public Map<String, Object> getAllStudents() {
        Map<String, Object> result = new HashMap<>();
        try {
            List<Student> students = studentService.getAllStudents();
            result.put("code", 0);
            result.put("data", students);
        } catch (Exception e) {
            logger.error("查询所有学生失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @GetMapping("/search")
    @ResponseBody
    public Map<String, Object> searchStudents(@RequestParam(required = false) String keyword) {
        Map<String, Object> result = new HashMap<>();
        try {
            List<Student> students = studentService.searchStudents(keyword);
            result.put("code", 0);
            result.put("data", students);
        } catch (Exception e) {
            logger.error("搜索学生失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @PostMapping("/add")
    @ResponseBody
    public Map<String, Object> addStudent(Student student) {
        Map<String, Object> result = new HashMap<>();
        try {
            boolean success = studentService.addStudent(student);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "添加成功" : "学号已存在");
        } catch (Exception e) {
            logger.error("添加学生失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @PostMapping("/update")
    @ResponseBody
    public Map<String, Object> updateStudent(Student student) {
        Map<String, Object> result = new HashMap<>();
        try {
            boolean success = studentService.updateStudent(student);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "更新成功" : "更新失败");
        } catch (Exception e) {
            logger.error("更新学生失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @PostMapping("/delete/{id}")
    @ResponseBody
    public Map<String, Object> deleteStudent(@PathVariable Integer id) {
        Map<String, Object> result = new HashMap<>();
        try {
            boolean success = studentService.deleteStudent(id);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "删除成功" : "删除失败");
        } catch (Exception e) {
            logger.error("删除学生失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @PostMapping("/delete/batch")
    @ResponseBody
    public Map<String, Object> deleteStudents(@RequestParam("ids") String idsStr) {
        Map<String, Object> result = new HashMap<>();
        try {
            List<Integer> ids = parseIds(idsStr);
            if (ids.isEmpty()) {
                result.put("code", 0);
                result.put("msg", "请选择要删除的记录");
                return result;
            }
            boolean success = studentService.deleteStudents(ids);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "批量删除成功" : "批量删除失败");
        } catch (Exception e) {
            logger.error("批量删除学生失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    private List<Integer> parseIds(String idsStr) {
        List<Integer> ids = new java.util.ArrayList<>();
        if (idsStr == null || idsStr.trim().isEmpty()) {
            return ids;
        }
        for (String id : idsStr.split(",")) {
            String trimmed = id.trim();
            if (!trimmed.isEmpty()) {
                try {
                    ids.add(Integer.parseInt(trimmed));
                } catch (NumberFormatException e) {
                    logger.warn("无效的ID格式：{}", trimmed);
                }
            }
        }
        return ids;
    }
}