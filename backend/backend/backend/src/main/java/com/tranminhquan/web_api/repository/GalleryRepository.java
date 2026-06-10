package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.Gallery;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface GalleryRepository extends JpaRepository<Gallery, UUID> {

}