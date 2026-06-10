package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.ShippingZone;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface ShippingZoneRepository extends JpaRepository<ShippingZone, UUID> {

}