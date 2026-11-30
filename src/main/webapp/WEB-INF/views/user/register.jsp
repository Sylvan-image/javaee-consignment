<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>注册 | AURUM 奢侈品寄售鉴定</title>
    <link href="${ctx}/static/css/app.css" rel="stylesheet">
</head>
<body>

<div class="auth">
    <aside class="aside">
        <div class="brandline">Aurum</div>
        <div class="quote">每一件奢侈品都有来历，我们负责把它验明白。</div>
        <div class="meta-line">注册即成为寄售人 · 鉴定通过后上架</div>
    </aside>

    <section class="panel-side">
        <div class="form-box">
            <h1>注册账号</h1>

            <c:if test="${not empty error}">
                <div class="notice is-error" role="alert">${error}</div>
            </c:if>

            <form method="post" action="${ctx}/register">
                <div class="form-row">
                    <label class="label" for="username">用户名</label>
                    <input class="input" id="username" name="username" value="${user.username}" required autofocus autocomplete="username">
                </div>
                <div class="form-row">
                    <label class="label" for="password">密码</label>
                    <input class="input" id="password" name="password" type="password" required autocomplete="new-password">
                </div>
                <div class="form-row">
                    <label class="label" for="phone">手机号</label>
                    <input class="input" id="phone" name="phone" value="${user.phone}" required autocomplete="tel">
                </div>
                <div class="form-row">
                    <label class="label" for="realName">姓名或昵称</label>
                    <input class="input" id="realName" name="realName" value="${user.realName}">
                </div>
                <button class="btn" type="submit">注册</button>
            </form>

            <p class="switch">已有账号？<a href="${ctx}/login">返回登录</a></p>
        </div>
    </section>
</div>

</body>
</html>
