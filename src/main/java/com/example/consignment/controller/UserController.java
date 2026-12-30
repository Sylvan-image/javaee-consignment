package com.example.consignment.controller;

import com.example.consignment.common.RedirectSupport;

import com.example.consignment.entity.User;
import com.example.consignment.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;

@Controller
public class UserController {

    private final UserService userService;

    @Autowired
    public UserController(UserService userService) {
        this.userService = userService;
    }

    /** 登录后按角色分流：普通用户进用户端前台，管理员/鉴定师进后台。 */
    @GetMapping("/")
    public String home(HttpSession session) {
        User user = (User) session.getAttribute("sessionUser");
        if (user == null) {
            return "redirect:/login";
        }
        return Long.valueOf(3L).equals(user.getRoleId())
                ? "redirect:/front/mall"
                : "redirect:/statistics/index";
    }

    /** 登录页不向页面传任何账号信息，避免浏览器把管理员账号填进表单。 */
    @GetMapping("/login")
    public String loginPage() {
        return "user/login";
    }

    @PostMapping("/login")
    public String login(@ModelAttribute User user, HttpSession session, Model model) {
        User loginUser = userService.login(user.getUsername(), user.getPassword());
        if (loginUser == null) {
            model.addAttribute("error", "用户名或密码错误，或账号已禁用");
            return "user/login";
        }
        session.setAttribute("sessionUser", loginUser);
        return Long.valueOf(3L).equals(loginUser.getRoleId())
                ? "redirect:/front/mall"
                : "redirect:/statistics/index";
    }

    @GetMapping("/register")
    public String registerPage(Model model) {
        model.addAttribute("user", new User());
        return "user/register";
    }

    /** 校验异常回到注册页原样显示，不再落到 500 错误页。 */
    @PostMapping("/register")
    public String register(@ModelAttribute User user, Model model) {
        try {
            userService.register(user);
        } catch (IllegalArgumentException e) {
            model.addAttribute("error", e.getMessage());
            model.addAttribute("user", user); // 保留已填内容（密码框不回填）
            return "user/register";
        }
        return "redirect:/login?registered=1";
    }

    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/login";
    }

    // ---------------- 个人主页 ----------------
    @GetMapping("/user/profile")
    public String profile(HttpSession session, Model model) {
        User user = current(session);
        model.addAttribute("user", userService.profile(user.getId()));
        return "front/profile";
    }

    @PostMapping("/user/profile")
    public String updateProfile(@RequestParam(required = false) String phone,
                                @RequestParam(required = false) String realName,
                                @RequestParam(required = false) String avatar,
                                HttpSession session, RedirectAttributes flash) {
        User user = current(session);
        try {
            userService.updateProfile(user.getId(), phone, realName, avatar);
            User refreshed = userService.profile(user.getId());
            session.setAttribute("sessionUser", refreshed);
            flash.addFlashAttribute("ok", "资料已更新");
        } catch (IllegalArgumentException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/user/profile");
    }

    @PostMapping("/user/password")
    public String changePassword(@RequestParam(required = false) String oldPassword,
                                 @RequestParam(required = false) String newPassword,
                                 HttpSession session, RedirectAttributes flash) {
        User user = current(session);
        try {
            userService.changePassword(user.getId(), oldPassword, newPassword);
            flash.addFlashAttribute("ok", "密码已修改，下次登录请使用新密码");
        } catch (IllegalArgumentException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/user/profile");
    }

    private User current(HttpSession session) {
        User user = (User) session.getAttribute("sessionUser");
        if (user == null) {
            throw new IllegalArgumentException("请先登录");
        }
        return user;
    }
}
