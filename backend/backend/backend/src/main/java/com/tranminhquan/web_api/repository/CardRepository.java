package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.Card;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface CardRepository extends JpaRepository<Card, UUID> {

}