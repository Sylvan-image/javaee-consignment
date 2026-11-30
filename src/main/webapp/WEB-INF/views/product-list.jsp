<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>商品列表 | 奢侈品寄售鉴定平台</title>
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
        <div>
            <h1 class="h4 mb-1">商品管理</h1>
            <span class="text-muted small">共 ${pageInfo.total} 条，第 ${pageInfo.pageNum}/${pageInfo.pages} 页</span>
        </div>
        <a class="btn btn-primary btn-sm" href="${pageContext.request.contextPath}/product/add">新增商品</a>
    </div>

    <div class="card shadow-sm mb-3">
        <div class="card-body">
            <form method="get" action="${pageContext.request.contextPath}/product/list" class="row g-2 align-items-end">
                <div class="col-md-2">
                    <label class="form-label small" for="brandId">品牌</label>
                    <select class="form-select form-select-sm" id="brandId" name="brandId">
                        <option value="">全部品牌</option>
                        <c:forEach items="${brands}" var="brand">
                            <option value="${brand.id}" ${query.brandId == brand.id ? 'selected' : ''}>${brand.brandNameCn}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-2">
                    <label class="form-label small" for="categoryId">品类</label>
                    <select class="form-select form-select-sm" id="categoryId" name="categoryId">
                        <option value="">全部品类</option>
                        <c:forEach items="${categories}" var="category">
                            <option value="${category.id}" ${query.categoryId == category.id ? 'selected' : ''}>${category.categoryName}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-2">
                    <label class="form-label small" for="keyword">关键词</label>
                    <input class="form-control form-control-sm" id="keyword" name="keyword" value="${query.keyword}" placeholder="标题或编号">
                </div>
                <div class="col-md-1">
                    <label class="form-label small" for="minPrice">最低价</label>
                    <input class="form-control form-control-sm" id="minPrice" name="minPrice" type="number" step="0.01" value="${query.minPrice}">
                </div>
                <div class="col-md-1">
                    <label class="form-label small" for="maxPrice">最高价</label>
                    <input class="form-control form-control-sm" id="maxPrice" name="maxPrice" type="number" step="0.01" value="${query.maxPrice}">
                </div>
                <div class="col-md-2">
                    <label class="form-label small" for="status">状态</label>
                    <select class="form-select form-select-sm" id="status" name="status">
                        <option value="">全部状态</option>
                        <option value="0" ${query.status == 0 ? 'selected' : ''}>已下架</option>
                        <option value="1" ${query.status == 1 ? 'selected' : ''}>已上架</option>
                        <option value="2" ${query.status == 2 ? 'selected' : ''}>已售出</option>
                    </select>
                </div>
                <div class="col-md-2 d-flex gap-2">
                    <button class="btn btn-sm btn-primary" type="submit">查询</button>
                    <a class="btn btn-sm btn-outline-secondary" href="${pageContext.request.contextPath}/product/list">重置</a>
                </div>
            </form>
        </div>
    </div>

    <div class="card shadow-sm">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light">
                <tr>
                    <th scope="col" style="width:72px">封面</th>
                    <th scope="col" style="width:80px">ID</th>
                    <th scope="col">商品编号</th>
                    <th scope="col">标题</th>
                    <th scope="col">品牌</th>
                    <th scope="col">品类</th>
                    <th scope="col" style="width:110px">售价</th>
                    <th scope="col" style="width:90px">状态</th>
                    <th scope="col" style="width:180px">操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${pageInfo.list}" var="product">
                    <tr>
                        <td>
                            <c:choose>
                                <c:when test="${not empty product.coverUrl}">
                                    <c:choose>
                                        <c:when test="${fn:startsWith(product.coverUrl, 'http')}">
                                            <img src="${product.coverUrl}" alt="${product.title}" style="width:56px;height:42px;object-fit:cover" onerror="this.style.display='none'">
                                        </c:when>
                                        <c:otherwise>
                                            <img src="${pageContext.request.contextPath}${product.coverUrl}" alt="${product.title}" style="width:56px;height:42px;object-fit:cover" onerror="this.style.display='none'">
                                        </c:otherwise>
                                    </c:choose>
                                </c:when>
                                <c:otherwise>
                                    <span class="text-muted small">无图</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="text-muted">${product.id}</td>
                        <td class="small">${product.productNo}</td>
                        <td class="fw-medium">${product.title}</td>
                        <td>${product.brandName}</td>
                        <td>${product.categoryName}</td>
                        <td class="text-danger fw-semibold">¥${product.price}</td>
                        <td>
                            <c:choose>
                                <c:when test="${product.status == 0}">
                                    <span class="badge text-bg-secondary">已下架</span>
                                </c:when>
                                <c:when test="${product.status == 1}">
                                    <span class="badge text-bg-success">已上架</span>
                                </c:when>
                                <c:when test="${product.status == 2}">
                                    <span class="badge text-bg-dark">已售出</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge text-bg-light">未知</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <div class="btn-group btn-group-sm" role="group">
                                <a class="btn btn-outline-primary" href="${pageContext.request.contextPath}/product/edit/${product.id}">编辑</a>
                                <form method="post" action="${pageContext.request.contextPath}/product/delete/${product.id}" onsubmit="return confirm('确认删除该商品？')">
                                    <button class="btn btn-outline-danger" type="submit">删除</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty pageInfo.list}">
                    <tr>
                        <td colspan="9" class="text-center text-muted py-4">没有符合条件的商品</td>
                    </tr>
                </c:if>
                </tbody>
            </table>
        </div>
        <div class="card-footer bg-white d-flex justify-content-between align-items-center">
            <span class="text-muted small">每页 ${pageInfo.pageSize} 条</span>
            <nav aria-label="商品分页">
                <ul class="pagination pagination-sm mb-0">
                    <li class="page-item ${pageInfo.hasPreviousPage ? '' : 'disabled'}">
                        <c:url var="prevUrl" value="/product/list">
                            <c:param name="pageNum" value="${pageInfo.prePage}"/>
                            <c:param name="pageSize" value="${pageInfo.pageSize}"/>
                            <c:if test="${not empty query.brandId}"><c:param name="brandId" value="${query.brandId}"/></c:if>
                            <c:if test="${not empty query.categoryId}"><c:param name="categoryId" value="${query.categoryId}"/></c:if>
                            <c:if test="${not empty query.keyword}"><c:param name="keyword" value="${query.keyword}"/></c:if>
                            <c:if test="${not empty query.minPrice}"><c:param name="minPrice" value="${query.minPrice}"/></c:if>
                            <c:if test="${not empty query.maxPrice}"><c:param name="maxPrice" value="${query.maxPrice}"/></c:if>
                            <c:if test="${not empty query.status}"><c:param name="status" value="${query.status}"/></c:if>
                        </c:url>
                        <a class="page-link" href="${prevUrl}">上一页</a>
                    </li>
                    <c:forEach items="${pageInfo.navigatepageNums}" var="num">
                        <li class="page-item ${num == pageInfo.pageNum ? 'active' : ''}">
                            <c:url var="pageUrl" value="/product/list">
                                <c:param name="pageNum" value="${num}"/>
                                <c:param name="pageSize" value="${pageInfo.pageSize}"/>
                                <c:if test="${not empty query.brandId}"><c:param name="brandId" value="${query.brandId}"/></c:if>
                                <c:if test="${not empty query.categoryId}"><c:param name="categoryId" value="${query.categoryId}"/></c:if>
                                <c:if test="${not empty query.keyword}"><c:param name="keyword" value="${query.keyword}"/></c:if>
                                <c:if test="${not empty query.minPrice}"><c:param name="minPrice" value="${query.minPrice}"/></c:if>
                                <c:if test="${not empty query.maxPrice}"><c:param name="maxPrice" value="${query.maxPrice}"/></c:if>
                                <c:if test="${not empty query.status}"><c:param name="status" value="${query.status}"/></c:if>
                            </c:url>
                            <a class="page-link" href="${pageUrl}">${num}</a>
                        </li>
                    </c:forEach>
                    <li class="page-item ${pageInfo.hasNextPage ? '' : 'disabled'}">
                        <c:url var="nextUrl" value="/product/list">
                            <c:param name="pageNum" value="${pageInfo.nextPage}"/>
                            <c:param name="pageSize" value="${pageInfo.pageSize}"/>
                            <c:if test="${not empty query.brandId}"><c:param name="brandId" value="${query.brandId}"/></c:if>
                            <c:if test="${not empty query.categoryId}"><c:param name="categoryId" value="${query.categoryId}"/></c:if>
                            <c:if test="${not empty query.keyword}"><c:param name="keyword" value="${query.keyword}"/></c:if>
                            <c:if test="${not empty query.minPrice}"><c:param name="minPrice" value="${query.minPrice}"/></c:if>
                            <c:if test="${not empty query.maxPrice}"><c:param name="maxPrice" value="${query.maxPrice}"/></c:if>
                            <c:if test="${not empty query.status}"><c:param name="status" value="${query.status}"/></c:if>
                        </c:url>
                        <a class="page-link" href="${nextUrl}">下一页</a>
                    </li>
                </ul>
            </nav>
        </div>
    </div>
</main>

<script src="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.bundle.min.js"></script>
</body>
</html>
