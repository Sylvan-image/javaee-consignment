package com.example.consignment.service;

import com.example.consignment.entity.Brand;
import com.github.pagehelper.PageInfo;

import java.util.List;

public interface BrandService {

    List<Brand> listAll();

    PageInfo<Brand> listPage(int pageNum, int pageSize);

    Brand getById(Long id);

    void add(Brand brand);

    void update(Brand brand);

    void delete(Long id);
}
