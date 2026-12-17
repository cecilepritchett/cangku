package org.example.controller;

import org.example.entity.Product;
import org.example.service.ProductService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/product")
public class ProductController {

    private static final Logger logger = LoggerFactory.getLogger(ProductController.class);

    @Autowired
    private ProductService productService;

    @GetMapping("/list")
    public String listPage() {
        return "product/list";
    }

    @GetMapping("/add")
    public String addPage() {
        return "product/add";
    }

    @GetMapping("/update/{id}")
    public String updatePage(@PathVariable Integer id, Model model) {
        model.addAttribute("product", productService.getProductById(id));
        return "product/update";
    }

    @GetMapping("/all")
    @ResponseBody
    public Map<String, Object> getAll() {
        Map<String, Object> result = new HashMap<>();
        try {
            result.put("code", 0);
            result.put("data", productService.getAllProducts());
        } catch (Exception e) {
            logger.error("查询所有商品失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @GetMapping("/search")
    @ResponseBody
    public Map<String, Object> search(@RequestParam(required = false) String keyword) {
        Map<String, Object> result = new HashMap<>();
        try {
            result.put("code", 0);
            result.put("data", productService.searchProducts(keyword));
        } catch (Exception e) {
            logger.error("搜索商品失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @PostMapping("/add")
    @ResponseBody
    public Map<String, Object> add(Product product) {
        Map<String, Object> result = new HashMap<>();
        try {
            boolean success = productService.addProduct(product);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "添加成功" : "商品编码已存在或信息不完整");
        } catch (Exception e) {
            logger.error("添加商品失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @PostMapping("/update")
    @ResponseBody
    public Map<String, Object> update(Product product) {
        Map<String, Object> result = new HashMap<>();
        try {
            boolean success = productService.updateProduct(product);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "更新成功" : "更新失败");
        } catch (Exception e) {
            logger.error("更新商品失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @PostMapping("/delete/{id}")
    @ResponseBody
    public Map<String, Object> delete(@PathVariable Integer id) {
        Map<String, Object> result = new HashMap<>();
        try {
            boolean success = productService.deleteProduct(id);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "删除成功" : "删除失败");
        } catch (Exception e) {
            logger.error("删除商品失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    @PostMapping("/delete/batch")
    @ResponseBody
    public Map<String, Object> deleteBatch(@RequestParam("ids") String idsStr) {
        Map<String, Object> result = new HashMap<>();
        try {
            List<Integer> ids = parseIds(idsStr);
            if (ids.isEmpty()) {
                result.put("code", 0);
                result.put("msg", "请选择要删除的记录");
                return result;
            }
            boolean success = productService.deleteProducts(ids);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "批量删除成功" : "批量删除失败");
        } catch (Exception e) {
            logger.error("批量删除商品失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    private List<Integer> parseIds(String idsStr) {
        List<Integer> ids = new ArrayList<>();
        if (idsStr == null || idsStr.trim().isEmpty()) return ids;
        for (String id : idsStr.split(",")) {
            String trimmed = id.trim();
            if (!trimmed.isEmpty()) {
                try {
                    ids.add(Integer.parseInt(trimmed));
                } catch (NumberFormatException e) {
                    logger.warn("无效的ID格式：{}", trimmed);
                }
            }
        }
        return ids;
    }
}