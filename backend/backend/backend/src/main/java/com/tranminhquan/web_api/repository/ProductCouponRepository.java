package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.ProductCoupon;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface ProductCouponRepository extends JpaRepository<ProductCoupon, UUID> {

}