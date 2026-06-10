package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.ProductTag;
import com.tranminhquan.web_api.entity.ProductTagId;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ProductTagRepository extends JpaRepository<ProductTag, ProductTagId> {
}