package org.example.service;

import org.example.entity.Product;

import java.util.List;
import java.util.Map;

public interface ProductService {

    boolean addProduct(Product product);

    boolean deleteProduct(Integer id);

    boolean updateProduct(Product product);

    Product getProductById(Integer id);

    Product getProductBySku(String skuNo);

    List<Product> getAllProducts();

    List<Product> searchProducts(String keyword);

    boolean deleteProducts(List<Integer> ids);

    // dashboard 统计
    int countAll();

    int sumStock();

    int countLowStock();

    List<Product> listLowStock(int limit);

    List<Map<String, Object>> categoryStock();
}