package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.ShippingRate;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface ShippingRateRepository extends JpaRepository<ShippingRate, UUID> {

}