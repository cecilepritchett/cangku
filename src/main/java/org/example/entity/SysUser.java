package org.example.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 系统登录用户（管理员 / 仓管员）。
 * 原模板用"学号即密码"，这里改为独立用户表 + BCrypt 哈希存储（自带随机盐）。
 */
public class SysUser implements Serializable {

    private static final long serialVersionUID = 1L;

    private Integer id;
    private String username;
    private String password;   // BCrypt 哈希（60 字符，自带随机盐）
    private String name;       // 显示姓名
    private String role;       // admin / keeper
    private Date createTime;

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }
}