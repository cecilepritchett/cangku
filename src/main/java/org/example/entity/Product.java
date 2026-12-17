package org.example.entity;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

/**
 * 商品（对应原 student 表的位置，业务域换成仓储商品）
 */
public class Product implements Serializable {

    private static final long serialVersionUID = 1L;

    private Integer id;
    private String skuNo;          // 商品编码（原 studentNo）
    private String name;           // 商品名称
    private String spec;           // 规格（原 gender）
    private String category;       // 分类（原 major）
    private String unit;           // 计量单位（原 phone）
    private BigDecimal price;      // 单价（金额用 BigDecimal，避免 double 精度丢失）
    private Integer stock;         // 当前库存
    private Integer minStock;      // 库存预警阈值
    private Date createTime;
    private Date updateTime;

    public Product() {
    }

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public String getSkuNo() { return skuNo; }
    public void setSkuNo(String skuNo) { this.skuNo = skuNo; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getSpec() { return spec; }
    public void setSpec(String spec) { this.spec = spec; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public String getUnit() { return unit; }
    public void setUnit(String unit) { this.unit = unit; }

    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }

    public Integer getStock() { return stock; }
    public void setStock(Integer stock) { this.stock = stock; }

    public Integer getMinStock() { return minStock; }
    public void setMinStock(Integer minStock) { this.minStock = minStock; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public Date getUpdateTime() { return updateTime; }
    public void setUpdateTime(Date updateTime) { this.updateTime = updateTime; }

    /** 是否低于预警阈值（供前端 / dashboard 使用） */
    public boolean isLowStock() {
        return stock != null && minStock != null && stock < minStock;
    }

    @Override
    public String toString() {
        return "Product{id=" + id + ", skuNo='" + skuNo + "', name='" + name +
                "', stock=" + stock + ", minStock=" + minStock + '}';
    }
}