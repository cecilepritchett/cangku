package org.example.mapper;

import org.apache.ibatis.annotations.Param;
import org.example.entity.Course;
import java.util.List;

public interface CourseMapper {

    int insertCourse(Course course);

    int deleteCourseById(@Param("id") Integer id);

    int updateCourse(Course course);

    Course selectCourseById(@Param("id") Integer id);

    Course selectCourseByNo(@Param("courseNo") String courseNo);

    List<Course> selectAllCourses();

    List<Course> searchCourses(@Param("keyword") String keyword);

    int deleteCourses(@Param("ids") List<Integer> ids);
}