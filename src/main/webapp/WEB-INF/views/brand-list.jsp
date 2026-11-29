<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>品牌列表 | 奢侈品寄售鉴定平台</title>
    <link href="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<nav class="navbar navbar-expand-lg bg-white border-bottom">
    <div class="container">
        <a class="navbar-brand fw-semibold" href="${pageContext.request.contextPath}/brand/list">奢侈品寄售鉴定平台</a>
        <span class="navbar-text small text-muted">SSM 骨架自检页</span>
    </div>
</nav>

<main class="container py-4">
    <div class="d-flex align-items-baseline justify-content-between mb-3">
        <h1 class="h4 mb-0">品牌字典</h1>
        <span class="text-muted small">共 ${brands.size()} 条</span>
    </div>

    <div class="card shadow-sm">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light">
                <tr>
                    <th scope="col" style="width:80px">ID</th>
                    <th scope="col">中文名</th>
                    <th scope="col">英文名</th>
                    <th scope="col" style="width:100px">排序号</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${brands}" var="brand">
                    <tr>
                        <td class="text-muted">${brand.id}</td>
                        <td class="fw-medium">${brand.brandNameCn}</td>
                        <td>${brand.brandNameEn}</td>
                        <td class="text-muted">${brand.sortNo}</td>
                    </tr>
                </c:forEach>
                <c:if test="${empty brands}">
                    <tr>
                        <td colspan="4" class="text-center text-muted py-4">没有数据，请先执行 db.sql</td>
                    </tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <p class="text-muted small mt-3 mb-0">
        数据来源：MySQL <code>consignment.brand</code>；接口自检：<code>/brand/api/list</code>
    </p>
</main>

<script src="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.bundle.min.js"></script>
</body>
</html>
