package com.example.consignment.controller;

import com.example.consignment.common.RedirectSupport;

import com.example.consignment.common.Result;
import com.example.consignment.entity.Brand;
import com.example.consignment.service.BrandService;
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
    public String list(@RequestParam(defaultValue = "1") Integer pageNum,
                       @RequestParam(defaultValue = "10") Integer pageSize,
                       Model model) {
        PageInfo<Brand> pageInfo = brandService.listPage(pageNum, pageSize);
        model.addAttribute("pageInfo", pageInfo);
        return "brand-list";
    }

    @GetMapping("/add")
    public String addPage(Model model) {
        model.addAttribute("brand", new Brand());
        return "brand-form";
    }

    @PostMapping("/add")
    public String add(@ModelAttribute Brand brand) {
        brandService.add(brand);
        return RedirectSupport.back("/brand/list");
    }

    @GetMapping("/edit/{id}")
    public String editPage(@PathVariable("id") Long id, Model model) {
        Brand brand = brandService.getById(id);
        if (brand == null) {
            throw new IllegalArgumentException("品牌不存在");
        }
        model.addAttribute("brand", brand);
        return "brand-form";
    }

    @PostMapping("/edit/{id}")
    public String edit(@PathVariable("id") Long id, @ModelAttribute Brand brand) {
        brand.setId(id);
        brandService.update(brand);
        return RedirectSupport.back("/brand/list");
    }

    @PostMapping("/delete/{id}")
    public String delete(@PathVariable("id") Long id) {
        brandService.delete(id);
        return RedirectSupport.back("/brand/list");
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
