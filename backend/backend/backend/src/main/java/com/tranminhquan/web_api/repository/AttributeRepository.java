package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.Attribute;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface AttributeRepository extends JpaRepository<Attribute, UUID> {

}