package org.example.service.impl;

import org.example.entity.Product;
import org.example.mapper.ProductMapper;
import org.example.service.ProductService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@Service
@Transactional(rollbackFor = Exception.class)
public class ProductServiceImpl implements ProductService {

    private static final Logger logger = LoggerFactory.getLogger(ProductServiceImpl.class);

    @Autowired
    private ProductMapper productMapper;

    @Override
    public boolean addProduct(Product product) {
        if (product == null || !StringUtils.hasText(product.getSkuNo())) {
            logger.warn("添加商品失败：信息为空或编码为空");
            return false;
        }
        if (productMapper.selectProductBySku(product.getSkuNo()) != null) {
            logger.warn("添加商品失败：编码 {} 已存在", product.getSkuNo());
            return false;
        }
        // 兜底默认值，避免前端漏填导致 NULL
        if (product.getPrice() == null) product.setPrice(BigDecimal.ZERO);
        if (product.getStock() == null) product.setStock(0);
        if (product.getMinStock() == null) product.setMinStock(10);
        int result = productMapper.insertProduct(product);
        logger.info("添加商品成功：{}", product.getName());
        return result > 0;
    }

    @Override
    public boolean deleteProduct(Integer id) {
        if (id == null || id <= 0) return false;
        return productMapper.deleteProductById(id) > 0;
    }

    @Override
    public boolean updateProduct(Product product) {
        if (product == null || product.getId() == null) return false;
        return productMapper.updateProduct(product) > 0;
    }

    @Override
    public Product getProductById(Integer id) {
        if (id == null || id <= 0) return null;
        return productMapper.selectProductById(id);
    }

    @Override
    public Product getProductBySku(String skuNo) {
        if (!StringUtils.hasText(skuNo)) return null;
        return productMapper.selectProductBySku(skuNo);
    }

    @Override
    public List<Product> getAllProducts() {
        return productMapper.selectAllProducts();
    }

    @Override
    public List<Product> searchProducts(String keyword) {
        return productMapper.searchProducts(keyword == null ? null : keyword.trim());
    }

    @Override
    public boolean deleteProducts(List<Integer> ids) {
        if (ids == null || ids.isEmpty()) return false;
        return productMapper.deleteProducts(ids) > 0;
    }

    @Override
    public int countAll() {
        return productMapper.countAll();
    }

    @Override
    public int sumStock() {
        return productMapper.sumStock();
    }

    @Override
    public int countLowStock() {
        return productMapper.countLowStock();
    }

    @Override
    public List<Product> listLowStock(int limit) {
        return productMapper.selectLowStock(limit);
    }

    @Override
    public List<Map<String, Object>> categoryStock() {
        return productMapper.selectCategoryStock();
    }
}