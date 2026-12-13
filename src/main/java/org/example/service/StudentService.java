package org.example.service;

import org.example.entity.Student;
import java.util.List;

public interface StudentService {

    boolean addStudent(Student student);

    boolean deleteStudent(Integer id);

    boolean updateStudent(Student student);

    Student getStudentById(Integer id);

    Student getStudentByNo(String studentNo);  // ← 添加这行

    List<Student> getAllStudents();

    List<Student> searchStudents(String keyword);

    boolean deleteStudents(List<Integer> ids);
}