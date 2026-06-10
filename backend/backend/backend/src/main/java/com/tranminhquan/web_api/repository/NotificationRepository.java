package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.Notification;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface NotificationRepository extends JpaRepository<Notification, UUID> {

}