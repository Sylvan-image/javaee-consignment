<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${product.id == null ? '新增商品' : '编辑商品'} | 奢侈品寄售鉴定平台</title>
    <link href="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<nav class="navbar navbar-expand-lg bg-white border-bottom">
    <div class="container">
        <a class="navbar-brand fw-semibold" href="${pageContext.request.contextPath}/product/list">奢侈品寄售鉴定平台</a>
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
        <h1 class="h4 mb-0">${product.id == null ? '新增商品' : '编辑商品'}</h1>
        <a class="btn btn-sm btn-outline-secondary" href="${pageContext.request.contextPath}/product/list">返回列表</a>
    </div>

    <div class="card shadow-sm">
        <div class="card-body p-4">
            <c:url var="actionUrl" value="/product/add"/>
            <c:if test="${product.id != null}">
                <c:url var="actionUrl" value="/product/edit/${product.id}"/>
            </c:if>
            <form method="post" action="${actionUrl}" enctype="multipart/form-data">
                <div class="row g-3">
                    <div class="col-md-4">
                        <label class="form-label" for="productNo">商品编号</label>
                        <input class="form-control" id="productNo" name="productNo" value="${product.productNo}" required>
                    </div>
                    <div class="col-md-8">
                        <label class="form-label" for="title">商品标题</label>
                        <input class="form-control" id="title" name="title" value="${product.title}" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="brandId">品牌</label>
                        <select class="form-select" id="brandId" name="brandId" required>
                            <option value="">请选择品牌</option>
                            <c:forEach items="${brands}" var="brand">
                                <option value="${brand.id}" ${product.brandId == brand.id ? 'selected' : ''}>${brand.brandNameCn}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="categoryId">品类</label>
                        <select class="form-select" id="categoryId" name="categoryId" required>
                            <option value="">请选择品类</option>
                            <c:forEach items="${categories}" var="category">
                                <option value="${category.id}" ${product.categoryId == category.id ? 'selected' : ''}>${category.categoryName}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="consignmentId">来源寄售单 ID</label>
                        <input class="form-control" id="consignmentId" name="consignmentId" type="number" value="${product.consignmentId}">
                    </div>
                    <div class="col-md-3">
                        <label class="form-label" for="price">售价</label>
                        <input class="form-control" id="price" name="price" type="number" step="0.01" value="${empty product.price ? 0 : product.price}" required>
                    </div>
                    <div class="col-md-3">
                        <label class="form-label" for="originalPrice">原价</label>
                        <input class="form-control" id="originalPrice" name="originalPrice" type="number" step="0.01" value="${product.originalPrice}">
                    </div>
                    <div class="col-md-3">
                        <label class="form-label" for="stock">库存</label>
                        <input class="form-control" id="stock" name="stock" type="number" value="${empty product.stock ? 1 : product.stock}" required>
                    </div>
                    <div class="col-md-3">
                        <label class="form-label" for="status">状态</label>
                        <select class="form-select" id="status" name="status" required>
                            <option value="0" ${product.status == 0 ? 'selected' : ''}>已下架</option>
                            <option value="1" ${empty product.status || product.status == 1 ? 'selected' : ''}>已上架</option>
                            <option value="2" ${product.status == 2 ? 'selected' : ''}>已售出</option>
                        </select>
                    </div>
                    <div class="col-md-8">
                        <label class="form-label" for="coverUrl">封面图 URL</label>
                        <input class="form-control" id="coverUrl" name="coverUrl" value="${product.coverUrl}" placeholder="https://... 或 /upload/xxx.jpg">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="image">上传封面图</label>
                        <input class="form-control" id="image" name="image" type="file" accept="image/*">
                        <div class="form-text">jpg/jpeg/png/gif/webp，≤5MB；上传后覆盖封面图 URL。</div>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="publishTime">上架时间</label>
                        <input class="form-control" id="publishTime" name="publishTime" value="${product.publishTime}" placeholder="yyyy-MM-ddTHH:mm:ss">
                    </div>
                    <div class="col-12">
                        <label class="form-label" for="description">商品描述</label>
                        <textarea class="form-control" id="description" name="description" rows="3">${product.description}</textarea>
                    </div>
                </div>
                <c:if test="${not empty product.coverUrl}">
                    <div class="mt-3">
                        <div class="text-muted small mb-1">当前封面图</div>
                        <c:choose>
                            <c:when test="${fn:startsWith(product.coverUrl, 'http')}">
                                <img src="${product.coverUrl}" alt="封面" class="border rounded" style="max-height:140px">
                            </c:when>
                            <c:otherwise>
                                <img src="${pageContext.request.contextPath}${product.coverUrl}" alt="封面" class="border rounded" style="max-height:140px">
                            </c:otherwise>
                        </c:choose>
                    </div>
                </c:if>
                <div class="mt-4 d-flex gap-2">
                    <button class="btn btn-primary" type="submit">保存</button>
                    <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/product/list">取消</a>
                </div>
            </form>
        </div>
    </div>
</main>

<script src="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.bundle.min.js"></script>
</body>
</html>
