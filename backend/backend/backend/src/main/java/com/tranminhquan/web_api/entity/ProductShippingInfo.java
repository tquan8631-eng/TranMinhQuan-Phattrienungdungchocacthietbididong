package com.tranminhquan.web_api.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.util.UUID;

@Entity
@Table(name = "product_shipping_info")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProductShippingInfo {

    @Id
    @GeneratedValue
    @Column(columnDefinition = "UUID")
    private UUID id;

    @OneToOne
    @JoinColumn(name = "product_id")
    private Product product;

    private BigDecimal weight;

    @Column(name = "weight_unit")
    private String weightUnit;

    private BigDecimal volume;

    @Column(name = "volume_unit")
    private String volumeUnit;

    @Column(name = "dimension_width")
    private BigDecimal dimensionWidth;

    @Column(name = "dimension_height")
    private BigDecimal dimensionHeight;

    @Column(name = "dimension_depth")
    private BigDecimal dimensionDepth;

    @Column(name = "dimension_unit")
    private String dimensionUnit;
}