<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="roleId" value="${sessionScope.sessionUser.roleId}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${param.title} | AURUM 奢侈品寄售鉴定</title>
    <link href="${ctx}/static/css/app.css?v=6" rel="stylesheet">
    <link href="${ctx}/static/css/front.css?v=6" rel="stylesheet">
</head>
<body>

<div class="topbar">
    <div class="wrap">
        <span><c:if test="${roleId != 3}">专业鉴定 · 逐件验真</c:if></span>
        <span class="topbar-mid"><c:if test="${roleId == 3}">逐件鉴定 · 正品保障 · 全场包邮</c:if></span>
        <span class="topbar-right">
            <c:choose>
                <c:when test="${not empty sessionScope.sessionUser}">
                    <span>${sessionScope.sessionUser.username}</span>
                    <a href="${ctx}/logout">退出</a>
                </c:when>
                <c:otherwise>
                    <a href="${ctx}/login">登录</a>
                    <a href="${ctx}/register">注册</a>
                </c:otherwise>
            </c:choose>
        </span>
    </div>
</div>

<header class="masthead">
    <div class="wrap">
        <c:choose>
            <c:when test="${roleId == 3}">
                <a class="wordmark" href="${ctx}/front/mall">Aurum<small>奢侈品寄售鉴定</small></a>
                <nav class="mast-nav" aria-label="用户端导航">
                    <a class="${param.active == 'mall' ? 'is-active' : ''}" href="${ctx}/front/mall">商品</a>
                    <a class="${param.active == 'cart' ? 'is-active' : ''}" href="${ctx}/front/cart">购物车</a>
                    <a class="${param.active == 'consignments' ? 'is-active' : ''}" href="${ctx}/front/consignments">我的寄售</a>
                    <a class="${param.active == 'orders' ? 'is-active' : ''}" href="${ctx}/front/orders">订单</a>
                    <a class="${param.active == 'service' ? 'is-active' : ''}" href="${ctx}/front/service">人工客服</a>
                    <a class="${param.active == 'profile' ? 'is-active' : ''}" href="${ctx}/user/profile">个人主页</a>
                </nav>
            </c:when>
            <c:otherwise>
                <a class="wordmark" href="${ctx}/statistics/index">Aurum<small>管理后台</small></a>
                <nav class="mast-nav" aria-label="后台导航">
                    <a class="${param.active == 'statistics' ? 'is-active' : ''}" href="${ctx}/statistics/index">经营统计</a>
                    <a class="${param.active == 'consignment' ? 'is-active' : ''}" href="${ctx}/consignment/list">寄售单</a>
                    <a class="${param.active == 'authentication' ? 'is-active' : ''}" href="${ctx}/authentication/list">鉴定工单</a>
                    <c:if test="${roleId == 1}">
                        <a class="${param.active == 'admin-orders' ? 'is-active' : ''}" href="${ctx}/admin/orders">订单管理</a>
                        <a class="${param.active == 'admin-users' ? 'is-active' : ''}" href="${ctx}/admin/users">用户管理</a>
                        <a class="${param.active == 'settlements' ? 'is-active' : ''}" href="${ctx}/admin/settlements">结算单</a>
                        <a class="${param.active == 'bills' ? 'is-active' : ''}" href="${ctx}/front/bills">费用账单</a>
                    </c:if>
                    <a class="${param.active == 'service' ? 'is-active' : ''}" href="${ctx}/front/service">客服工单</a>
                    <a class="${param.active == 'brand' ? 'is-active' : ''}" href="${ctx}/brand/list">合作品牌商</a>
                    <a class="${param.active == 'product' ? 'is-active' : ''}" href="${ctx}/product/list">商品</a>
                </nav>
            </c:otherwise>
        </c:choose>
        <div class="mast-right">
            <c:if test="${not empty sessionScope.sessionUser}">
                <span class="who">当前 <b>${sessionScope.sessionUser.username}</b></span>
            </c:if>
            <c:if test="${not empty param.action and not empty param.actionHref}">
                <a class="icon-link" href="${ctx}${param.actionHref}">${param.action}</a>
            </c:if>
        </div>
    </div>
</header>

<main class="page">
    <div class="wrap">
        <c:if test="${not empty ok}"><div class="f-notice f-notice-ok" role="status"><c:out value="${ok}"/></div></c:if>
        <c:if test="${not empty error}"><div class="f-notice f-notice-bad" role="alert"><c:out value="${error}"/></div></c:if>
