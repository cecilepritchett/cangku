package org.example.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 供应商（对应原 course 表的位置）
 */
public class Supplier implements Serializable {

    private static final long serialVersionUID = 1L;

    private Integer id;
    private String supplierNo;     // 供应商编号（原 courseNo）
    private String name;           // 供应商名称
    private String contact;        // 联系人（原 teacherName）
    private String phone;          // 联系电话
    private String address;        // 地址
    private Date createTime;
    private Date updateTime;

    public Supplier() {
    }

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public String getSupplierNo() { return supplierNo; }
    public void setSupplierNo(String supplierNo) { this.supplierNo = supplierNo; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getContact() { return contact; }
    public void setContact(String contact) { this.contact = contact; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public Date getUpdateTime() { return updateTime; }
    public void setUpdateTime(Date updateTime) { this.updateTime = updateTime; }

    @Override
    public String toString() {
        return "Supplier{id=" + id + ", supplierNo='" + supplierNo + "', name='" + name + "'}";
    }
}