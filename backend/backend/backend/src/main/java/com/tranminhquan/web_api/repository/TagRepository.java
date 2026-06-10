package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.Tag;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

public interface TagRepository extends JpaRepository<Tag, UUID> {

    Optional<Tag> findByTagName(String tagName);

    boolean existsByTagName(String tagName);
}