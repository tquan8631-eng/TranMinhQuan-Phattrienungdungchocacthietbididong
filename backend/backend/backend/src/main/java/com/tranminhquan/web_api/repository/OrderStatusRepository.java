package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.OrderStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface OrderStatusRepository extends JpaRepository<OrderStatus, UUID> {

}