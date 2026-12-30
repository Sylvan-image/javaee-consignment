package com.example.consignment.controller;

import com.example.consignment.common.RedirectSupport;

import com.example.consignment.service.ConsignmentOrderService;
import com.example.consignment.service.PortalService;
import com.example.consignment.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

/** 管理员专属：全量普通账户与普通用户订单（/admin/** 由 RoleInterceptor 限定为管理员）。 */
@Controller
@RequestMapping("/admin")
public class AdminController {

    private final PortalService portalService;
    private final UserService userService;
    private final ConsignmentOrderService consignmentOrderService;

    @Autowired
    public AdminController(PortalService portalService, UserService userService,
                           ConsignmentOrderService consignmentOrderService) {
        this.portalService = portalService;
        this.userService = userService;
        this.consignmentOrderService = consignmentOrderService;
    }

    @GetMapping("/users")
    public String users(Model model) {
        model.addAttribute("users", portalService.allUsers());
        return "admin/users";
    }

    @GetMapping("/orders")
    public String orders(Model model) {
        model.addAttribute("orders", portalService.allOrders());
        return "admin/orders";
    }

    @GetMapping("/settlements")
    public String settlements(Model model) {
        model.addAttribute("settlements", portalService.settlements(null));
        return "admin/settlements";
    }

    @PostMapping("/settlement/confirm/{id}")
    public String confirmSettlement(@PathVariable("id") Long id, RedirectAttributes flash) {
        try {
            portalService.confirmSettlement(id);
            flash.addFlashAttribute("ok", "结算单已确认，卖家实收已入账");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/admin/settlements");
    }

    @PostMapping("/ship/{id}")
    public String ship(@PathVariable("id") Long id,
                       @RequestParam("trackingNo") String trackingNo,
                       RedirectAttributes flash) {
        try {
            portalService.adminShip(id, trackingNo);
            flash.addFlashAttribute("ok", "已发货，快递单号 " + trackingNo.trim());
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/admin/orders");
    }

    @PostMapping("/consignment/status/{id}")
    public String consignmentStatus(@PathVariable("id") Long id,
                                    @RequestParam("status") Integer status,
                                    RedirectAttributes flash) {
        try {
            consignmentOrderService.changeStatus(id, status);
            flash.addFlashAttribute("ok", "寄售单状态已更新");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/consignment/list");
    }

    @PostMapping("/consignment/return-track/{id}")
    public String consignmentReturnTrack(@PathVariable("id") Long id,
                                         @RequestParam("trackingNo") String trackingNo,
                                         RedirectAttributes flash) {
        try {
            consignmentOrderService.setReturnTracking(id, trackingNo);
            flash.addFlashAttribute("ok", "回寄单号已登记：" + trackingNo.trim());
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        // 有 returnUrl 时回到提交页（寄售单列表或鉴定工作台），无则默认回该单工作台
        return RedirectSupport.back("/authentication/workbench/" + id);
    }

    @PostMapping("/user/reset-password/{id}")
    public String resetPassword(@PathVariable("id") Long id, RedirectAttributes flash) {
        try {
            userService.resetPassword(id);
            flash.addFlashAttribute("ok", "已重置密码为 123456（演示密码统一，可据此登录）");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/admin/users");
    }

    @PostMapping("/user/status/{id}")
    public String setUserStatus(@PathVariable("id") Long id,
                                @RequestParam("status") Integer status,
                                RedirectAttributes flash) {
        try {
            userService.setStatus(id, status);
            flash.addFlashAttribute("ok", Integer.valueOf(0).equals(status) ? "已拉黑该用户" : "已恢复该用户");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/admin/users");
    }
}
