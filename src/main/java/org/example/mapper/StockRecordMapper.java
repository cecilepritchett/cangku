package org.example.mapper;

import org.apache.ibatis.annotations.Param;
import org.example.entity.StockRecord;

import java.math.BigDecimal;
import java.util.List;

public interface StockRecordMapper {

    int insertStockRecord(StockRecord record);

    int deleteStockRecordById(@Param("id") Integer id);

    int deleteStockRecords(@Param("ids") List<Integer> ids);

    StockRecord selectStockRecordById(@Param("id") Integer id);

    /** 多条件查询（商品关键字 / 类型 / 供应商），动态 SQL */
    List<StockRecord> searchRecords(@Param("keyword") String keyword,
                                    @Param("type") Integer type,
                                    @Param("supplierId") Integer supplierId);

    /** 按类型统计金额合计（1入库 / 2出库） */
    BigDecimal sumAmountByType(@Param("type") Integer type);
}