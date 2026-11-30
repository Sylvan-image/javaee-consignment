package com.example.consignment.mapper;

import com.example.consignment.entity.ProductImage;
import org.apache.ibatis.annotations.Param;

import java.util.List;

public interface ProductImageMapper {

    int insert(ProductImage image);

    List<ProductImage> selectByProductId(@Param("productId") Long productId);

    int logicalDeleteByProductId(@Param("productId") Long productId);
}
