package org.example.service;

import org.example.entity.StudentCourse;
import java.util.List;

public interface StudentCourseService {

    // 选课
    boolean selectCourse(Integer studentId, Integer courseId);

    // 退课
    boolean deleteCourse(Integer id);

    // 批量退课
    boolean deleteCourses(List<Integer> ids);

    // 查询学生选课列表
    List<StudentCourse> getByStudentId(Integer studentId);

    // 查询课程选课列表
    List<StudentCourse> getByCourseId(Integer courseId);

    // 更新成绩
    boolean updateScore(StudentCourse studentCourse);

    // 统计选课人数
    int countByCourseId(Integer courseId);
}