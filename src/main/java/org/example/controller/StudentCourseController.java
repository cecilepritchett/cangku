package org.example.controller;

import org.example.entity.Course;
import org.example.entity.Student;
import org.example.entity.StudentCourse;
import org.example.service.CourseService;
import org.example.service.StudentCourseService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/student/course")
public class StudentCourseController {

    private static final Logger logger = LoggerFactory.getLogger(StudentCourseController.class);

    @Autowired
    private StudentCourseService studentCourseService;

    @Autowired
    private CourseService courseService;

    // 跳转到我的选课页面
    @GetMapping("/list")
    public String listPage() {
        return "student/course";
    }

    // 跳转到选课页面
    @GetMapping("/select")
    public String selectPage(Model model) {
        List<Course> allCourses = courseService.getAllCourses();
        model.addAttribute("courses", allCourses);
        return "student/select_course";
    }

    // 获取学生选课列表
    @GetMapping("/list/data")
    @ResponseBody
    public Map<String, Object> getCourseList(HttpSession session) {
        Map<String, Object> result = new HashMap<>();
        try {
            Student student = (Student) session.getAttribute("student");
            if (student == null) {
                result.put("code", -1);
                result.put("msg", "请先登录");
                return result;
            }
            List<StudentCourse> list = studentCourseService.getByStudentId(student.getId());
            result.put("code", 0);
            result.put("data", list);
        } catch (Exception e) {
            logger.error("查询选课列表失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    // 选课
    @PostMapping("/add")
    @ResponseBody
    public Map<String, Object> addCourse(@RequestParam Integer courseId, HttpSession session) {
        Map<String, Object> result = new HashMap<>();
        try {
            Student student = (Student) session.getAttribute("student");
            if (student == null) {
                result.put("code", -1);
                result.put("msg", "请先登录");
                return result;
            }
            boolean success = studentCourseService.selectCourse(student.getId(), courseId);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "选课成功" : "您已选过该课程");
        } catch (Exception e) {
            logger.error("选课失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    // 退课
    @PostMapping("/delete/{id}")
    @ResponseBody
    public Map<String, Object> deleteCourse(@PathVariable Integer id) {
        Map<String, Object> result = new HashMap<>();
        try {
            boolean success = studentCourseService.deleteCourse(id);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "退课成功" : "退课失败");
        } catch (Exception e) {
            logger.error("退课失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    // 批量退课
    @PostMapping("/delete/batch")
    @ResponseBody
    public Map<String, Object> deleteCourses(@RequestParam("ids") String idsStr) {
        Map<String, Object> result = new HashMap<>();
        try {
            List<Integer> ids = parseIds(idsStr);
            if (ids.isEmpty()) {
                result.put("code", 0);
                result.put("msg", "请选择要退选的课程");
                return result;
            }
            boolean success = studentCourseService.deleteCourses(ids);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "退选成功" : "退选失败");
        } catch (Exception e) {
            logger.error("批量退选失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    // 获取当前学生已选课程ID列表（供选课页面使用）
    @GetMapping("/selected")
    @ResponseBody
    public Map<String, Object> getSelectedCourseIds(HttpSession session) {
        Map<String, Object> result = new HashMap<>();
        try {
            Student student = (Student) session.getAttribute("student");
            if (student == null) {
                result.put("code", -1);
                result.put("msg", "请先登录");
                return result;
            }
            List<StudentCourse> list = studentCourseService.getByStudentId(student.getId());
            List<Integer> courseIds = new java.util.ArrayList<>();
            for (StudentCourse sc : list) {
                courseIds.add(sc.getCourseId());
            }
            result.put("code", 0);
            result.put("data", courseIds);
        } catch (Exception e) {
            logger.error("查询已选课程失败", e);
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