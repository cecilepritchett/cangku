package org.example.mapper;

import org.apache.ibatis.annotations.Param;
import org.example.entity.Student;
import java.util.List;

public interface StudentMapper {

    int insertStudent(Student student);

    int deleteStudentById(@Param("id") Integer id);

    int updateStudent(Student student);

    Student selectStudentById(@Param("id") Integer id);

    Student selectStudentByNo(@Param("studentNo") String studentNo);  // ← 确认有这行

    List<Student> selectAllStudents();

    List<Student> searchStudents(@Param("keyword") String keyword);

    int deleteStudents(@Param("ids") List<Integer> ids);
}