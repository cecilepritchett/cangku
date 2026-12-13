package org.example.service.impl;

import org.example.entity.Student;
import org.example.mapper.StudentMapper;
import org.example.service.StudentService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.List;

@Service
@Transactional(rollbackFor = Exception.class)
public class StudentServiceImpl implements StudentService {

    private static final Logger logger = LoggerFactory.getLogger(StudentServiceImpl.class);

    @Autowired
    private StudentMapper studentMapper;

    @Override
    public boolean addStudent(Student student) {
        if (student == null || !StringUtils.hasText(student.getStudentNo())) {
            logger.warn("添加学生失败：学生信息为空或学号为空");
            return false;
        }

        Student existing = studentMapper.selectStudentByNo(student.getStudentNo());
        if (existing != null) {
            logger.warn("添加学生失败：学号 {} 已存在", student.getStudentNo());
            return false;
        }

        int result = studentMapper.insertStudent(student);
        logger.info("添加学生成功：{}", student.getName());
        return result > 0;
    }

    @Override
    public boolean deleteStudent(Integer id) {
        if (id == null || id <= 0) {
            logger.warn("删除学生失败：无效的ID {}", id);
            return false;
        }

        int result = studentMapper.deleteStudentById(id);
        logger.info("删除学生成功：ID {}", id);
        return result > 0;
    }

    @Override
    public boolean updateStudent(Student student) {
        if (student == null || student.getId() == null) {
            logger.warn("更新学生失败：学生信息为空或ID为空");
            return false;
        }

        int result = studentMapper.updateStudent(student);
        logger.info("更新学生成功：ID {}", student.getId());
        return result > 0;
    }

    @Override
    public Student getStudentById(Integer id) {
        if (id == null || id <= 0) {
            return null;
        }
        return studentMapper.selectStudentById(id);
    }

    @Override
    public Student getStudentByNo(String studentNo) {  // ← 添加这个实现
        if (!StringUtils.hasText(studentNo)) {
            return null;
        }
        return studentMapper.selectStudentByNo(studentNo);
    }

    @Override
    public List<Student> getAllStudents() {
        return studentMapper.selectAllStudents();
    }

    @Override
    public List<Student> searchStudents(String keyword) {
        if (!StringUtils.hasText(keyword)) {
            return getAllStudents();
        }
        return studentMapper.searchStudents(keyword.trim());
    }

    @Override
    public boolean deleteStudents(List<Integer> ids) {
        if (ids == null || ids.isEmpty()) {
            return false;
        }
        int result = studentMapper.deleteStudents(ids);
        return result > 0;
    }
}