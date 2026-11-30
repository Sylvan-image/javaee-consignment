<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${brand.id == null ? '新增品牌' : '编辑品牌'} | 奢侈品寄售鉴定平台</title>
    <link href="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<nav class="navbar navbar-expand-lg bg-white border-bottom">
    <div class="container">
        <a class="navbar-brand fw-semibold" href="${pageContext.request.contextPath}/brand/list">奢侈品寄售鉴定平台</a>
        <div class="navbar-nav ms-auto flex-row gap-3 align-items-center">
            <a class="nav-link small" href="${pageContext.request.contextPath}/brand/list">品牌</a>
            <a class="nav-link small" href="${pageContext.request.contextPath}/product/list">商品</a>
            <a class="nav-link small" href="${pageContext.request.contextPath}/consignment/list">寄售单</a>
            <a class="nav-link small" href="${pageContext.request.contextPath}/authentication/list">鉴定工单</a>

            <c:if test="${sessionScope.sessionUser.roleId == 1}"><a class="nav-link small" href="${pageContext.request.contextPath}/statistics/index">统计</a></c:if>
            <c:choose>
                <c:when test="${not empty sessionScope.sessionUser}">
                    <span class="navbar-text small">当前用户：<strong>${sessionScope.sessionUser.username}</strong></span>
                    <a class="nav-link small" href="${pageContext.request.contextPath}/logout">退出登录</a>
                </c:when>
                <c:otherwise>
                    <a class="nav-link small" href="${pageContext.request.contextPath}/login">登录</a>
                    <a class="nav-link small" href="${pageContext.request.contextPath}/register">注册</a>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</nav>

<main class="container py-4">
    <div class="d-flex align-items-center justify-content-between mb-3">
        <h1 class="h4 mb-0">${brand.id == null ? '新增品牌' : '编辑品牌'}</h1>
        <a class="btn btn-sm btn-outline-secondary" href="${pageContext.request.contextPath}/brand/list">返回列表</a>
    </div>

    <div class="card shadow-sm">
        <div class="card-body p-4">
            <c:url var="actionUrl" value="/brand/add"/>
            <c:if test="${brand.id != null}">
                <c:url var="actionUrl" value="/brand/edit/${brand.id}"/>
            </c:if>
            <form method="post" action="${actionUrl}">
                <div class="row g-3">
                    <div class="col-md-6">
                        <label class="form-label" for="brandNameCn">品牌中文名</label>
                        <input class="form-control" id="brandNameCn" name="brandNameCn" value="${brand.brandNameCn}" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label" for="brandNameEn">品牌英文名</label>
                        <input class="form-control" id="brandNameEn" name="brandNameEn" value="${brand.brandNameEn}" required>
                    </div>
                    <div class="col-md-8">
                        <label class="form-label" for="logoUrl">Logo URL</label>
                        <input class="form-control" id="logoUrl" name="logoUrl" value="${brand.logoUrl}">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="sortNo">排序号</label>
                        <input class="form-control" id="sortNo" name="sortNo" type="number" value="${empty brand.sortNo ? 0 : brand.sortNo}" required>
                    </div>
                </div>
                <div class="mt-4 d-flex gap-2">
                    <button class="btn btn-primary" type="submit">保存</button>
                    <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/brand/list">取消</a>
                </div>
            </form>
        </div>
    </div>
</main>

<script src="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.bundle.min.js"></script>
</body>
</html>
