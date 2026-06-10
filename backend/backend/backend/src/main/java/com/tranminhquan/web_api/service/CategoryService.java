package com.tranminhquan.web_api.service;

import com.tranminhquan.web_api.dto.CategoryResponse;

import java.util.List;
import java.util.UUID;

public interface CategoryService {

    List<CategoryResponse> getRootCategories();

    List<CategoryResponse> getChildren(UUID parentId);
}