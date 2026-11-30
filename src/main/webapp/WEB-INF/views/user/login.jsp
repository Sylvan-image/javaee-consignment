<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>登录 | AURUM 奢侈品寄售鉴定</title>
    <link href="${ctx}/static/css/app.css" rel="stylesheet">
</head>
<body>

<div class="auth">
    <aside class="aside">
        <div class="brandline">Aurum</div>
        <div class="quote">每一件奢侈品都有来历，我们负责把它验明白。</div>
        <div class="meta-line">奢侈品寄售 · 专业鉴定 · 全程留痕</div>
    </aside>

    <section class="panel-side">
        <div class="form-box">
            <h1>账号登录</h1>

            <c:if test="${not empty error}">
                <div class="notice is-error" role="alert">${error}</div>
            </c:if>
            <c:if test="${param.registered == '1'}">
                <div class="notice is-ok" role="alert">注册成功，请使用新账号登录。</div>
            </c:if>

            <form method="post" action="${ctx}/login">
                <div class="form-row">
                    <label class="label" for="username">用户名</label>
                    <input class="input" id="username" name="username" value="${user.username}" required autofocus autocomplete="username">
                </div>
                <div class="form-row">
                    <label class="label" for="password">密码</label>
                    <input class="input" id="password" name="password" type="password" required autocomplete="current-password">
                </div>
                <button class="btn" type="submit">登录</button>
            </form>

            <p class="switch">还没有账号？<a href="${ctx}/register">立即注册</a></p>
            <p class="switch" style="margin-top:10px">演示账号：admin / 123456（管理员）</p>
        </div>
    </section>
</div>

</body>
</html>
