package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.Order;
import org.springframework.data.jpa.repository.JpaRepository;

public interface OrderRepository extends JpaRepository<Order, String> {

}