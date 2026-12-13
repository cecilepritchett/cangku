package org.example.entity;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class Course implements Serializable {

    private static final long serialVersionUID = 1L;

    private Integer id;
    private String courseNo;
    private String name;
    private BigDecimal credit;
    private String teacherName;
    private Integer capacity;
    private Date createTime;
    private Date updateTime;

    public Course() {
    }

    public Course(String courseNo, String name, BigDecimal credit, String teacherName, Integer capacity) {
        this.courseNo = courseNo;
        this.name = name;
        this.credit = credit;
        this.teacherName = teacherName;
        this.capacity = capacity;
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public String getCourseNo() {
        return courseNo;
    }

    public void setCourseNo(String courseNo) {
        this.courseNo = courseNo;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public BigDecimal getCredit() {
        return credit;
    }

    public void setCredit(BigDecimal credit) {
        this.credit = credit;
    }

    public String getTeacherName() {
        return teacherName;
    }

    public void setTeacherName(String teacherName) {
        this.teacherName = teacherName;
    }

    public Integer getCapacity() {
        return capacity;
    }

    public void setCapacity(Integer capacity) {
        this.capacity = capacity;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    public Date getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(Date updateTime) {
        this.updateTime = updateTime;
    }

    @Override
    public String toString() {
        return "Course{" +
                "id=" + id +
                ", courseNo='" + courseNo + '\'' +
                ", name='" + name + '\'' +
                ", credit=" + credit +
                ", teacherName='" + teacherName + '\'' +
                ", capacity=" + capacity +
                ", createTime=" + createTime +
                ", updateTime=" + updateTime +
                '}';
    }
}