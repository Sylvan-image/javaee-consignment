package com.example.consignment.controller;

import com.example.consignment.common.RedirectSupport;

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
        try {
            if (stored != null) {
                product.setCoverUrl(stored);
            }
            productService.add(product);
            if (stored != null) {
                productService.saveMainImage(product.getId(), stored);
            }
        } catch (RuntimeException e) {
            deleteStored(request, stored); // 落库失败时清掉已落盘文件
            throw e;
        }
        return RedirectSupport.back("/product/list");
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
        try {
            if (stored != null) {
                product.setCoverUrl(stored);
            }
            productService.update(product);
            if (stored != null) {
                productService.saveMainImage(id, stored);
            }
        } catch (RuntimeException e) {
            deleteStored(request, stored);
            throw e;
        }
        return RedirectSupport.back("/product/list");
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
        try {
            String stored = storeImage(file, request);
            if (stored == null) {
                return Result.fail("请选择图片文件（jpg/jpeg/png/gif/webp，不超过 5MB）");
            }
            return Result.ok(stored);
        } catch (IllegalArgumentException e) {
            return Result.fail(e.getMessage());
        }
    }

    @PostMapping("/delete/{id}")
    public String delete(@PathVariable("id") Long id) {
        productService.delete(id);
        return RedirectSupport.back("/product/list");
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
        byte[] head;
        try {
            head = file.getBytes();
        } catch (Exception e) {
            throw new IllegalArgumentException("无法读取上传文件：" + e.getMessage());
        }
        // 校验文件头魔数，防止改扩展名 / 伪造 Content-Type 上传非图片文件
        if (!matchesMagic(ext, head)) {
            throw new IllegalArgumentException("文件内容与扩展名不符，拒绝上传");
        }
        File dest = null;
        try {
            String realPath = request.getServletContext().getRealPath("/upload");
            File dir = new File(realPath);
            Files.createDirectories(dir.toPath());
            String fileName = UUID.randomUUID().toString().replace("-", "") + "." + ext;
            dest = new File(dir, fileName);
            file.transferTo(dest);
            return "/upload/" + fileName;
        } catch (Exception e) {
            if (dest != null && dest.exists()) {
                try {
                    Files.deleteIfExists(dest.toPath());
                } catch (Exception ignored) {
                    // 清理失败不覆盖原始异常
                }
            }
            throw new IllegalStateException("图片保存失败：" + e.getMessage());
        }
    }

    private boolean matchesMagic(String ext, byte[] h) {
        if (h == null || h.length < 12) {
            return false;
        }
        int b = 0xFF;
        switch (ext) {
            case "jpg":
            case "jpeg":
                return (h[0] & b) == 0xFF && (h[1] & b) == 0xD8 && (h[2] & b) == 0xFF;
            case "png":
                return (h[0] & b) == 0x89 && (h[1] & b) == 0x50 && (h[2] & b) == 0x4E
                        && (h[3] & b) == 0x47 && (h[4] & b) == 0x0D && (h[5] & b) == 0x0A;
            case "gif":
                return h[0] == 'G' && h[1] == 'I' && h[2] == 'F' && h[3] == '8';
            case "webp":
                return h[0] == 'R' && h[1] == 'I' && h[2] == 'F' && h[3] == 'F'
                        && h[8] == 'W' && h[9] == 'E' && h[10] == 'B' && h[11] == 'P';
            default:
                return false;
        }
    }

    private void deleteStored(HttpServletRequest request, String stored) {
        if (stored == null || !stored.startsWith("/upload/")) {
            return;
        }
        try {
            String realPath = request.getServletContext().getRealPath(stored);
            if (realPath != null) {
                Files.deleteIfExists(new File(realPath).toPath());
            }
        } catch (Exception ignored) {
            // 清理失败不影响主流程异常
        }
    }
}
