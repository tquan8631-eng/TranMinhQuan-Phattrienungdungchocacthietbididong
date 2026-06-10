package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.ProductSupplier;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface ProductSupplierRepository extends JpaRepository<ProductSupplier, UUID> {

}