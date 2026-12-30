package com.example.consignment.common;

import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import javax.servlet.http.HttpServletRequest;

/**
 * 操作成功后回跳到提交表单里带的 returnUrl（原始筛选 + 分页 + 锚点），
 * 而不是无条件跳回列表首页。做白名单校验，避免开放重定向。
 */
public final class RedirectSupport {

    private RedirectSupport() {
    }

    public static String back(String fallback) {
        String url = null;
        ServletRequestAttributes attrs =
                (ServletRequestAttributes) RequestContextHolder.getRequestAttributes();
        if (attrs != null) {
            HttpServletRequest request = attrs.getRequest();
            url = request.getParameter("returnUrl");
        }
        if (!isSafe(url)) {
            url = fallback;
        }
        int hash = url.indexOf('#');
        if (hash >= 0) {
            String fragment = url.substring(hash + 1);
            if (!fragment.matches("[A-Za-z0-9_-]{1,64}")) {
                url = url.substring(0, hash);
            }
        }
        return "redirect:" + url;
    }

    private static boolean isSafe(String url) {
        if (url == null || url.isEmpty()) {
            return false;
        }
        url = url.trim();
        return url.startsWith("/")
                && !url.startsWith("//")
                && !url.contains("\\")
                && !url.contains("http:")
                && !url.contains("https:")
                && !url.matches(".*\\s.*")
                && !url.contains(";");
    }
}
