<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>寄售单列表 | 奢侈品寄售鉴定平台</title>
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
        <div>
            <h1 class="h4 mb-1">寄售单</h1>
            <span class="text-muted small">共 ${pageInfo.total} 条，第 ${pageInfo.pageNum}/${pageInfo.pages} 页</span>
        </div>
        <a class="btn btn-primary btn-sm" href="${pageContext.request.contextPath}/consignment/add">新增寄售单</a>
    </div>

    <div class="card shadow-sm mb-3">
        <div class="card-body">
            <form method="get" action="${pageContext.request.contextPath}/consignment/list" class="row g-2 align-items-end">
                <div class="col-md-3">
                    <label class="form-label small" for="status">状态</label>
                    <select class="form-select form-select-sm" id="status" name="status">
                        <option value="">全部状态</option>
                        <option value="0" ${query.status == 0 ? 'selected' : ''}>待收件</option>
                        <option value="1" ${query.status == 1 ? 'selected' : ''}>已收件</option>
                        <option value="2" ${query.status == 2 ? 'selected' : ''}>鉴定中</option>
                        <option value="3" ${query.status == 3 ? 'selected' : ''}>已通过</option>
                        <option value="4" ${query.status == 4 ? 'selected' : ''}>已退回</option>
                    </select>
                </div>
                <div class="col-md-4">
                    <label class="form-label small" for="keyword">用户名关键字</label>
                    <input class="form-control form-control-sm" id="keyword" name="keyword" value="${query.keyword}" placeholder="寄售人用户名">
                </div>
                <div class="col-md-3 d-flex gap-2">
                    <button class="btn btn-sm btn-primary" type="submit">查询</button>
                    <a class="btn btn-sm btn-outline-secondary" href="${pageContext.request.contextPath}/consignment/list">重置</a>
                </div>
            </form>
        </div>
    </div>

    <div class="card shadow-sm">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light">
                <tr>
                    <th scope="col">单号</th>
                    <th scope="col">寄售人</th>
                    <th scope="col">物品</th>
                    <th scope="col">品牌</th>
                    <th scope="col" style="width:110px">期望价</th>
                    <th scope="col" style="width:90px">状态</th>
                    <th scope="col" style="width:150px">收件时间</th>
                    <th scope="col" style="width:150px">提交时间</th>
                    <th scope="col" style="width:260px">操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${pageInfo.list}" var="order">
                    <tr>
                        <td class="small fw-medium">${order.orderNo}</td>
                        <td>${order.sellerName}</td>
                        <td>
                            <div>${order.itemName}</div>
                            <c:if test="${not empty order.remark}">
                                <img src="${order.remark}" alt="${order.itemName}" style="width:48px;height:36px;object-fit:cover" onerror="this.style.display='none'">
                            </c:if>
                        </td>
                        <td>${order.brandName}</td>
                        <td class="text-danger fw-semibold">¥${order.expectedPrice}</td>
                        <td>
                            <c:choose>
                                <c:when test="${order.status == 0}"><span class="badge text-bg-secondary">待收件</span></c:when>
                                <c:when test="${order.status == 1}"><span class="badge text-bg-info">已收件</span></c:when>
                                <c:when test="${order.status == 2}"><span class="badge text-bg-warning">鉴定中</span></c:when>
                                <c:when test="${order.status == 3}"><span class="badge text-bg-success">已通过</span></c:when>
                                <c:when test="${order.status == 4}"><span class="badge text-bg-danger">已退回</span></c:when>
                                <c:otherwise><span class="badge text-bg-light">未知</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="small text-muted">${order.receiveTime}</td>
                        <td class="small text-muted">${order.createTime}</td>
                        <td>
                            <div class="btn-group btn-group-sm" role="group">
                                <a class="btn btn-outline-primary" href="${pageContext.request.contextPath}/consignment/edit/${order.id}">编辑</a>
                                <c:if test="${order.status == 0}">
                                    <form method="post" action="${pageContext.request.contextPath}/consignment/status/${order.id}">
                                        <input type="hidden" name="status" value="1">
                                        <button class="btn btn-outline-info" type="submit">收件</button>
                                    </form>
                                </c:if>
                                <c:if test="${order.status == 1}">
                                    <form method="post" action="${pageContext.request.contextPath}/consignment/status/${order.id}">
                                        <input type="hidden" name="status" value="2">
                                        <button class="btn btn-outline-warning" type="submit">送鉴定</button>
                                    </form>
                                </c:if>
                                <c:if test="${order.status == 2}">
                                    <form method="post" action="${pageContext.request.contextPath}/consignment/status/${order.id}">
                                        <input type="hidden" name="status" value="3">
                                        <button class="btn btn-outline-success" type="submit">通过</button>
                                    </form>
                                    <form method="post" action="${pageContext.request.contextPath}/consignment/status/${order.id}">
                                        <input type="hidden" name="status" value="4">
                                        <button class="btn btn-outline-danger" type="submit">退回</button>
                                    </form>
                                </c:if>
                                <form method="post" action="${pageContext.request.contextPath}/consignment/delete/${order.id}" onsubmit="return confirm('确认删除该寄售单？')">
                                    <button class="btn btn-outline-secondary" type="submit">删除</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty pageInfo.list}">
                    <tr>
                        <td colspan="9" class="text-center text-muted py-4">没有符合条件的寄售单</td>
                    </tr>
                </c:if>
                </tbody>
            </table>
        </div>
        <div class="card-footer bg-white d-flex justify-content-between align-items-center">
            <span class="text-muted small">每页 ${pageInfo.pageSize} 条</span>
            <nav aria-label="寄售单分页">
                <ul class="pagination pagination-sm mb-0">
                    <li class="page-item ${pageInfo.hasPreviousPage ? '' : 'disabled'}">
                        <c:url var="prevUrl" value="/consignment/list">
                            <c:param name="pageNum" value="${pageInfo.prePage}"/>
                            <c:param name="pageSize" value="${pageInfo.pageSize}"/>
                            <c:if test="${not empty query.status}"><c:param name="status" value="${query.status}"/></c:if>
                            <c:if test="${not empty query.keyword}"><c:param name="keyword" value="${query.keyword}"/></c:if>
                        </c:url>
                        <a class="page-link" href="${prevUrl}">上一页</a>
                    </li>
                    <c:forEach items="${pageInfo.navigatepageNums}" var="num">
                        <li class="page-item ${num == pageInfo.pageNum ? 'active' : ''}">
                            <c:url var="pageUrl" value="/consignment/list">
                                <c:param name="pageNum" value="${num}"/>
                                <c:param name="pageSize" value="${pageInfo.pageSize}"/>
                                <c:if test="${not empty query.status}"><c:param name="status" value="${query.status}"/></c:if>
                                <c:if test="${not empty query.keyword}"><c:param name="keyword" value="${query.keyword}"/></c:if>
                            </c:url>
                            <a class="page-link" href="${pageUrl}">${num}</a>
                        </li>
                    </c:forEach>
                    <li class="page-item ${pageInfo.hasNextPage ? '' : 'disabled'}">
                        <c:url var="nextUrl" value="/consignment/list">
                            <c:param name="pageNum" value="${pageInfo.nextPage}"/>
                            <c:param name="pageSize" value="${pageInfo.pageSize}"/>
                            <c:if test="${not empty query.status}"><c:param name="status" value="${query.status}"/></c:if>
                            <c:if test="${not empty query.keyword}"><c:param name="keyword" value="${query.keyword}"/></c:if>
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
