package com.example.consignment.controller;

import com.example.consignment.common.RedirectSupport;

import com.example.consignment.common.Result;
import com.example.consignment.entity.ConsignmentOrder;
import com.example.consignment.entity.ConsignmentQuery;
import com.example.consignment.entity.User;
import com.example.consignment.service.ConsignmentOrderService;
import com.example.consignment.service.PortalService;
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
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;

@Controller
@RequestMapping("/consignment")
public class ConsignmentOrderController {

    private final ConsignmentOrderService consignmentOrderService;
    private final PortalService portalService;

    @Autowired
    public ConsignmentOrderController(ConsignmentOrderService consignmentOrderService,
                                      PortalService portalService) {
        this.consignmentOrderService = consignmentOrderService;
        this.portalService = portalService;
    }

    @GetMapping("/list")
    public String list(@ModelAttribute ConsignmentQuery query,
                       @RequestParam(defaultValue = "1") Integer pageNum,
                       @RequestParam(defaultValue = "10") Integer pageSize,
                       Model model) {
        PageInfo<ConsignmentOrder> pageInfo = consignmentOrderService.listPage(query, pageNum, pageSize);
        model.addAttribute("query", query);
        model.addAttribute("pageInfo", pageInfo);
        model.addAttribute("brands", consignmentOrderService.listBrands());
        model.addAttribute("categories", consignmentOrderService.listCategories());
        return "consignment/consignment-list";
    }

    @GetMapping("/add")
    public String addPage(Model model) {
        model.addAttribute("order", new ConsignmentOrder());
        model.addAttribute("brands", consignmentOrderService.listBrands());
        model.addAttribute("categories", consignmentOrderService.listCategories());
        return "consignment/consignment-form";
    }

    @PostMapping("/add")
    public String add(@ModelAttribute ConsignmentOrder order, HttpSession session) {
        User seller = (User) session.getAttribute("sessionUser");
        consignmentOrderService.add(order, seller);
        return RedirectSupport.back("/consignment/list");
    }

    @GetMapping("/edit/{id}")
    public String editPage(@PathVariable("id") Long id, Model model) {
        ConsignmentOrder order = consignmentOrderService.getById(id);
        if (order == null) {
            throw new IllegalArgumentException("寄售单不存在");
        }
        model.addAttribute("order", order);
        model.addAttribute("brands", consignmentOrderService.listBrands());
        model.addAttribute("categories", consignmentOrderService.listCategories());
        return "consignment/consignment-form";
    }

    @PostMapping("/edit/{id}")
    public String edit(@PathVariable("id") Long id, @ModelAttribute ConsignmentOrder order) {
        order.setId(id);
        consignmentOrderService.update(order);
        return RedirectSupport.back("/consignment/list");
    }

    @PostMapping("/status/{id}")
    public String changeStatus(@PathVariable("id") Long id, @RequestParam("status") Integer status) {
        consignmentOrderService.changeStatus(id, status);
        return RedirectSupport.back("/consignment/list");
    }

    /** 管理员登记退回寄件单号，供卖家在「我的寄售」查看。 */
    @PostMapping("/return-track/{id}")
    public String setReturnTrack(@PathVariable("id") Long id,
                                 @RequestParam("trackingNo") String trackingNo,
                                 HttpSession session, RedirectAttributes flash) {
        User user = (User) session.getAttribute("sessionUser");
        if (user == null || !Long.valueOf(1L).equals(user.getRoleId())) {
            flash.addFlashAttribute("error", "仅管理员可登记回寄单号");
            return RedirectSupport.back("/consignment/list");
        }
        try {
            consignmentOrderService.setReturnTracking(id, trackingNo);
            flash.addFlashAttribute("ok", "回寄单号已登记：" + trackingNo.trim());
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/consignment/list");
    }

    @PostMapping("/delete/{id}")
    public String delete(@PathVariable("id") Long id) {
        consignmentOrderService.delete(id);
        return RedirectSupport.back("/consignment/list");
    }

    @GetMapping("/api/list")
    @ResponseBody
    public Result<PageInfo<ConsignmentOrder>> apiList(@ModelAttribute ConsignmentQuery query,
                                                      @RequestParam(defaultValue = "1") Integer pageNum,
                                                      @RequestParam(defaultValue = "10") Integer pageSize) {
        return Result.ok(consignmentOrderService.listPage(query, pageNum, pageSize));
    }
}
