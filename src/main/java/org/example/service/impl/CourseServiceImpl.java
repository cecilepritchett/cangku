package org.example.service.impl;

import org.example.entity.Course;
import org.example.mapper.CourseMapper;
import org.example.service.CourseService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.List;

@Service
@Transactional(rollbackFor = Exception.class)
public class CourseServiceImpl implements CourseService {

    private static final Logger logger = LoggerFactory.getLogger(CourseServiceImpl.class);

    @Autowired
    private CourseMapper courseMapper;

    @Override
    public boolean addCourse(Course course) {
        if (course == null || !StringUtils.hasText(course.getCourseNo())) {
            logger.warn("添加课程失败：课程信息为空或课程编号为空");
            return false;
        }

        Course existing = courseMapper.selectCourseByNo(course.getCourseNo());
        if (existing != null) {
            logger.warn("添加课程失败：课程编号 {} 已存在", course.getCourseNo());
            return false;
        }

        int result = courseMapper.insertCourse(course);
        logger.info("添加课程成功：{}", course.getName());
        return result > 0;
    }

    @Override
    public boolean deleteCourse(Integer id) {
        if (id == null || id <= 0) {
            logger.warn("删除课程失败：无效的ID {}", id);
            return false;
        }

        int result = courseMapper.deleteCourseById(id);
        logger.info("删除课程成功：ID {}", id);
        return result > 0;
    }

    @Override
    public boolean updateCourse(Course course) {
        if (course == null || course.getId() == null) {
            logger.warn("更新课程失败：课程信息为空或ID为空");
            return false;
        }

        int result = courseMapper.updateCourse(course);
        logger.info("更新课程成功：ID {}", course.getId());
        return result > 0;
    }

    @Override
    public Course getCourseById(Integer id) {
        if (id == null || id <= 0) {
            return null;
        }
        return courseMapper.selectCourseById(id);
    }

    @Override
    public List<Course> getAllCourses() {
        return courseMapper.selectAllCourses();
    }

    @Override
    public List<Course> searchCourses(String keyword) {
        if (!StringUtils.hasText(keyword)) {
            return getAllCourses();
        }
        return courseMapper.searchCourses(keyword.trim());
    }

    @Override
    public boolean deleteCourses(List<Integer> ids) {
        if (ids == null || ids.isEmpty()) {
            return false;
        }
        int result = courseMapper.deleteCourses(ids);
        return result > 0;
    }
}