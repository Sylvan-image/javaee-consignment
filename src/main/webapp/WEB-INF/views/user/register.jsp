<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>注册 | 奢侈品寄售鉴定平台</title>
    <link href="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<nav class="navbar navbar-expand-lg bg-white border-bottom">
    <div class="container">
        <a class="navbar-brand fw-semibold" href="${pageContext.request.contextPath}/brand/list">奢侈品寄售鉴定平台</a>
        <div class="navbar-nav ms-auto flex-row gap-3 align-items-center">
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

<main class="container py-5">
    <div class="card shadow-sm mx-auto" style="max-width: 560px">
        <div class="card-body p-4">
            <h1 class="h4 mb-4">注册新账号</h1>
            <form method="post" action="${pageContext.request.contextPath}/register">
                <div class="row g-3">
                    <div class="col-12">
                        <label class="form-label" for="username">用户名</label>
                        <input class="form-control" id="username" name="username" value="${user.username}" required autofocus>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label" for="password">密码</label>
                        <input class="form-control" id="password" name="password" type="password" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label" for="phone">手机号</label>
                        <input class="form-control" id="phone" name="phone" value="${user.phone}" required>
                    </div>
                    <div class="col-12">
                        <label class="form-label" for="realName">姓名或昵称</label>
                        <input class="form-control" id="realName" name="realName" value="${user.realName}">
                    </div>
                </div>
                <div class="d-grid mt-4">
                    <button class="btn btn-primary" type="submit">注册</button>
                </div>
            </form>
            <p class="text-muted small text-center mb-0 mt-3">
                已有账号？<a href="${pageContext.request.contextPath}/login">返回登录</a>
            </p>
        </div>
    </div>
</main>

<script src="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.bundle.min.js"></script>
</body>
</html>
