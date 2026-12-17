package org.example.controller;

import org.example.entity.StockRecord;
import org.example.entity.SysUser;
import org.example.service.ProductService;
import org.example.service.StockRecordService;
import org.example.service.SupplierService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpSession;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/stock")
public class StockRecordController {

    private static final Logger logger = LoggerFactory.getLogger(StockRecordController.class);

    @Autowired
    private StockRecordService stockRecordService;

    @Autowired
    private ProductService productService;

    @Autowired
    private SupplierService supplierService;

    // 出入库记录列表页
    @GetMapping("/list")
    public String listPage(Model model) {
        model.addAttribute("suppliers", supplierService.getAllSuppliers());
        return "stock/record";
    }

    // 新建出入库单页
    @GetMapping("/create")
    public String createPage(Model model) {
        model.addAttribute("products", productService.getAllProducts());
        model.addAttribute("suppliers", supplierService.getAllSuppliers());
        return "stock/create";
    }

    // 多条件查询记录
    @GetMapping("/list/data")
    @ResponseBody
    public Map<String, Object> listData(@RequestParam(required = false) String keyword,
                                        @RequestParam(required = false) Integer type,
                                        @RequestParam(required = false) Integer supplierId) {
        Map<String, Object> result = new HashMap<>();
        try {
            result.put("code", 0);
            result.put("data", stockRecordService.searchRecords(keyword, type, supplierId));
        } catch (Exception e) {
            logger.error("查询出入库记录失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    // 新增出入库单（事务：调库存 + 写记录）
    @PostMapping("/add")
    @ResponseBody
    public Map<String, Object> add(StockRecord record, HttpSession session) {
        Map<String, Object> result = new HashMap<>();
        try {
            SysUser user = (SysUser) session.getAttribute("user");
            if (user != null) {
                record.setOperator(user.getName());
            }
            boolean success = stockRecordService.addRecord(record);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "操作成功" : "操作失败");
        } catch (IllegalArgumentException e) {
            // 业务校验失败（如库存不足），转友好提示
            result.put("code", 0);
            result.put("msg", e.getMessage());
        } catch (Exception e) {
            logger.error("出入库失败", e);
            result.put("code", -1);
            result.put("msg", "系统异常：" + e.getMessage());
        }
        return result;
    }

    @PostMapping("/delete/{id}")
    @ResponseBody
    public Map<String, Object> delete(@PathVariable Integer id) {
        Map<String, Object> result = new HashMap<>();
        try {
            boolean success = stockRecordService.deleteRecord(id);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "删除成功（已同时冲销库存）" : "删除失败");
        } catch (IllegalArgumentException e) {
            // 业务校验失败（如删入库单时库存不足），转友好提示
            result.put("code", 0);
            result.put("msg", e.getMessage());
        } catch (Exception e) {
            logger.error("删除记录失败", e);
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
            boolean success = stockRecordService.deleteRecords(ids);
            result.put("code", success ? 1 : 0);
            result.put("msg", success ? "批量删除成功（已同时冲销库存）" : "批量删除失败");
        } catch (IllegalArgumentException e) {
            // 任意一条冲销失败整批回滚，把原因返回给前端
            result.put("code", 0);
            result.put("msg", e.getMessage());
        } catch (Exception e) {
            logger.error("批量删除记录失败", e);
            result.put("code", -1);
            result.put("msg", e.getMessage());
        }
        return result;
    }

    // dashboard 统计数据
    @GetMapping("/stats")
    @ResponseBody
    public Map<String, Object> stats() {
        Map<String, Object> result = new HashMap<>();
        try {
            Map<String, Object> data = new HashMap<>();
            data.put("productCount", productService.countAll());
            data.put("totalStock", productService.sumStock());
            data.put("lowStockCount", productService.countLowStock());
            data.put("inAmount", stockRecordService.sumAmountByType(StockRecord.TYPE_IN));
            data.put("outAmount", stockRecordService.sumAmountByType(StockRecord.TYPE_OUT));
            data.put("categoryStock", productService.categoryStock());
            data.put("lowStockList", productService.listLowStock(5));
            result.put("code", 0);
            result.put("data", data);
        } catch (Exception e) {
            logger.error("查询统计失败", e);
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