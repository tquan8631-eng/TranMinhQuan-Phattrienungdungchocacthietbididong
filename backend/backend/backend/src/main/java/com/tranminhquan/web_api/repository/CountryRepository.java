package com.tranminhquan.web_api.repository;

import com.tranminhquan.web_api.entity.Country;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CountryRepository extends JpaRepository<Country, Integer> {

}