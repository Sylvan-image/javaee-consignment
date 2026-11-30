package com.example.consignment.mapper;

import com.example.consignment.entity.Brand;

import java.util.List;

public interface BrandMapper {

    List<Brand> selectAll();

    Brand selectById(Long id);

    int insert(Brand brand);

    int update(Brand brand);

    int logicalDelete(Long id);
}
