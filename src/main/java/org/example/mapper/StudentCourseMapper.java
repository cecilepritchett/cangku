package org.example.mapper;

import org.apache.ibatis.annotations.Param;
import org.example.entity.StudentCourse;
import java.util.List;

public interface StudentCourseMapper {

    // 选课
    int insertStudentCourse(StudentCourse studentCourse);

    // 退课
    int deleteStudentCourseById(@Param("id") Integer id);

    // 批量退课
    int deleteStudentCourses(@Param("ids") List<Integer> ids);

    // 根据学生ID查询选课记录
    List<StudentCourse> selectByStudentId(@Param("studentId") Integer studentId);

    // 根据课程ID查询选课记录
    List<StudentCourse> selectByCourseId(@Param("courseId") Integer courseId);

    // 查询学生是否已选某课程
    StudentCourse selectByStudentAndCourse(@Param("studentId") Integer studentId,
                                           @Param("courseId") Integer courseId);

    // 统计某课程的选课人数
    int countByCourseId(@Param("courseId") Integer courseId);

    // 更新成绩
    int updateScore(StudentCourse studentCourse);
}