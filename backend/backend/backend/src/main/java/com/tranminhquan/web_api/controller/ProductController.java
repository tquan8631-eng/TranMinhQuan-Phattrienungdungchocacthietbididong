package com.tranminhquan.web_api.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/products")
@RequiredArgsConstructor
@CrossOrigin("*")
public class ProductController {

    private final JdbcTemplate jdbcTemplate;

    // ─────────────────────────────────────────────────────────────────────
    // Lấy chi tiết 1 sản phẩm
    // Flutter gọi: GET /api/products/{id}/dto
    // ─────────────────────────────────────────────────────────────────────
    @GetMapping("/{productId}/dto")
    public Map<String, Object> getProductById(@PathVariable Long productId) {
        return jdbcTemplate.queryForObject(
                """
                SELECT
                    p.id,
                    p.product_name,
                    p.slug,
                    p.sale_price,
                    p.compare_price,
                    p.quantity,
                    p.short_description,
                    p.product_description,
                    p.image,
                    p.published,
                    p.sku
                FROM products p
                WHERE p.id = ?
                """,
                (rs, rowNum) -> mapProduct(rs),
                productId
        );
    }

    // ─────────────────────────────────────────────────────────────────────
    // Lấy sản phẩm theo category
    //
    // includeChildren = false:
    //   Bấm Tops / Shirts & Blouses...
    //   => chỉ lấy sản phẩm thuộc category đó
    //
    // includeChildren = true:
    //   Bấm VIEW ALL ITEMS ở category cấp 2
    //   => lấy sản phẩm thuộc category cấp 2 + category con cấp 3
    //
    // Flutter gọi:
    // GET /api/products/category/{categoryId}?includeChildren=true
    // GET /api/products/category/{categoryId}?includeChildren=false
    // ─────────────────────────────────────────────────────────────────────
    @GetMapping("/category/{categoryId}")
    public List<Map<String, Object>> getProductsByCategory(
            @PathVariable Long categoryId,
            @RequestParam(defaultValue = "false") boolean includeChildren
    ) {
        if (includeChildren) {
            return getProductsByCategoryIncludeChildren(categoryId);
        }

        return jdbcTemplate.query(
                """
                SELECT DISTINCT
                    p.id,
                    p.product_name,
                    p.slug,
                    p.sale_price,
                    p.compare_price,
                    p.quantity,
                    p.short_description,
                    p.product_description,
                    p.image,
                    p.published,
                    p.sku
                FROM products p
                JOIN product_categories pc ON pc.product_id = p.id
                WHERE pc.category_id = ?
                  AND COALESCE(p.published, TRUE) = TRUE
                ORDER BY p.id
                """,
                (rs, rowNum) -> mapProduct(rs),
                categoryId
        );
    }

    private List<Map<String, Object>> getProductsByCategoryIncludeChildren(Long categoryId) {
        List<Long> categoryIds = new ArrayList<>();
        categoryIds.add(categoryId);

        List<Long> childrenIds = jdbcTemplate.queryForList(
                """
                SELECT id
                FROM categories
                WHERE parent_id = ?
                  AND COALESCE(active, TRUE) = TRUE
                ORDER BY id
                """,
                Long.class,
                categoryId
        );

        categoryIds.addAll(childrenIds);

        String placeholders = String.join(
                ",",
                categoryIds.stream().map(id -> "?").toList()
        );

        return jdbcTemplate.query(
                """
                SELECT DISTINCT
                    p.id,
                    p.product_name,
                    p.slug,
                    p.sale_price,
                    p.compare_price,
                    p.quantity,
                    p.short_description,
                    p.product_description,
                    p.image,
                    p.published,
                    p.sku
                FROM products p
                JOIN product_categories pc ON pc.product_id = p.id
                WHERE pc.category_id IN (%s)
                  AND COALESCE(p.published, TRUE) = TRUE
                ORDER BY p.id
                """.formatted(placeholders),
                (rs, rowNum) -> mapProduct(rs),
                categoryIds.toArray()
        );
    }

    // ─────────────────────────────────────────────────────────────────────
    // Cập nhật tag NEW / SALE cho sản phẩm
    // PUT /api/products/{productId}/tag
    // body: { "tagName": "NEW" }
    // ─────────────────────────────────────────────────────────────────────
    @PutMapping("/{productId}/tag")
    public Map<String, Object> updateProductTag(
            @PathVariable Long productId,
            @RequestBody Map<String, String> body
    ) {
        String tagName = body.get("tagName");

        Long tagId = jdbcTemplate.queryForObject(
                "SELECT id FROM tags WHERE LOWER(tag_name) = LOWER(?)",
                Long.class,
                tagName
        );

        jdbcTemplate.update(
                "DELETE FROM product_tags WHERE product_id = ?",
                productId
        );

        jdbcTemplate.update(
                "INSERT INTO product_tags(product_id, tag_id) VALUES (?, ?)",
                productId,
                tagId
        );

        return Map.of(
                "message", "Cập nhật tag thành công",
                "productId", productId,
                "tagName", tagName
        );
    }

    private Map<String, Object> mapProduct(java.sql.ResultSet rs) throws java.sql.SQLException {
        Long id = rs.getLong("id");
        String productName = rs.getString("product_name");
        String slug = rs.getString("slug");
        BigDecimal salePrice = rs.getBigDecimal("sale_price");
        BigDecimal comparePrice = rs.getBigDecimal("compare_price");
        Integer quantity = rs.getInt("quantity");
        String shortDescription = rs.getString("short_description");
        String productDescription = rs.getString("product_description");
        String image = rs.getString("image");
        Boolean published = rs.getBoolean("published");
        String sku = rs.getString("sku");

        Integer discountPercent = null;

        if (comparePrice != null
                && salePrice != null
                && comparePrice.compareTo(BigDecimal.ZERO) > 0
                && comparePrice.compareTo(salePrice) > 0) {
            discountPercent = comparePrice
                    .subtract(salePrice)
                    .multiply(BigDecimal.valueOf(100))
                    .divide(comparePrice, 0, java.math.RoundingMode.HALF_UP)
                    .intValue();
        }

        return Map.ofEntries(
                Map.entry("id", id),
                Map.entry("productName", productName),
                Map.entry("slug", slug == null ? "" : slug),
                Map.entry("salePrice", salePrice == null ? BigDecimal.ZERO : salePrice),
                Map.entry("comparePrice", comparePrice == null ? BigDecimal.ZERO : comparePrice),
                Map.entry("quantity", quantity == null ? 0 : quantity),
                Map.entry("shortDescription", shortDescription == null ? "" : shortDescription),
                Map.entry("productDescription", productDescription == null ? "" : productDescription),
                Map.entry("image", image == null ? "" : image),
                Map.entry("imageUrl", image == null ? "" : image),
                Map.entry("thumbnailUrl", image == null ? "" : image),
                Map.entry("published", published),
                Map.entry("sku", sku == null ? "" : sku),
                Map.entry("discountPercent", discountPercent)
        );
    }
}