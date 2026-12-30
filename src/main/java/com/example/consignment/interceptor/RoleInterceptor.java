package com.example.consignment.interceptor;

import com.example.consignment.entity.User;
import org.springframework.web.servlet.HandlerInterceptor;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.Arrays;
import java.util.List;

/**
 * 按角色分流：普通用户只能进用户端前台，管理员/鉴定师才能进后台。
 * 注意：GET 表单页同样受控，不再出现「能看表单但写被拦」的半截权限。
 */
public class RoleInterceptor implements HandlerInterceptor {

    private static final int ADMIN = 1;
    private static final int AUTHENTICATOR = 2;
    private static final int USER = 3;

    private static final List<Integer> ALL = Arrays.asList(ADMIN, AUTHENTICATOR, USER);
    private static final List<Integer> STAFF = Arrays.asList(ADMIN, AUTHENTICATOR);
    private static final List<Integer> ADMIN_ONLY = Arrays.asList(ADMIN);

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return true;
        }
        Object attr = session.getAttribute("sessionUser");
        if (!(attr instanceof User)) {
            return true;
        }
        User user = (User) attr;
        int roleId = user.getRoleId() == null ? USER : user.getRoleId().intValue();

        String path = request.getRequestURI().substring(request.getContextPath().length());
        List<Integer> allowed = allowedRoles(path);
        if (allowed == null || allowed.contains(roleId)) {
            return true;
        }

        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
        request.setAttribute("message", "当前角色无权访问该功能");
        request.setAttribute("roleId", roleId);
        request.getRequestDispatcher("/WEB-INF/views/403.jsp").forward(request, response);
        return false;
    }

    private List<Integer> allowedRoles(String path) {
        // 卖家专属动作：我的寄售 / 提交寄售单 / 真品二选一 / 账单支付。
        // 管理员与鉴定师可以看全局费用账单，但不能代替卖家寄售或支付，
        // 否则会出现「管理员在费用账单点模拟支付后跳到我的寄售并完成寄售」的越权。
        if (path.startsWith("/front/consignment")
                || path.startsWith("/front/choose/")
                || path.startsWith("/front/bill/pay/")) {
            return Arrays.asList(USER);
        }
        // 用户端前台：商品 / 购物车 / 订单 / 客服 / 个人主页 / 费用账单（管理员看总账）
        if (path.startsWith("/front") || path.startsWith("/user/profile") || path.startsWith("/user/password")) {
            return ALL;
        }
        if (path.startsWith("/statistics") || path.startsWith("/admin")) {
            return ADMIN_ONLY;
        }
        // 品牌与商品的增删改查全部是后台能力，普通用户不得进入（含 GET 表单页）
        if (path.startsWith("/brand") || path.startsWith("/product")) {
            return ADMIN_ONLY;
        }
        if (path.startsWith("/authentication")) {
            return STAFF;
        }
        // 后台寄售单：只有管理员与鉴定师可见，卖家在前台只看自己的单
        if (path.startsWith("/consignment")) {
            return STAFF;
        }
        return null;
    }
}
