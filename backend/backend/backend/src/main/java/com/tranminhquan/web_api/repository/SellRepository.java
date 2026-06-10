package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.Sell;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface SellRepository extends JpaRepository<Sell, UUID> {

}