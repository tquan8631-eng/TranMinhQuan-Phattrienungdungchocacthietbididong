package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.ProductShippingInfo;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface ProductShippingInfoRepository extends JpaRepository<ProductShippingInfo, UUID> {

}