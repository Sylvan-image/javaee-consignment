package com.example.consignment.controller;

import com.example.consignment.common.RedirectSupport;

import com.example.consignment.entity.ConsignmentOrder;
import com.example.consignment.entity.User;
import com.example.consignment.service.ConsignmentOrderService;
import com.example.consignment.service.PortalService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;
import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

/** 用户端前台：商品 / 购物车 / 订单 / 我的寄售 / 账单 / 客服。 */
@Controller
@RequestMapping("/front")
public class FrontController {

    private final PortalService portalService;
    private final ConsignmentOrderService consignmentOrderService;

    @Autowired
    public FrontController(PortalService portalService,
                           ConsignmentOrderService consignmentOrderService) {
        this.portalService = portalService;
        this.consignmentOrderService = consignmentOrderService;
    }

    // ---------------- 商品浏览 ----------------
    @GetMapping("/mall")
    public String mall(@RequestParam(required = false) Long brandId,
                       @RequestParam(required = false) Long categoryId,
                       @RequestParam(required = false) String keyword,
                       Model model) {
        model.addAttribute("products", portalService.mall(brandId, categoryId, keyword));
        model.addAttribute("brands", portalService.brands());
        model.addAttribute("categories", portalService.categories());
        model.addAttribute("brandId", brandId);
        model.addAttribute("categoryId", categoryId);
        model.addAttribute("keyword", keyword);
        return "front/mall";
    }

    @GetMapping("/product/{id}")
    public String productDetail(@PathVariable("id") Long id, Model model) {
        Map<String, Object> product = portalService.product(id);
        if (product == null) {
            throw new IllegalArgumentException("商品不存在");
        }
        model.addAttribute("p", product);
        return "front/product-detail";
    }

    // ---------------- 购物车 / 下单 / 支付 ----------------
    @GetMapping("/cart")
    public String cart(HttpSession session, Model model) {
        Long userId = current(session).getId();
        List<Map<String, Object>> items = portalService.cart(userId);
        BigDecimal total = BigDecimal.ZERO;
        boolean hasInvalid = false;
        for (Map<String, Object> item : items) {
            // 已下架/已售出商品仍展示（带灰标提示用户移除），但不计入可结算合计
            Object status = item.get("productStatus");
            if (status == null || !"1".equals(String.valueOf(status))) {
                hasInvalid = true;
                continue;
            }
            Object subtotal = item.get("subtotal");
            if (subtotal != null) {
                total = total.add(new BigDecimal(String.valueOf(subtotal)));
            }
        }
        model.addAttribute("items", items);
        model.addAttribute("total", total);
        model.addAttribute("hasInvalid", hasInvalid);
        model.addAttribute("feeRules", portalService.feeRules());
        return "front/cart";
    }

    @PostMapping("/cart/add")
    public String addCart(@RequestParam("productId") Long productId,
                          HttpSession session, RedirectAttributes flash) {
        boolean success = true;
        try {
            portalService.addToCart(current(session).getId(), productId);
            flash.addFlashAttribute("ok", "已加入购物车");
        } catch (IllegalArgumentException e) {
            flash.addFlashAttribute("error", e.getMessage());
            success = false;
        }
        // 商品本身不存在时不能重定向回它的详情页，否则会落到 500 错误页
        if (!success && portalService.product(productId) == null) {
            return RedirectSupport.back("/front/mall");
        }
        return "redirect:/front/product/" + productId;
    }

    @PostMapping("/cart/remove/{productId}")
    public String removeCart(@PathVariable("productId") Long productId, HttpSession session) {
        portalService.removeCart(current(session).getId(), productId);
        return RedirectSupport.back("/front/cart");
    }

    @PostMapping("/checkout")
    public String checkout(@RequestParam("receiverAddress") String receiverAddress,
                           @RequestParam("receiverPhone") String receiverPhone,
                           HttpSession session, RedirectAttributes flash) {
        try {
            Long orderId = portalService.checkout(current(session).getId(), receiverAddress, receiverPhone);
            flash.addFlashAttribute("ok", "下单成功，订单号 #" + orderId + "，请在订单页完成支付");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/front/orders");
    }

    @GetMapping("/orders")
    public String orders(HttpSession session, Model model) {
        model.addAttribute("orders", portalService.orders(current(session).getId()));
        return "front/orders";
    }

    @GetMapping("/order/{id}")
    public String orderDetail(@PathVariable("id") Long id, HttpSession session, Model model) {
        Map<String, Object> order = portalService.order(id);
        if (order == null || !String.valueOf(current(session).getId())
                .equals(String.valueOf(order.get("userId")))) {
            throw new IllegalArgumentException("订单不存在或无权查看");
        }
        model.addAttribute("order", order);
        model.addAttribute("items", portalService.orderItems(id));
        model.addAttribute("fees", portalService.orderFees(id));
        return "front/order-detail";
    }

    @PostMapping("/pay/{id}")
    public String pay(@PathVariable("id") Long id, HttpSession session, RedirectAttributes flash) {
        try {
            portalService.pay(id, current(session).getId());
            flash.addFlashAttribute("ok", "支付成功，已生成结算单");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/front/orders");
    }

    /** 买家确认收货：运输中(4) → 已签收(5)，仅订单本人可操作。 */
    @PostMapping("/receive/{id}")
    public String receive(@PathVariable("id") Long id, HttpSession session, RedirectAttributes flash) {
        try {
            portalService.buyerReceive(id, current(session).getId());
            flash.addFlashAttribute("ok", "已确认收货，订单完成");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/front/orders");
    }

    // ---------------- 我的寄售 / 真品二选一 ----------------
    @GetMapping("/consignments")
    public String myConsignments(HttpSession session, Model model) {
        model.addAttribute("list", portalService.myConsignments(current(session).getId()));
        model.addAttribute("bills", portalService.bills(current(session).getId()));
        model.addAttribute("settlements", portalService.settlements(current(session).getId()));
        model.addAttribute("brands", consignmentOrderService.listBrands());
        model.addAttribute("categories", consignmentOrderService.listCategories());
        model.addAttribute("order", new ConsignmentOrder());
        return "front/consignments";
    }

    @PostMapping("/consignment/add")
    public String submitConsignment(@ModelAttribute ConsignmentOrder order,
                                    HttpSession session, RedirectAttributes flash) {
        if (isStaff(session)) {
            flash.addFlashAttribute("error", "管理员与鉴定师不能以卖家身份提交寄售单");
            return RedirectSupport.back("/statistics/index");
        }
        try {
            portalService.submitConsignment(order, current(session));
            flash.addFlashAttribute("ok", "寄售单已提交，等待平台签收");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/front/consignments");
    }

    @PostMapping("/choose/{id}")
    public String choose(@PathVariable("id") Long id, @RequestParam("choice") Integer choice,
                         HttpSession session, RedirectAttributes flash) {
        if (isStaff(session)) {
            flash.addFlashAttribute("error", "管理员与鉴定师不能代替卖家选择去向");
            return RedirectSupport.back("/statistics/index");
        }
        try {
            portalService.chooseStorage(id, current(session).getId(), choice);
            flash.addFlashAttribute("ok", Integer.valueOf(1).equals(choice)
                    ? "已存档在仓：已生成商品并开始按月计仓储费与养护费"
                    : "已选择退回自售，商品不会上架");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/front/consignments");
    }

    // ---------------- 费用账单 ----------------
    @GetMapping("/bills")
    public String bills(HttpSession session, Model model) {
        User user = current(session);
        boolean admin = Long.valueOf(1L).equals(user.getRoleId());
        model.addAttribute("bills", admin ? portalService.allBills() : portalService.bills(user.getId()));
        model.addAttribute("feeRules", portalService.feeRules());
        model.addAttribute("storage", admin ? portalService.activeStorage() : java.util.Collections.emptyList());
        model.addAttribute("isAdmin", admin);
        return "front/bills";
    }

    @PostMapping("/bill/pay/{id}")
    public String payBill(@PathVariable("id") Long id, HttpSession session, RedirectAttributes flash) {
        if (isStaff(session)) {
            flash.addFlashAttribute("error", "仅卖家本人可支付自己的账单");
            return RedirectSupport.back("/front/bills");
        }
        try {
            portalService.payBill(id, current(session).getId());
            flash.addFlashAttribute("ok", "账单已支付");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/front/bills");
    }

    @PostMapping("/bill/monthly")
    public String monthlyBills(@RequestParam(required = false) String period,
                               HttpSession session, RedirectAttributes flash) {
        User user = current(session);
        if (!Long.valueOf(1L).equals(user.getRoleId())) {
            flash.addFlashAttribute("error", "仅管理员可执行月度出账");
            return RedirectSupport.back("/front/bills");
        }
        try {
            int created = portalService.generateMonthlyBills(period);
            flash.addFlashAttribute("ok", "月度出账完成，新建账单 " + created + " 张（同一期不会重复生成）");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/front/bills");
    }

    // ---------------- 人工客服 ----------------
    @GetMapping("/service")
    public String service(HttpSession session, Model model) {
        User user = current(session);
        boolean admin = Long.valueOf(1L).equals(user.getRoleId());
        model.addAttribute("tickets", admin ? portalService.allTickets() : portalService.tickets(user.getId()));
        model.addAttribute("isAdmin", admin);
        return "front/service";
    }

    @PostMapping("/service")
    public String submitTicket(@RequestParam(required = false) String subject,
                               @RequestParam(required = false) String content,
                               HttpSession session, RedirectAttributes flash) {
        try {
            portalService.submitTicket(current(session).getId(), subject, content);
            flash.addFlashAttribute("ok", "工单已提交，客服会尽快回复");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/front/service");
    }

    @PostMapping("/service/reply/{id}")
    public String replyTicket(@PathVariable("id") Long id,
                              @RequestParam(required = false) String reply,
                              HttpSession session, RedirectAttributes flash) {
        User user = current(session);
        if (!Long.valueOf(1L).equals(user.getRoleId())) {
            flash.addFlashAttribute("error", "仅管理员可回复工单");
            return RedirectSupport.back("/front/service");
        }
        try {
            portalService.replyTicket(id, reply);
            flash.addFlashAttribute("ok", "已回复");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/front/service");
    }

    private User current(HttpSession session) {
        User user = (User) session.getAttribute("sessionUser");
        if (user == null) {
            throw new IllegalArgumentException("请先登录");
        }
        return user;
    }

    /** 管理员（1）与鉴定师（2）属于后台角色，不得使用卖家/买家的写操作。 */
    private boolean isStaff(HttpSession session) {
        User user = (User) session.getAttribute("sessionUser");
        return user != null && user.getRoleId() != null && user.getRoleId().intValue() != 3;
    }
}
