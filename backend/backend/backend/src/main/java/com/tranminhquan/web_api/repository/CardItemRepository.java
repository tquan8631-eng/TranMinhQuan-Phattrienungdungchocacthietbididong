package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.CardItem;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface CardItemRepository extends JpaRepository<CardItem, UUID> {

}