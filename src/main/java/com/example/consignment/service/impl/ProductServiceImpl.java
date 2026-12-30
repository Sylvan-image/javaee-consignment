package com.example.consignment.service.impl;

import com.example.consignment.entity.Brand;
import com.example.consignment.entity.Category;
import com.example.consignment.entity.Product;
import com.example.consignment.entity.ProductImage;
import com.example.consignment.entity.ProductQuery;
import com.example.consignment.mapper.CategoryMapper;
import com.example.consignment.mapper.ProductImageMapper;
import com.example.consignment.mapper.ProductMapper;
import com.example.consignment.service.BrandService;
import com.example.consignment.service.ProductService;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class ProductServiceImpl implements ProductService {

    private final ProductMapper productMapper;
    private final ProductImageMapper productImageMapper;
    private final BrandService brandService;
    private final CategoryMapper categoryMapper;

    @Autowired
    public ProductServiceImpl(ProductMapper productMapper, ProductImageMapper productImageMapper,
                              BrandService brandService, CategoryMapper categoryMapper) {
        this.productMapper = productMapper;
        this.productImageMapper = productImageMapper;
        this.brandService = brandService;
        this.categoryMapper = categoryMapper;
    }

    @Override
    public PageInfo<Product> listPage(ProductQuery query, int pageNum, int pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        return new PageInfo<>(productMapper.selectByCondition(query));
    }

    @Override
    public Product getById(Long id) {
        return productMapper.selectById(id);
    }

    @Override
    @Transactional
    public void add(Product product) {
        productMapper.insert(product);
    }

    @Override
    @Transactional
    public void update(Product product) {
        if (productMapper.update(product) == 0) {
            throw new IllegalArgumentException("商品不存在");
        }
    }

    @Override
    @Transactional
    public void delete(Long id) {
        if (productMapper.logicalDelete(id) == 0) {
            throw new IllegalArgumentException("商品不存在");
        }
    }

    @Override
    public List<Brand> listBrands() {
        return brandService.listAll();
    }

    @Override
    public List<Category> listCategories() {
        return categoryMapper.selectAll();
    }

    @Override
    @Transactional
    public void saveMainImage(Long productId, String imageUrl) {
        if (productId == null || imageUrl == null || imageUrl.trim().isEmpty()) {
            return;
        }
        productImageMapper.logicalDeleteByProductId(productId);
        ProductImage image = new ProductImage();
        image.setProductId(productId);
        image.setImageUrl(imageUrl.trim());
        image.setIsMain(1);
        image.setSortNo(1);
        productImageMapper.insert(image);
    }

    @Override
    public List<ProductImage> listImages(Long productId) {
        return productImageMapper.selectByProductId(productId);
    }
}
