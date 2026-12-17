package org.example.mapper;

import org.apache.ibatis.annotations.Param;
import org.example.entity.Supplier;

import java.util.List;

public interface SupplierMapper {

    int insertSupplier(Supplier supplier);

    int deleteSupplierById(@Param("id") Integer id);

    int updateSupplier(Supplier supplier);

    Supplier selectSupplierById(@Param("id") Integer id);

    Supplier selectSupplierByNo(@Param("supplierNo") String supplierNo);

    List<Supplier> selectAllSuppliers();

    List<Supplier> searchSuppliers(@Param("keyword") String keyword);

    int deleteSuppliers(@Param("ids") List<Integer> ids);
}