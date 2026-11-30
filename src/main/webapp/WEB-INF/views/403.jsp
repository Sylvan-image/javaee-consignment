<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>403 无权访问 | 奢侈品寄售鉴定平台</title>
    <link href="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<main class="container py-5">
    <div class="card shadow-sm mx-auto" style="max-width: 560px;">
        <div class="card-body p-4 text-center">
            <div class="display-6 text-secondary mb-2">403</div>
            <h1 class="h5 mb-3">${empty message ? '当前角色无权访问该功能' : message}</h1>
            <p class="text-muted small mb-4">
                当前登录用户：<strong>${sessionScope.sessionUser.username}</strong>
                <c:choose>
                    <c:when test="${sessionScope.sessionUser.roleId == 1}">（管理员）</c:when>
                    <c:when test="${sessionScope.sessionUser.roleId == 2}">（鉴定师）</c:when>
                    <c:otherwise>（普通用户）</c:otherwise>
                </c:choose>
            </p>
            <p class="text-muted small mb-4">
                可访问范围：品牌与商品维护仅管理员可写；鉴定工单仅管理员与鉴定师；寄售单提交仅管理员与普通用户。
            </p>
            <div class="d-flex justify-content-center gap-2">
                <a class="btn btn-primary btn-sm" href="${pageContext.request.contextPath}/product/list">返回商品列表</a>
                <a class="btn btn-outline-secondary btn-sm" href="${pageContext.request.contextPath}/logout">切换账号</a>
            </div>
        </div>
    </div>
</main>
</body>
</html>
