package com.tranminhquan.web_api.service.impl;

import com.tranminhquan.web_api.dto.CategoryResponse;
import com.tranminhquan.web_api.entity.Category;
import com.tranminhquan.web_api.repository.CategoryRepository;
import com.tranminhquan.web_api.service.CategoryService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class CategoryServiceImpl implements CategoryService {

    private final CategoryRepository categoryRepository;

    @Override
    public List<CategoryResponse> getRootCategories() {
        return categoryRepository.findByParentIsNullAndActiveTrue()
                .stream()
                .map(this::toResponse)
                .toList();
    }

    @Override
    public List<CategoryResponse> getChildren(UUID parentId) {
        return categoryRepository.findByParentIdAndActiveTrue(parentId)
                .stream()
                .map(this::toResponse)
                .toList();
    }

    private CategoryResponse toResponse(Category category) {
        return CategoryResponse.builder()
                .id(category.getId())
                .parentId(category.getParent() != null ? category.getParent().getId() : null)
                .categoryName(category.getCategoryName())
                .categoryDescription(category.getCategoryDescription())
                .icon(category.getIcon())
                .image(category.getImage())
                .placeholder(category.getPlaceholder())
                .build();
    }
}