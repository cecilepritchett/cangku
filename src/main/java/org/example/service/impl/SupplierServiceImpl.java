package org.example.service.impl;

import org.example.entity.Supplier;
import org.example.mapper.SupplierMapper;
import org.example.service.SupplierService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.List;

@Service
@Transactional(rollbackFor = Exception.class)
public class SupplierServiceImpl implements SupplierService {

    private static final Logger logger = LoggerFactory.getLogger(SupplierServiceImpl.class);

    @Autowired
    private SupplierMapper supplierMapper;

    @Override
    public boolean addSupplier(Supplier supplier) {
        if (supplier == null || !StringUtils.hasText(supplier.getSupplierNo())) {
            logger.warn("添加供应商失败：信息为空或编号为空");
            return false;
        }
        if (supplierMapper.selectSupplierByNo(supplier.getSupplierNo()) != null) {
            logger.warn("添加供应商失败：编号 {} 已存在", supplier.getSupplierNo());
            return false;
        }
        int result = supplierMapper.insertSupplier(supplier);
        logger.info("添加供应商成功：{}", supplier.getName());
        return result > 0;
    }

    @Override
    public boolean deleteSupplier(Integer id) {
        if (id == null || id <= 0) return false;
        return supplierMapper.deleteSupplierById(id) > 0;
    }

    @Override
    public boolean updateSupplier(Supplier supplier) {
        if (supplier == null || supplier.getId() == null) return false;
        return supplierMapper.updateSupplier(supplier) > 0;
    }

    @Override
    public Supplier getSupplierById(Integer id) {
        if (id == null || id <= 0) return null;
        return supplierMapper.selectSupplierById(id);
    }

    @Override
    public List<Supplier> getAllSuppliers() {
        return supplierMapper.selectAllSuppliers();
    }

    @Override
    public List<Supplier> searchSuppliers(String keyword) {
        return supplierMapper.searchSuppliers(keyword == null ? null : keyword.trim());
    }

    @Override
    public boolean deleteSuppliers(List<Integer> ids) {
        if (ids == null || ids.isEmpty()) return false;
        return supplierMapper.deleteSuppliers(ids) > 0;
    }
}