package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.StaffAccount;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

public interface StaffAccountRepository extends JpaRepository<StaffAccount, UUID> {

    Optional<StaffAccount> findByEmail(String email);

    boolean existsByEmail(String email);
}