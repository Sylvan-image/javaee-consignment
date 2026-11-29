package com.example.consignment.service;

import com.example.consignment.entity.Brand;

import java.util.List;

public interface BrandService {

    List<Brand> listAll();

    Brand getById(Long id);
}
