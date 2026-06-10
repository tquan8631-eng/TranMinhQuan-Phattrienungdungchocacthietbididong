package com.tranminhquan.web_api.dto;

import lombok.*;

import java.util.UUID;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CategoryResponse {

    private UUID id;

    private UUID parentId;

    private String categoryName;

    private String categoryDescription;

    private String icon;

    private String image;

    private String placeholder;
}