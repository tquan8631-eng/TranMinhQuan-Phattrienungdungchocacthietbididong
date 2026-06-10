package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.AttributeValue;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface AttributeValueRepository extends JpaRepository<AttributeValue, UUID> {

}