package com.example.consignment.controller;

import com.example.consignment.common.Result;
import com.example.consignment.entity.Product;
import com.example.consignment.entity.ProductQuery;
import com.example.consignment.service.ProductService;
import com.github.pagehelper.PageInfo;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

@Controller
@RequestMapping("/product")
public class ProductController {

    private final ProductService productService;

    @Autowired
    public ProductController(ProductService productService) {
        this.productService = productService;
    }

    @GetMapping("/list")
    public String list(@ModelAttribute ProductQuery query,
                       @RequestParam(defaultValue = "1") Integer pageNum,
                       @RequestParam(defaultValue = "10") Integer pageSize,
                       Model model) {
        PageInfo<Product> pageInfo = productService.listPage(query, pageNum, pageSize);
        model.addAttribute("query", query);
        model.addAttribute("pageInfo", pageInfo);
        model.addAttribute("brands", productService.listBrands());
        model.addAttribute("categories", productService.listCategories());
        return "product-list";
    }

    @GetMapping("/add")
    public String addPage(Model model) {
        model.addAttribute("product", new Product());
        model.addAttribute("brands", productService.listBrands());
        model.addAttribute("categories", productService.listCategories());
        return "product-form";
    }

    @PostMapping("/add")
    public String add(@ModelAttribute Product product) {
        productService.add(product);
        return "redirect:/product/list";
    }

    @GetMapping("/edit/{id}")
    public String editPage(@PathVariable("id") Long id, Model model) {
        Product product = productService.getById(id);
        if (product == null) {
            throw new IllegalArgumentException("商品不存在");
        }
        model.addAttribute("product", product);
        model.addAttribute("brands", productService.listBrands());
        model.addAttribute("categories", productService.listCategories());
        return "product-form";
    }

    @PostMapping("/edit/{id}")
    public String edit(@PathVariable("id") Long id, @ModelAttribute Product product) {
        product.setId(id);
        productService.update(product);
        return "redirect:/product/list";
    }

    @PostMapping("/delete/{id}")
    public String delete(@PathVariable("id") Long id) {
        productService.delete(id);
        return "redirect:/product/list";
    }

    @GetMapping("/api/list")
    @ResponseBody
    public Result<PageInfo<Product>> apiList(@ModelAttribute ProductQuery query,
                                             @RequestParam(defaultValue = "1") Integer pageNum,
                                             @RequestParam(defaultValue = "10") Integer pageSize) {
        return Result.ok(productService.listPage(query, pageNum, pageSize));
    }
}
