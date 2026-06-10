package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.VariantValue;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface VariantValueRepository extends JpaRepository<VariantValue, UUID> {

}