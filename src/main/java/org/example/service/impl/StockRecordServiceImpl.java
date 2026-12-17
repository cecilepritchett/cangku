package org.example.service.impl;

import org.example.entity.Product;
import org.example.entity.StockRecord;
import org.example.mapper.ProductMapper;
import org.example.mapper.StockRecordMapper;
import org.example.service.StockRecordService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;

/**
 * 出入库核心业务。
 * 关键点：调整库存 + 写入记录必须在同一事务里（@Transactional），
 * 出库用带条件的 UPDATE 防止扣成负数，影响行数为 0 即库存不足 → 抛异常回滚。
 */
@Service
@Transactional(rollbackFor = Exception.class)
public class StockRecordServiceImpl implements StockRecordService {

    private static final Logger logger = LoggerFactory.getLogger(StockRecordServiceImpl.class);

    @Autowired
    private StockRecordMapper stockRecordMapper;

    @Autowired
    private ProductMapper productMapper;

    @Override
    public boolean addRecord(StockRecord record) {
        // 1. 参数校验
        if (record == null || record.getProductId() == null || record.getSupplierId() == null) {
            throw new IllegalArgumentException("请选择商品和供应商");
        }
        if (record.getType() == null
                || (record.getType() != StockRecord.TYPE_IN && record.getType() != StockRecord.TYPE_OUT)) {
            throw new IllegalArgumentException("出入库类型不合法");
        }
        if (record.getQuantity() == null || record.getQuantity() <= 0) {
            throw new IllegalArgumentException("数量必须大于 0");
        }

        Product product = productMapper.selectProductById(record.getProductId());
        if (product == null) {
            throw new IllegalArgumentException("商品不存在");
        }

        // 2. 单价默认取商品档案价；金额 = 数量 * 单价（BigDecimal 精确计算）
        BigDecimal unitPrice = record.getUnitPrice() != null ? record.getUnitPrice() : product.getPrice();
        if (unitPrice == null) unitPrice = BigDecimal.ZERO;
        record.setUnitPrice(unitPrice);
        record.setAmount(unitPrice.multiply(BigDecimal.valueOf(record.getQuantity())));

        // 3. 调整库存（与写记录同事务）
        int affected;
        if (record.getType() == StockRecord.TYPE_IN) {
            affected = productMapper.increaseStock(record.getProductId(), record.getQuantity());
        } else {
            // 出库：UPDATE ... WHERE stock >= quantity，库存不足时影响行数为 0
            affected = productMapper.decreaseStock(record.getProductId(), record.getQuantity());
            if (affected == 0) {
                throw new IllegalArgumentException("库存不足，当前库存：" + product.getStock());
            }
        }
        if (affected == 0) {
            throw new IllegalArgumentException("库存更新失败");
        }

        // 4. 写入出入库记录
        int result = stockRecordMapper.insertStockRecord(record);
        logger.info("出入库成功：type={}, product={}, qty={}", record.getType(), record.getProductId(), record.getQuantity());
        return result > 0;
    }

    @Override
    public boolean deleteRecord(Integer id) {
        if (id == null) {
            throw new IllegalArgumentException("记录不存在");
        }
        StockRecord record = stockRecordMapper.selectStockRecordById(id);
        if (record == null) {
            throw new IllegalArgumentException("记录不存在或已被删除");
        }
        // 删除单据不是简单删流水：同一事务里按类型反向调账
        adjustStockForDelete(record);
        int deleted = stockRecordMapper.deleteStockRecordById(id);
        if (deleted == 0) {
            throw new IllegalArgumentException("记录不存在或已被删除");
        }
        logger.info("删除出入库记录并冲销库存：id={}, type={}, product={}, qty={}",
                id, record.getType(), record.getProductId(), record.getQuantity());
        return true;
    }

    @Override
    public boolean deleteRecords(List<Integer> ids) {
        if (ids == null || ids.isEmpty()) {
            return false;
        }
        // 不直接批量删：逐条复用单条删除（各自冲销库存），全部成功才提交，
        // 任意一条抛异常（如入库单库存不足）→ 整批回滚
        for (Integer id : ids) {
            deleteRecord(id);
        }
        return true;
    }

    /**
     * 删除记录前反向调账：
     * 入库单当时加了库存 → 删除时用条件更新冲减库存，库存不足（货已出掉）则拒绝删除；
     * 出库单当时减了库存 → 删除时回补库存。
     * 抛出的 IllegalArgumentException 会触发事务回滚。
     */
    private void adjustStockForDelete(StockRecord record) {
        if (record.getProductId() == null || record.getQuantity() == null || record.getQuantity() <= 0) {
            throw new IllegalArgumentException("记录数据异常，无法冲销库存");
        }
        int affected;
        if (record.getType() != null && record.getType() == StockRecord.TYPE_IN) {
            // 入库单：当时 stock + quantity，现在要 stock - quantity（WHERE stock >= quantity 防扣成负数）
            affected = productMapper.decreaseStock(record.getProductId(), record.getQuantity());
            if (affected == 0) {
                throw new IllegalArgumentException("库存不足，无法删除该入库单");
            }
        } else if (record.getType() != null && record.getType() == StockRecord.TYPE_OUT) {
            // 出库单：当时 stock - quantity，现在要 stock + quantity 回补
            affected = productMapper.increaseStock(record.getProductId(), record.getQuantity());
            if (affected == 0) {
                throw new IllegalArgumentException("商品不存在，无法回补库存");
            }
        } else {
            throw new IllegalArgumentException("出入库类型不合法，无法冲销库存");
        }
    }

    @Override
    public List<StockRecord> searchRecords(String keyword, Integer type, Integer supplierId) {
        return stockRecordMapper.searchRecords(
                keyword == null ? null : keyword.trim(), type, supplierId);
    }

    @Override
    public BigDecimal sumAmountByType(int type) {
        BigDecimal sum = stockRecordMapper.sumAmountByType(type);
        return sum == null ? BigDecimal.ZERO : sum;
    }
}