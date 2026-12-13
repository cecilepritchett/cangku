package org.example.controller;

import org.example.entity.Course;
import org.example.service.CourseService;
import org.example.service.StudentCourseService;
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
@RequestMapping("/course")
public class CourseController {

    private static final Logger logger = LoggerFactory.getLogger(CourseController.class);

    @Autowired
    private CourseService courseService;

    // 在 CourseController 中添加
    @Autowired
    private StudentCourseService studentCourseService;
    @GetMapping("/list")
    public String listPage() {
        return "course/list";
    }

    @GetMapping("/add")
    public String addPage() {
        return "course/add";
    }

    @GetMapping("/update/{id}")
    public String updatePage(@PathVariable Integer id, Model model) {
        Course course = courseService.getCourseById(id);
        model.addAttribute("course", course);
        return "course/update";
    }



    @GetMapping("/select/count/{id}")
    @ResponseBody
    public Map<String, Object> getSelectCount(@PathVariable Integer id) {
        Map<String, Object> result = new HashMap<>();
        try {
            int count = studentCourseService.countByCourseId(id);
            result.put("count", count);
        } catch (Exception e) {
            logger.error("查询选课人数失败", e);
            result.put("count", 0);
        }
        return result;
    }

    @GetMapping("/all")
    @ResponseBody
    public Map<String, Object> getAllCourses() {
        Map<String, Object> result = new HashMap<>();
        try {
            List<Course> courses = courseService.getAllCourses();
            result.put("code", 0);
            result.put("data", courses);
        } catch (Exception e) {
            logger.error("查询所有课程失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @GetMapping("/search")
    @ResponseBody
    public Map<String, Object> searchCourses(@RequestParam(required = false) String keyword) {
        Map<String, Object> result = new HashMap<>();
        try {
            List<Course> courses = courseService.searchCourses(keyword);
            result.put("code", 0);
            result.put("data", courses);
        } catch (Exception e) {
            logger.error("搜索课程失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @PostMapping("/add")
    @ResponseBody
    public Map<String, Object> addCourse(Course course) {
        Map<String, Object> result = new HashMap<>();
        try {
            boolean success = courseService.addCourse(course);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "添加成功" : "课程编号已存在");
        } catch (Exception e) {
            logger.error("添加课程失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @PostMapping("/update")
    @ResponseBody
    public Map<String, Object> updateCourse(Course course) {
        Map<String, Object> result = new HashMap<>();
        try {
            boolean success = courseService.updateCourse(course);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "更新成功" : "更新失败");
        } catch (Exception e) {
            logger.error("更新课程失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @PostMapping("/delete/{id}")
    @ResponseBody
    public Map<String, Object> deleteCourse(@PathVariable Integer id) {
        Map<String, Object> result = new HashMap<>();
        try {
            boolean success = courseService.deleteCourse(id);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "删除成功" : "删除失败");
        } catch (Exception e) {
            logger.error("删除课程失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @PostMapping("/delete/batch")
    @ResponseBody
    public Map<String, Object> deleteCourses(@RequestParam("ids") String idsStr) {
        Map<String, Object> result = new HashMap<>();
        try {
            List<Integer> ids = parseIds(idsStr);
            if (ids.isEmpty()) {
                result.put("code", 0);
                result.put("msg", "请选择要删除的记录");
                return result;
            }
            boolean success = courseService.deleteCourses(ids);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "批量删除成功" : "批量删除失败");
        } catch (Exception e) {
            logger.error("批量删除课程失败", e);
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