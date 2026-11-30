<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${authentication.id == null ? '录入鉴定结论' : '编辑鉴定结论'} | 奢侈品寄售鉴定平台</title>
    <link href="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<nav class="navbar navbar-expand-lg bg-white border-bottom">
    <div class="container">
        <a class="navbar-brand fw-semibold" href="${pageContext.request.contextPath}/authentication/list">奢侈品寄售鉴定平台</a>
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
        <h1 class="h4 mb-0">${authentication.id == null ? '录入鉴定结论' : '编辑鉴定结论'}</h1>
        <a class="btn btn-sm btn-outline-secondary" href="${pageContext.request.contextPath}/authentication/list">返回列表</a>
    </div>

    <div class="card shadow-sm">
        <div class="card-body p-4">
            <c:url var="actionUrl" value="/authentication/add"/>
            <c:if test="${authentication.id != null}">
                <c:url var="actionUrl" value="/authentication/edit/${authentication.id}"/>
            </c:if>
            <form method="post" action="${actionUrl}">
                <div class="row g-3">
                    <div class="col-md-6">
                        <label class="form-label" for="consignmentId">寄售单</label>
                        <select class="form-select" id="consignmentId" name="consignmentId" required>
                            <option value="">请选择寄售单</option>
                            <c:forEach items="${consignments}" var="order">
                                <option value="${order.id}" ${authentication.consignmentId == order.id ? 'selected' : ''}>${order.orderNo} - ${order.itemName}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label" for="authenticatorId">鉴定师</label>
                        <select class="form-select" id="authenticatorId" name="authenticatorId" required>
                            <option value="">请选择鉴定师</option>
                            <c:forEach items="${authenticators}" var="user">
                                <option value="${user.id}" ${authentication.authenticatorId == user.id ? 'selected' : ''}>${user.username} - ${user.realName}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="result">鉴定结论</label>
                        <select class="form-select" id="result" name="result" required>
                            <option value="0" ${authentication.result == 0 ? 'selected' : ''}>待复核</option>
                            <option value="1" ${authentication.result == 1 ? 'selected' : ''}>真品</option>
                            <option value="2" ${authentication.result == 2 ? 'selected' : ''}>假货</option>
                        </select>
                    </div>
                    <div class="col-md-8">
                        <label class="form-label" for="evidenceUrl">凭证图 URL</label>
                        <input class="form-control" id="evidenceUrl" name="evidenceUrl" value="${authentication.evidenceUrl}" placeholder="https://...">
                    </div>
                    <div class="col-12">
                        <label class="form-label" for="remark">鉴定意见</label>
                        <textarea class="form-control" id="remark" name="remark" rows="3">${authentication.remark}</textarea>
                    </div>
                </div>
                <div class="mt-4 d-flex gap-2">
                    <button class="btn btn-primary" type="submit">保存</button>
                    <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/authentication/list">取消</a>
                </div>
            </form>
        </div>
    </div>
</main>

<script src="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.bundle.min.js"></script>
</body>
</html>
