package org.example.service.impl;

import org.example.entity.StudentCourse;
import org.example.mapper.StudentCourseMapper;
import org.example.service.StudentCourseService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Transactional(rollbackFor = Exception.class)
public class StudentCourseServiceImpl implements StudentCourseService {

    private static final Logger logger = LoggerFactory.getLogger(StudentCourseServiceImpl.class);

    @Autowired
    private StudentCourseMapper studentCourseMapper;

    @Override
    public boolean selectCourse(Integer studentId, Integer courseId) {
        if (studentId == null || courseId == null) {
            return false;
        }

        // 检查是否已选
        StudentCourse existing = studentCourseMapper.selectByStudentAndCourse(studentId, courseId);
        if (existing != null) {
            logger.warn("选课失败：学生 {} 已选课程 {}", studentId, courseId);
            return false;
        }

        StudentCourse sc = new StudentCourse();
        sc.setStudentId(studentId);
        sc.setCourseId(courseId);

        int result = studentCourseMapper.insertStudentCourse(sc);
        logger.info("选课成功：学生 {} 选择课程 {}", studentId, courseId);
        return result > 0;
    }

    @Override
    public boolean deleteCourse(Integer id) {
        if (id == null) {
            return false;
        }
        int result = studentCourseMapper.deleteStudentCourseById(id);
        logger.info("退课成功：记录ID {}", id);
        return result > 0;
    }

    @Override
    public boolean deleteCourses(List<Integer> ids) {
        if (ids == null || ids.isEmpty()) {
            return false;
        }
        int result = studentCourseMapper.deleteStudentCourses(ids);
        logger.info("批量退课成功：{} 条记录", result);
        return result > 0;
    }

    @Override
    public List<StudentCourse> getByStudentId(Integer studentId) {
        if (studentId == null) {
            return null;
        }
        return studentCourseMapper.selectByStudentId(studentId);
    }

    @Override
    public List<StudentCourse> getByCourseId(Integer courseId) {
        if (courseId == null) {
            return null;
        }
        return studentCourseMapper.selectByCourseId(courseId);
    }

    @Override
    public boolean updateScore(StudentCourse studentCourse) {
        if (studentCourse == null || studentCourse.getId() == null) {
            return false;
        }
        int result = studentCourseMapper.updateScore(studentCourse);
        logger.info("更新成绩成功：记录ID {}", studentCourse.getId());
        return result > 0;
    }

    @Override
    public int countByCourseId(Integer courseId) {
        if (courseId == null) {
            return 0;
        }
        return studentCourseMapper.countByCourseId(courseId);
    }
}