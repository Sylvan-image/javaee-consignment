<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${order.id == null ? '新增寄售单' : '编辑寄售单'} | 奢侈品寄售鉴定平台</title>
    <link href="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<nav class="navbar navbar-expand-lg bg-white border-bottom">
    <div class="container">
        <a class="navbar-brand fw-semibold" href="${pageContext.request.contextPath}/consignment/list">奢侈品寄售鉴定平台</a>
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
        <h1 class="h4 mb-0">${order.id == null ? '新增寄售单' : '编辑寄售单'}</h1>
        <a class="btn btn-sm btn-outline-secondary" href="${pageContext.request.contextPath}/consignment/list">返回列表</a>
    </div>

    <div class="card shadow-sm">
        <div class="card-body p-4">
            <c:if test="${order.id != null}">
                <div class="alert alert-light border small mb-4">
                    单号：${order.orderNo}；寄售人：${order.sellerName}；当前状态：
                    <c:choose>
                        <c:when test="${order.status == 0}">待收件</c:when>
                        <c:when test="${order.status == 1}">已收件</c:when>
                        <c:when test="${order.status == 2}">鉴定中</c:when>
                        <c:when test="${order.status == 3}">已通过</c:when>
                        <c:when test="${order.status == 4}">已退回</c:when>
                    </c:choose>
                    。状态请在列表中按流程流转。
                </div>
            </c:if>
            <c:url var="actionUrl" value="/consignment/add"/>
            <c:if test="${order.id != null}">
                <c:url var="actionUrl" value="/consignment/edit/${order.id}"/>
            </c:if>
            <form method="post" action="${actionUrl}">
                <div class="row g-3">
                    <div class="col-md-8">
                        <label class="form-label" for="itemName">物品名称</label>
                        <input class="form-control" id="itemName" name="itemName" value="${order.itemName}" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="expectedPrice">期望价</label>
                        <input class="form-control" id="expectedPrice" name="expectedPrice" type="number" step="0.01" value="${empty order.expectedPrice ? 0 : order.expectedPrice}" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label" for="brandId">品牌</label>
                        <select class="form-select" id="brandId" name="brandId" required>
                            <option value="">请选择品牌</option>
                            <c:forEach items="${brands}" var="brand">
                                <option value="${brand.id}" ${order.brandId == brand.id ? 'selected' : ''}>${brand.brandNameCn}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label" for="categoryId">品类</label>
                        <select class="form-select" id="categoryId" name="categoryId">
                            <option value="">请选择品类</option>
                            <c:forEach items="${categories}" var="category">
                                <option value="${category.id}" ${order.categoryId == category.id ? 'selected' : ''}>${category.categoryName}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-12">
                        <label class="form-label" for="itemDesc">物品描述</label>
                        <textarea class="form-control" id="itemDesc" name="itemDesc" rows="3">${order.itemDesc}</textarea>
                    </div>
                    <div class="col-12">
                        <label class="form-label" for="remark">图片 URL</label>
                        <input class="form-control" id="remark" name="remark" value="${order.remark}" placeholder="https://...">
                    </div>
                </div>
                <div class="mt-4 d-flex gap-2">
                    <button class="btn btn-primary" type="submit">保存</button>
                    <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/consignment/list">取消</a>
                </div>
            </form>
        </div>
    </div>
</main>

<script src="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.bundle.min.js"></script>
</body>
</html>
