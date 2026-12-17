package org.example.entity;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

/**
 * 出入库记录（对应原 student_course 中间表的位置）
 * type: 1=入库, 2=出库
 */
public class StockRecord implements Serializable {

    private static final long serialVersionUID = 1L;

    public static final int TYPE_IN = 1;
    public static final int TYPE_OUT = 2;

    private Integer id;
    private Integer productId;       // 商品ID（原 studentId）
    private Integer supplierId;      // 供应商ID（原 courseId）
    private Integer type;            // 1入库 / 2出库
    private Integer quantity;        // 数量（原 score 的位置）
    private BigDecimal unitPrice;    // 单价
    private BigDecimal amount;       // 金额 = 数量 * 单价
    private String operator;         // 经办人
    private Date createTime;

    // 关联查询字段（非数据库字段）
    private String productName;
    private String skuNo;
    private String supplierName;

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public Integer getProductId() { return productId; }
    public void setProductId(Integer productId) { this.productId = productId; }

    public Integer getSupplierId() { return supplierId; }
    public void setSupplierId(Integer supplierId) { this.supplierId = supplierId; }

    public Integer getType() { return type; }
    public void setType(Integer type) { this.type = type; }

    public Integer getQuantity() { return quantity; }
    public void setQuantity(Integer quantity) { this.quantity = quantity; }

    public BigDecimal getUnitPrice() { return unitPrice; }
    public void setUnitPrice(BigDecimal unitPrice) { this.unitPrice = unitPrice; }

    public BigDecimal getAmount() { return amount; }
    public void setAmount(BigDecimal amount) { this.amount = amount; }

    public String getOperator() { return operator; }
    public void setOperator(String operator) { this.operator = operator; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }

    public String getSkuNo() { return skuNo; }
    public void setSkuNo(String skuNo) { this.skuNo = skuNo; }

    public String getSupplierName() { return supplierName; }
    public void setSupplierName(String supplierName) { this.supplierName = supplierName; }
}