package com.example.consignment.controller;

import com.example.consignment.entity.Authentication;
import com.example.consignment.service.AuthenticationService;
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

@Controller
@RequestMapping("/authentication")
public class AuthenticationController {

    private final AuthenticationService authenticationService;

    @Autowired
    public AuthenticationController(AuthenticationService authenticationService) {
        this.authenticationService = authenticationService;
    }

    @GetMapping("/list")
    public String list(@RequestParam(defaultValue = "1") Integer pageNum,
                       @RequestParam(defaultValue = "10") Integer pageSize,
                       Model model) {
        PageInfo<Authentication> pageInfo = authenticationService.listPage(pageNum, pageSize);
        model.addAttribute("pageInfo", pageInfo);
        return "authentication/authentication-list";
    }

    @GetMapping("/add")
    public String addPage(Model model) {
        model.addAttribute("authentication", new Authentication());
        model.addAttribute("consignments", authenticationService.listConsignments());
        model.addAttribute("authenticators", authenticationService.listAuthenticators());
        return "authentication/authentication-form";
    }

    @PostMapping("/add")
    public String add(@ModelAttribute Authentication authentication) {
        authenticationService.add(authentication);
        return "redirect:/authentication/list";
    }

    @GetMapping("/edit/{id}")
    public String editPage(@PathVariable("id") Long id, Model model) {
        Authentication authentication = authenticationService.getById(id);
        if (authentication == null) {
            throw new IllegalArgumentException("鉴定记录不存在");
        }
        model.addAttribute("authentication", authentication);
        model.addAttribute("consignments", authenticationService.listConsignments());
        model.addAttribute("authenticators", authenticationService.listAuthenticators());
        return "authentication/authentication-form";
    }

    @PostMapping("/edit/{id}")
    public String edit(@PathVariable("id") Long id, @ModelAttribute Authentication authentication) {
        authentication.setId(id);
        authenticationService.update(authentication);
        return "redirect:/authentication/list";
    }

    @PostMapping("/delete/{id}")
    public String delete(@PathVariable("id") Long id) {
        authenticationService.delete(id);
        return "redirect:/authentication/list";
    }
}
