package com.example.consignment.controller;

import com.example.consignment.common.RedirectSupport;

import com.example.consignment.entity.Authentication;
import com.example.consignment.service.AuthenticationService;
import com.example.consignment.service.ConsignmentOrderService;
import com.example.consignment.service.PortalService;
import com.example.consignment.entity.User;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import javax.servlet.ServletContext;
import javax.servlet.http.HttpSession;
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

import java.io.File;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/authentication")
public class AuthenticationController {

    private final AuthenticationService authenticationService;
    private final PortalService portalService;
    private final ConsignmentOrderService consignmentOrderService;

    @Autowired
    public AuthenticationController(AuthenticationService authenticationService,
                                    PortalService portalService,
                                    ConsignmentOrderService consignmentOrderService) {
        this.authenticationService = authenticationService;
        this.portalService = portalService;
        this.consignmentOrderService = consignmentOrderService;
    }

    @GetMapping("/list")
    public String list(@RequestParam(defaultValue = "1") Integer pageNum,
                       @RequestParam(defaultValue = "10") Integer pageSize,
                       Model model) {
        PageInfo<Authentication> pageInfo = authenticationService.listPage(pageNum, pageSize);
        model.addAttribute("pageInfo", pageInfo);
        model.addAttribute("appraisals", consignmentOrderService.listAppraisals());
        return "authentication/authentication-list";
    }

    /**
     * 鉴定工作台：一个寄售单一个页面，按状态阶段化推进「出具结论 → 设定估价 → 上架」。
     * 寄售单列表、鉴定工单列表、旧 add/edit 链接全部落到这里，避免两个页面能力不一致。
     */
    @GetMapping("/workbench/{consignmentId}")
    public String workbench(@PathVariable("consignmentId") Long consignmentId,
                            HttpSession session, Model model) {
        return renderWorkbench(consignmentId, session, model);
    }

    /** 旧的录入入口：统一重定向到该寄售单的工作台（无寄售单则回列表）。 */
    @GetMapping("/add")
    public String addPage(@RequestParam(value = "consignmentId", required = false) Long consignmentId) {
        if (consignmentId == null) {
            return "redirect:/authentication/list";
        }
        return "redirect:/authentication/workbench/" + consignmentId;
    }

    @PostMapping("/add")
    public String add(@ModelAttribute Authentication authentication, RedirectAttributes flash) {
        try {
            authenticationService.add(authentication);
            flash.addFlashAttribute("ok", "鉴定结论已出具，寄售单状态与卖家视图已同步更新");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/authentication/workbench/" + authentication.getConsignmentId());
    }

    /** 列表「编辑」保留 URL 兼容，但直接渲染同一个工作台，不再有第二个页面。 */
    @GetMapping("/edit/{id}")
    public String editPage(@PathVariable("id") Long id, HttpSession session, Model model) {
        Authentication authentication = authenticationService.getById(id);
        if (authentication == null) {
            throw new IllegalArgumentException("鉴定记录不存在");
        }
        return renderWorkbench(authentication.getConsignmentId(), session, model);
    }

    @PostMapping("/edit/{id}")
    public String edit(@PathVariable("id") Long id, @ModelAttribute Authentication authentication,
                       RedirectAttributes flash) {
        authentication.setId(id);
        try {
            authenticationService.update(authentication);
            flash.addFlashAttribute("ok", "鉴定结论已更新，寄售单状态与卖家视图已同步");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/authentication/workbench/" + authentication.getConsignmentId());
    }

    private String renderWorkbench(Long consignmentId, HttpSession session, Model model) {
        Authentication authentication = authenticationService.getOrInitByConsignmentId(consignmentId);
        model.addAttribute("authentication", authentication);
        model.addAttribute("consignments", authenticationService.listConsignments());
        model.addAttribute("authenticators", authenticationService.listAuthenticators());
        fillFormExtras(model, consignmentId, session);
        boolean hasFinalAuth = Integer.valueOf(1).equals(authentication.getResult())
                || Integer.valueOf(2).equals(authentication.getResult());
        model.addAttribute("hasFinalAuth", hasFinalAuth);
        boolean isGenuine = Integer.valueOf(1).equals(authentication.getResult());
        boolean isFake = Integer.valueOf(2).equals(authentication.getResult());
        model.addAttribute("isGenuine", isGenuine);
        model.addAttribute("isFake", isFake);
        // 假货分支：带上该寄售单的费用账单，工作台据此展示「仅鉴定费 ¥199」
        List<Map<String, Object>> fakeBills = new ArrayList<>();
        if (isFake && consignmentId != null) {
            for (Map<String, Object> b : portalService.allBills()) {
                if (consignmentId.toString().equals(String.valueOf(b.get("consignmentId")))) {
                    fakeBills.add(b);
                }
            }
        }
        model.addAttribute("fakeBills", fakeBills);
        Integer status = consignmentId == null ? null : portalService.consignmentStatus(consignmentId);
        model.addAttribute("canPublish", hasFinalAuth && Integer.valueOf(1).equals(authentication.getResult())
                && Integer.valueOf(5).equals(status)
                && portalService.productByConsignment(consignmentId) == null);
        return "authentication/authentication-form";
    }

    @PostMapping("/delete/{id}")
    public String delete(@PathVariable("id") Long id) {
        Authentication record = authenticationService.getById(id);
        if (record == null) {
            throw new IllegalArgumentException("鉴定记录不存在");
        }
        authenticationService.delete(id);
        return RedirectSupport.back("/authentication/workbench/" + record.getConsignmentId());
    }

    /** 上架真品到商品库：必须先从图片库选封面图并给出挂牌价；成色与瑕疵只从鉴定结论带入。 */
    @PostMapping("/publish/{consignmentId}")
    public String publish(@PathVariable("consignmentId") Long consignmentId,
                          @RequestParam(value = "coverUrl", required = false) String coverUrl,
                          @RequestParam(value = "listPrice", required = false) BigDecimal listPrice,
                          HttpSession session, RedirectAttributes flash) {
        User user = (User) session.getAttribute("sessionUser");
        if (user == null || !Long.valueOf(1L).equals(user.getRoleId())) {
            flash.addFlashAttribute("error", "仅管理员可上架商品");
            return RedirectSupport.back("/authentication/workbench/" + consignmentId);
        }
        try {
            String image = coverUrl == null ? "" : coverUrl.trim();
            List<String> images = listImages(session.getServletContext());
            if (!images.contains(image)) {
                throw new IllegalArgumentException("请先从图片库选择一张封面图后再上架");
            }
            // 成色 / 瑕疵只在鉴定结论里录一次，上架时自动带入，不再重复录入
            Authentication auth = authenticationService.getOrInitByConsignmentId(consignmentId);
            String grade = auth.getConditionGrade();
            String defect = auth.getDefectDesc();
            if (grade == null || grade.trim().isEmpty() || defect == null || defect.trim().isEmpty()) {
                throw new IllegalArgumentException("请先在工作台的鉴定结论中登记成色等级与瑕疵描述");
            }
            portalService.publishByAdmin(consignmentId, image, listPrice, grade, defect);
            flash.addFlashAttribute("ok", "已上架至商品库：封面图、挂牌价、成色与瑕疵均已登记");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/authentication/workbench/" + consignmentId);
    }

    /** 第一级：鉴定师给出平台估价，进入待审核。 */
    @PostMapping("/appraise/{consignmentId}")
    public String appraise(@PathVariable("consignmentId") Long consignmentId,
                           @RequestParam(value = "appraisedPrice", required = false) BigDecimal appraisedPrice,
                           HttpSession session, RedirectAttributes flash) {
        User user = (User) session.getAttribute("sessionUser");
        if (user == null || !Long.valueOf(2L).equals(user.getRoleId())) {
            flash.addFlashAttribute("error", "仅鉴定师可给出平台估价");
            return RedirectSupport.back("/authentication/workbench/" + consignmentId);
        }
        try {
            consignmentOrderService.submitAppraisal(consignmentId, appraisedPrice, user.getId());
            flash.addFlashAttribute("ok", "平台估价已提交，等待管理员审核");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/authentication/workbench/" + consignmentId);
    }

    /** 管理员按鉴定中心回传结果设定/修改平台估价，即时通过；鉴定师取工单上的人，不再单独选。 */
    @PostMapping("/appraise/admin/{consignmentId}")
    public String adminAppraise(@PathVariable("consignmentId") Long consignmentId,
                                @RequestParam(value = "appraisedPrice", required = false) BigDecimal appraisedPrice,
                                HttpSession session, RedirectAttributes flash) {
        User user = (User) session.getAttribute("sessionUser");
        if (user == null || !Long.valueOf(1L).equals(user.getRoleId())) {
            flash.addFlashAttribute("error", "仅管理员可设定平台估价");
            return RedirectSupport.back("/authentication/workbench/" + consignmentId);
        }
        try {
            Authentication auth = authenticationService.getOrInitByConsignmentId(consignmentId);
            Long authenticatorId = auth.getAuthenticatorId();
            boolean known = authenticatorId != null && authenticationService.listAuthenticators().stream()
                    .anyMatch(u -> u.getId().equals(authenticatorId));
            if (!known) {
                throw new IllegalArgumentException("鉴定工单未指定有效鉴定师，无法设定平台估价");
            }
            consignmentOrderService.adminSetAppraisal(consignmentId, appraisedPrice, authenticatorId);
            flash.addFlashAttribute("ok", "平台估价已设定并通过审核，卖家可见");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/authentication/workbench/" + consignmentId);
    }

    /** 第二级：管理员审核估价，通过后卖家可见。 */
    @PostMapping("/appraise/review/{consignmentId}")
    public String reviewAppraisal(@PathVariable("consignmentId") Long consignmentId,
                                  @RequestParam("status") Integer status,
                                  HttpSession session, RedirectAttributes flash) {
        User user = (User) session.getAttribute("sessionUser");
        if (user == null || !Long.valueOf(1L).equals(user.getRoleId())) {
            flash.addFlashAttribute("error", "仅管理员可审核平台估价");
            return RedirectSupport.back("/authentication/list");
        }
        try {
            consignmentOrderService.reviewAppraisal(consignmentId, status);
            flash.addFlashAttribute("ok", Integer.valueOf(1).equals(status)
                    ? "平台估价已通过，卖家可见" : "平台估价已驳回，鉴定师可重新给价");
        } catch (RuntimeException e) {
            flash.addFlashAttribute("error", e.getMessage());
        }
        return RedirectSupport.back("/authentication/list");
    }

    private void fillFormExtras(Model model, Long consignmentId, HttpSession session) {
        model.addAttribute("consignmentStatus", consignmentId == null ? null : portalService.consignmentStatus(consignmentId));
        model.addAttribute("consignment", consignmentId == null ? null : portalService.consignment(consignmentId));
        model.addAttribute("product", consignmentId == null ? null : portalService.productByConsignment(consignmentId));
        model.addAttribute("imageOptions", listImages(session == null ? null : session.getServletContext()));
    }

    /** 读取已部署的图片库，只允许选真实存在的封面图，杜绝图文不符。 */
    private List<String> listImages(ServletContext ctx) {
        List<String> out = new ArrayList<>();
        if (ctx == null) {
            return out;
        }
        String real = ctx.getRealPath("/static/img/products/");
        if (real == null) {
            return out;
        }
        File dir = new File(real);
        String[] names = dir.list((d, n) -> {
            String lower = n.toLowerCase();
            return lower.endsWith(".jpg") || lower.endsWith(".jpeg")
                    || lower.endsWith(".png") || lower.endsWith(".webp");
        });
        if (names != null) {
            Arrays.sort(names);
            for (String n : names) {
                out.add("/static/img/products/" + n);
            }
        }
        return out;
    }
}
