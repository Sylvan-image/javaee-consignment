<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${param.title} | AURUM 奢侈品寄售鉴定</title>
    <link href="${ctx}/static/css/app.css" rel="stylesheet">
</head>
<body>

<div class="topbar">
    <div class="wrap">
        <span>专业鉴定 · 逐件验真</span>
        <span class="topbar-mid">全程可追溯 · 顺丰保价寄送</span>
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
        <a class="wordmark" href="${ctx}/product/list">Aurum<small>奢侈品寄售鉴定</small></a>
        <nav class="mast-nav">
            <a class="${param.active == 'brand' ? 'is-active' : ''}" href="${ctx}/brand/list">品牌</a>
            <a class="${param.active == 'product' ? 'is-active' : ''}" href="${ctx}/product/list">商品</a>
            <a class="${param.active == 'consignment' ? 'is-active' : ''}" href="${ctx}/consignment/list">寄售单</a>
            <a class="${param.active == 'authentication' ? 'is-active' : ''}" href="${ctx}/authentication/list">鉴定工单</a>
            <c:if test="${sessionScope.sessionUser.roleId == 1}">
                <a class="${param.active == 'statistics' ? 'is-active' : ''}" href="${ctx}/statistics/index">统计</a>
            </c:if>
        </nav>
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
