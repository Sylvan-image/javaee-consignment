package com.example.consignment.controller;

import com.example.consignment.common.Result;
import com.example.consignment.entity.Product;
import com.example.consignment.entity.ProductImage;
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
import org.springframework.web.multipart.MultipartFile;

import javax.servlet.http.HttpServletRequest;
import java.io.File;
import java.nio.file.Files;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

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
        model.addAttribute("images", java.util.Collections.emptyList());
        return "product-form";
    }

    @PostMapping("/add")
    public String add(@ModelAttribute Product product,
                      @RequestParam(value = "image", required = false) MultipartFile image,
                      HttpServletRequest request) {
        String stored = storeImage(image, request);
        if (stored != null) {
            product.setCoverUrl(stored);
        }
        productService.add(product);
        if (stored != null) {
            productService.saveMainImage(product.getId(), stored);
        }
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
        model.addAttribute("images", productService.listImages(id));
        return "product-form";
    }

    @PostMapping("/edit/{id}")
    public String edit(@PathVariable("id") Long id, @ModelAttribute Product product,
                       @RequestParam(value = "image", required = false) MultipartFile image,
                       HttpServletRequest request) {
        product.setId(id);
        String stored = storeImage(image, request);
        if (stored != null) {
            product.setCoverUrl(stored);
        }
        productService.update(product);
        if (stored != null) {
            productService.saveMainImage(id, stored);
        }
        return "redirect:/product/list";
    }

    @GetMapping("/images/{id}")
    @ResponseBody
    public Result<List<ProductImage>> images(@PathVariable("id") Long id) {
        return Result.ok(productService.listImages(id));
    }

    @PostMapping("/upload")
    @ResponseBody
    public Result<String> upload(@RequestParam(value = "file", required = false) MultipartFile file,
                                 HttpServletRequest request) {
        String stored = storeImage(file, request);
        if (stored == null) {
            return Result.fail("请选择图片文件（jpg/jpeg/png/gif/webp，不超过 5MB）");
        }
        return Result.ok(stored);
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

    private String storeImage(MultipartFile file, HttpServletRequest request) {
        if (file == null || file.isEmpty()) {
            return null;
        }
        if (file.getSize() > 5L * 1024 * 1024) {
            throw new IllegalArgumentException("图片不能超过 5MB");
        }
        String contentType = file.getContentType() == null ? "" : file.getContentType().toLowerCase(Locale.ROOT);
        if (!contentType.startsWith("image/")) {
            throw new IllegalArgumentException("只允许上传图片文件");
        }
        String original = file.getOriginalFilename() == null ? "" : file.getOriginalFilename();
        String ext = "";
        int dot = original.lastIndexOf('.');
        if (dot >= 0) {
            ext = original.substring(dot + 1).toLowerCase(Locale.ROOT);
        }
        if (!Arrays.asList("jpg", "jpeg", "png", "gif", "webp").contains(ext)) {
            throw new IllegalArgumentException("仅支持 jpg/jpeg/png/gif/webp 格式");
        }
        try {
            String realPath = request.getServletContext().getRealPath("/upload");
            File dir = new File(realPath);
            Files.createDirectories(dir.toPath());
            String fileName = UUID.randomUUID().toString().replace("-", "") + "." + ext;
            file.transferTo(new File(dir, fileName));
            return "/upload/" + fileName;
        } catch (Exception e) {
            throw new IllegalStateException("图片保存失败：" + e.getMessage());
        }
    }
}
