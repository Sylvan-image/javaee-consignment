package com.example.consignment.interceptor;

import com.example.consignment.entity.User;
import org.springframework.web.servlet.HandlerInterceptor;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.Arrays;
import java.util.List;

public class RoleInterceptor implements HandlerInterceptor {

    private static final int ADMIN = 1;
    private static final int AUTHENTICATOR = 2;
    private static final int SELLER = 3;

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
        int roleId = user.getRoleId() == null ? SELLER : user.getRoleId().intValue();

        String path = request.getRequestURI().substring(request.getContextPath().length());
        List<Integer> allowed = allowedRoles(path, request.getMethod());
        if (allowed == null || allowed.contains(roleId)) {
            return true;
        }

        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
        request.setAttribute("message", "当前角色无权访问该功能");
        request.setAttribute("roleId", roleId);
        request.getRequestDispatcher("/WEB-INF/views/403.jsp").forward(request, response);
        return false;
    }

    private List<Integer> allowedRoles(String path, String method) {
        boolean readOnly = "GET".equalsIgnoreCase(method);
        if (path.startsWith("/statistics")) {
            return Arrays.asList(ADMIN);
        }
        if (path.startsWith("/brand") || path.startsWith("/product")) {
            return readOnly ? null : Arrays.asList(ADMIN);
        }
        if (path.startsWith("/authentication")) {
            return Arrays.asList(ADMIN, AUTHENTICATOR);
        }
        if (path.startsWith("/consignment")) {
            return readOnly ? null : Arrays.asList(ADMIN, SELLER);
        }
        return null;
    }
}
