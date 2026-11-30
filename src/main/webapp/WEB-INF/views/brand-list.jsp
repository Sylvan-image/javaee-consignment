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
        <div>
            <h1 class="h4 mb-1">品牌字典</h1>
            <span class="text-muted small">共 ${pageInfo.total} 条，第 ${pageInfo.pageNum}/${pageInfo.pages} 页</span>
        </div>
        <a class="btn btn-primary btn-sm" href="${pageContext.request.contextPath}/brand/add">新增品牌</a>
    </div>

    <div class="card shadow-sm">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light">
                <tr>
                    <th scope="col" style="width:80px">ID</th>
                    <th scope="col">中文名</th>
                    <th scope="col">英文名</th>
                    <th scope="col">Logo</th>
                    <th scope="col" style="width:100px">排序号</th>
                    <th scope="col" style="width:180px">操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${pageInfo.list}" var="brand">
                    <tr>
                        <td class="text-muted">${brand.id}</td>
                        <td class="fw-medium">${brand.brandNameCn}</td>
                        <td>${brand.brandNameEn}</td>
                        <td>
                            <c:choose>
                                <c:when test="${not empty brand.logoUrl}">
                                    <img src="${brand.logoUrl}" alt="${brand.brandNameCn}" style="width:32px;height:32px;object-fit:cover">
                                </c:when>
                                <c:otherwise>
                                    <span class="text-muted">无</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="text-muted">${brand.sortNo}</td>
                        <td>
                            <div class="btn-group btn-group-sm" role="group">
                                <a class="btn btn-outline-primary" href="${pageContext.request.contextPath}/brand/edit/${brand.id}">编辑</a>
                                <form method="post" action="${pageContext.request.contextPath}/brand/delete/${brand.id}" onsubmit="return confirm('确认删除该品牌？')">
                                    <button class="btn btn-outline-danger" type="submit">删除</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty pageInfo.list}">
                    <tr>
                        <td colspan="6" class="text-center text-muted py-4">暂无数据</td>
                    </tr>
                </c:if>
                </tbody>
            </table>
        </div>
        <div class="card-footer bg-white d-flex justify-content-between align-items-center">
            <span class="text-muted small">每页 ${pageInfo.pageSize} 条</span>
            <nav aria-label="品牌分页">
                <ul class="pagination pagination-sm mb-0">
                    <li class="page-item ${pageInfo.hasPreviousPage ? '' : 'disabled'}">
                        <a class="page-link" href="${pageContext.request.contextPath}/brand/list?pageNum=${pageInfo.prePage}&pageSize=${pageInfo.pageSize}">上一页</a>
                    </li>
                    <c:forEach items="${pageInfo.navigatepageNums}" var="num">
                        <li class="page-item ${num == pageInfo.pageNum ? 'active' : ''}">
                            <a class="page-link" href="${pageContext.request.contextPath}/brand/list?pageNum=${num}&pageSize=${pageInfo.pageSize}">${num}</a>
                        </li>
                    </c:forEach>
                    <li class="page-item ${pageInfo.hasNextPage ? '' : 'disabled'}">
                        <a class="page-link" href="${pageContext.request.contextPath}/brand/list?pageNum=${pageInfo.nextPage}&pageSize=${pageInfo.pageSize}">下一页</a>
                    </li>
                </ul>
            </nav>
        </div>
    </div>
</main>

<script src="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.bundle.min.js"></script>
</body>
</html>
