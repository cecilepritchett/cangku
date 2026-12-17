package org.example.service;

import org.example.entity.Supplier;

import java.util.List;

public interface SupplierService {

    boolean addSupplier(Supplier supplier);

    boolean deleteSupplier(Integer id);

    boolean updateSupplier(Supplier supplier);

    Supplier getSupplierById(Integer id);

    List<Supplier> getAllSuppliers();

    List<Supplier> searchSuppliers(String keyword);

    boolean deleteSuppliers(List<Integer> ids);
}