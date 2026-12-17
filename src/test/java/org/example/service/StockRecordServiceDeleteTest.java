package org.example.service;

import org.example.entity.StockRecord;
import org.example.mapper.ProductMapper;
import org.example.mapper.StockRecordMapper;
import org.example.service.impl.StockRecordServiceImpl;
import org.junit.Before;
import org.junit.Test;

import java.lang.reflect.Field;
import java.lang.reflect.Proxy;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;
import static org.junit.Assert.fail;

/**
 * 删除出入库单的反向调账逻辑单元测试（不连数据库）。
 * 用 JDK 动态代理伪造 Mapper，验证：
 * 1. 删除入库单 → 冲减库存；
 * 2. 入库单对应库存不足 → 拒绝删除，库存与记录都不变；
 * 3. 删除出库单 → 回补库存。
 */
public class StockRecordServiceDeleteTest {

    private StockRecordServiceImpl service;

    private final Map<Integer, Integer> stockStore = new HashMap<>();
    private final Map<Integer, StockRecord> recordStore = new HashMap<>();
    private final AtomicInteger deleteCalls = new AtomicInteger();

    @Before
    public void setUp() throws Exception {
        stockStore.put(1, 10);
        stockStore.put(2, 3);
        recordStore.put(100, record(100, 1, StockRecord.TYPE_IN, 5));
        recordStore.put(101, record(101, 2, StockRecord.TYPE_IN, 5));
        recordStore.put(102, record(102, 1, StockRecord.TYPE_OUT, 4));

        final StockRecordMapper recordMapper = (StockRecordMapper) Proxy.newProxyInstance(
                getClass().getClassLoader(),
                new Class[]{StockRecordMapper.class},
                (proxy, method, args) -> {
                    switch (method.getName()) {
                        case "selectStockRecordById":
                            return recordStore.get(args[0]);
                        case "deleteStockRecordById":
                            deleteCalls.incrementAndGet();
                            return recordStore.remove(args[0]) != null ? 1 : 0;
                        default:
                            throw new UnsupportedOperationException(method.getName());
                    }
                });

        final ProductMapper productMapper = (ProductMapper) Proxy.newProxyInstance(
                getClass().getClassLoader(),
                new Class[]{ProductMapper.class},
                (proxy, method, args) -> {
                    switch (method.getName()) {
                        case "decreaseStock": {
                            int id = (Integer) args[0];
                            int quantity = (Integer) args[1];
                            int stock = stockStore.getOrDefault(id, 0);
                            if (stock < quantity) {
                                return 0;
                            }
                            stockStore.put(id, stock - quantity);
                            return 1;
                        }
                        case "increaseStock": {
                            int id = (Integer) args[0];
                            int quantity = (Integer) args[1];
                            if (!stockStore.containsKey(id)) {
                                return 0;
                            }
                            stockStore.put(id, stockStore.get(id) + quantity);
                            return 1;
                        }
                        default:
                            throw new UnsupportedOperationException(method.getName());
                    }
                });

        service = new StockRecordServiceImpl();
        inject(service, "stockRecordMapper", recordMapper);
        inject(service, "productMapper", productMapper);
    }

    private static StockRecord record(int id, int productId, int type, int quantity) {
        StockRecord r = new StockRecord();
        r.setId(id);
        r.setProductId(productId);
        r.setType(type);
        r.setQuantity(quantity);
        return r;
    }

    private static void inject(Object target, String fieldName, Object value) throws Exception {
        Field field = target.getClass().getDeclaredField(fieldName);
        field.setAccessible(true);
        field.set(target, value);
    }

    @Test
    public void deleteInboundShouldReverseStock() {
        assertTrue(service.deleteRecord(100));
        assertEquals(Integer.valueOf(5), stockStore.get(1)); // 10 - 5
        assertNull(recordStore.get(100));
        assertEquals(1, deleteCalls.get());
    }

    @Test
    public void deleteInboundShouldBeRejectedWhenStockInsufficient() {
        try {
            service.deleteRecord(101); // 入库 5，但商品 2 当前库存只有 3
            fail("库存不足时应拒绝删除入库单");
        } catch (IllegalArgumentException e) {
            assertEquals("库存不足，无法删除该入库单", e.getMessage());
        }
        assertEquals(Integer.valueOf(3), stockStore.get(2)); // 库存未被扣减
        assertNotNull(recordStore.get(101));                 // 记录未被删除
        assertEquals(0, deleteCalls.get());                  // 没有执行 DELETE
    }

    @Test
    public void deleteOutboundShouldRestoreStock() {
        assertTrue(service.deleteRecord(102));
        assertEquals(Integer.valueOf(14), stockStore.get(1)); // 10 + 4
        assertNull(recordStore.get(102));
    }
}
