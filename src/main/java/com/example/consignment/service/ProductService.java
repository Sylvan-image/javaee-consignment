package com.example.consignment.service;

import com.example.consignment.entity.Brand;
import com.example.consignment.entity.Category;
import com.example.consignment.entity.Product;
import com.example.consignment.entity.ProductImage;
import com.example.consignment.entity.ProductQuery;
import com.github.pagehelper.PageInfo;

import java.util.List;

public interface ProductService {

    PageInfo<Product> listPage(ProductQuery query, int pageNum, int pageSize);

    Product getById(Long id);

    void add(Product product);

    void update(Product product);

    void delete(Long id);

    List<Brand> listBrands();

    List<Category> listCategories();

    void saveMainImage(Long productId, String imageUrl);

    List<ProductImage> listImages(Long productId);
}
