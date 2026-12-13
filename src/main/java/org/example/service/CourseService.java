package org.example.service;

import org.example.entity.Course;
import java.util.List;

public interface CourseService {

    boolean addCourse(Course course);

    boolean deleteCourse(Integer id);

    boolean updateCourse(Course course);

    Course getCourseById(Integer id);

    List<Course> getAllCourses();

    List<Course> searchCourses(String keyword);

    boolean deleteCourses(List<Integer> ids);
}