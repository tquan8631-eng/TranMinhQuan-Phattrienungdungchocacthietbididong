package com.tranminhquan.web_api.controller;

import com.tranminhquan.web_api.dto.HomeProductResponse;
import com.tranminhquan.web_api.entity.Product;
import com.tranminhquan.web_api.repository.ProductRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/home")
@RequiredArgsConstructor
@CrossOrigin("*")
public class HomeController {

    private final ProductRepository productRepository;

    @GetMapping
    public Map<String, List<HomeProductResponse>> home() {
        List<Product> products = productRepository.findAll();

        return Map.of(
                "newProducts", mapProducts(products),
                "saleProducts", mapProducts(products)
        );
    }

    private List<HomeProductResponse> mapProducts(List<Product> products) {
        return products.stream()
                .map(p -> new HomeProductResponse(
                        p.getId(),
                        p.getSlug(),
                        p.getProductName(),
                        p.getSalePrice(),
                        p.getComparePrice(),
                        p.getShortDescription(),
                        p.getImage()
                ))
                .toList();
    }
}