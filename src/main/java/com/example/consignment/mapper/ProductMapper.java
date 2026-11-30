package com.example.consignment.mapper;

import com.example.consignment.entity.Product;
import com.example.consignment.entity.ProductQuery;

import java.util.List;

public interface ProductMapper {

    List<Product> selectByCondition(ProductQuery query);

    Product selectById(Long id);

    int insert(Product product);

    int update(Product product);

    int logicalDelete(Long id);
}
