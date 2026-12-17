package org.example.mapper;

import org.apache.ibatis.annotations.Param;
import org.example.entity.Product;

import java.util.List;
import java.util.Map;

public interface ProductMapper {

    int insertProduct(Product product);

    int deleteProductById(@Param("id") Integer id);

    int updateProduct(Product product);

    Product selectProductById(@Param("id") Integer id);

    Product selectProductBySku(@Param("skuNo") String skuNo);

    List<Product> selectAllProducts();

    List<Product> searchProducts(@Param("keyword") String keyword);

    int deleteProducts(@Param("ids") List<Integer> ids);

    /** 入库加库存 */
    int increaseStock(@Param("id") Integer id, @Param("quantity") Integer quantity);

    /** 出库减库存：带 stock >= quantity 条件，影响行数为 0 表示库存不足 */
    int decreaseStock(@Param("id") Integer id, @Param("quantity") Integer quantity);

    // ===== dashboard 统计 =====
    int countAll();

    int sumStock();

    int countLowStock();

    List<Product> selectLowStock(@Param("limit") Integer limit);

    List<Map<String, Object>> selectCategoryStock();
}