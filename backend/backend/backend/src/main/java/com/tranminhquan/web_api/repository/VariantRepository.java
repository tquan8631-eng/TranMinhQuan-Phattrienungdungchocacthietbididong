package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.Variant;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface VariantRepository extends JpaRepository<Variant, UUID> {

}