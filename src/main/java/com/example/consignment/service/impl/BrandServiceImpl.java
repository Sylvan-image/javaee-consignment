package com.example.consignment.service.impl;

import com.example.consignment.entity.Brand;
import com.example.consignment.mapper.BrandMapper;
import com.example.consignment.service.BrandService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class BrandServiceImpl implements BrandService {

    private final BrandMapper brandMapper;

    @Autowired
    public BrandServiceImpl(BrandMapper brandMapper) {
        this.brandMapper = brandMapper;
    }

    @Override
    public List<Brand> listAll() {
        return brandMapper.selectAll();
    }

    @Override
    public Brand getById(Long id) {
        return brandMapper.selectById(id);
    }
}
