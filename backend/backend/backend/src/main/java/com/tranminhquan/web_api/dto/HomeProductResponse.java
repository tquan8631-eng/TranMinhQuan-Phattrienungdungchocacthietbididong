package com.tranminhquan.web_api.dto;

import lombok.AllArgsConstructor;
import lombok.Data;

import java.math.BigDecimal;

@Data
@AllArgsConstructor
public class HomeProductResponse {

    private Long id;

    private String slug;

    private String productName;

    private BigDecimal salePrice;

    private BigDecimal comparePrice;

    private String shortDescription;

    private String imageUrl;
}