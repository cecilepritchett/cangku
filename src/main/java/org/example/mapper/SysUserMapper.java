package org.example.mapper;

import org.apache.ibatis.annotations.Param;
import org.example.entity.SysUser;

public interface SysUserMapper {

    SysUser selectByUsername(@Param("username") String username);
}