package org.example.service;

import org.example.entity.StockRecord;

import java.math.BigDecimal;
import java.util.List;

public interface StockRecordService {

    /**
     * 新增出入库单：在同一事务里调整商品库存 + 写入记录。
     * 业务失败（库存不足 / 参数非法）抛 IllegalArgumentException，由 Controller 转友好提示。
     */
    boolean addRecord(StockRecord record);

    boolean deleteRecord(Integer id);

    boolean deleteRecords(List<Integer> ids);

    List<StockRecord> searchRecords(String keyword, Integer type, Integer supplierId);

    BigDecimal sumAmountByType(int type);
}