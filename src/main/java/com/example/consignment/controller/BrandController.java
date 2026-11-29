package com.example.consignment.controller;

import com.example.consignment.common.Result;
import com.example.consignment.entity.Brand;
import com.example.consignment.service.BrandService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.List;

@Controller
@RequestMapping("/brand")
public class BrandController {

    private final BrandService brandService;

    @Autowired
    public BrandController(BrandService brandService) {
        this.brandService = brandService;
    }

    @GetMapping("/list")
    public String list(Model model) {
        List<Brand> brands = brandService.listAll();
        model.addAttribute("brands", brands);
        return "brand-list";
    }

    @GetMapping("/api/list")
    @ResponseBody
    public Result<List<Brand>> apiList() {
        return Result.ok(brandService.listAll());
    }

    @GetMapping("/api/{id}")
    @ResponseBody
    public Result<Brand> apiDetail(@PathVariable("id") Long id) {
        Brand brand = brandService.getById(id);
        if (brand == null) {
            return Result.fail("品牌不存在");
        }
        return Result.ok(brand);
    }
}
