package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.Slideshow;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface SlideshowRepository extends JpaRepository<Slideshow, UUID> {

}