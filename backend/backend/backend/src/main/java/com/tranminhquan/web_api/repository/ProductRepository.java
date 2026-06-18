package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.Product;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface ProductRepository extends JpaRepository<Product, Long> {

    Optional<Product> findBySlug(String slug);

    boolean existsBySlug(String slug);

    @Query("""
            SELECT p
            FROM Product p
            JOIN p.tags t
            WHERE t.tagName = :tagName
            """)
    List<Product> findByTagName(@Param("tagName") String tagName);
}