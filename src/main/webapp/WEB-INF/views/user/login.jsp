<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>登录 | AURUM 奢侈品寄售鉴定</title>
    <link href="${ctx}/static/css/app.css?v=5" rel="stylesheet">
    <style>
        .pw-wrap { position: relative; margin-bottom: 20px; }
        .pw-wrap .input { margin-bottom: 0; padding-right: 34px; }
        /* 隐藏 Edge/IE 自带的密码小眼睛，避免与自定义图标重叠 */
        .pw-wrap input::-ms-reveal, .pw-wrap input::-ms-clear { display: none; }
        .pw-toggle {
            position: absolute; right: 0; top: 50%; transform: translateY(-50%);
            width: 30px; height: 30px; display: flex; align-items: center; justify-content: center;
            background: transparent; border: 0; padding: 0; cursor: pointer; color: #999;
        }
        .pw-toggle:hover { color: var(--ink); }
        .pw-toggle svg { width: 18px; height: 18px; display: block; }
    </style>
</head>
<body>

<div class="auth">
    <aside class="aside">
        <div class="brandline">Aurum</div>
        <div class="quote">AURUM，遇见你的专属奢饰品</div>
        <div class="meta-line">奢侈品寄售 · 专业鉴定 · 全程留痕</div>
    </aside>

    <section class="panel-side">
        <div class="form-box">
            <h1>账号登录</h1>

            <c:if test="${not empty error}">
                <div class="notice is-error" role="alert"><c:out value="${error}"/></div>
            </c:if>
            <c:if test="${param.registered == '1'}">
                <div class="notice is-ok" role="alert">注册成功，请使用新账号登录。</div>
            </c:if>

            <form method="post" action="${ctx}/login" autocomplete="off">
                <div class="form-row">
                    <label class="label" for="username">用户名</label>
                    <input class="input" id="username" name="username" required autofocus autocomplete="off">
                </div>
                <div class="form-row">
                    <label class="label" for="password">密码</label>
                    <div class="pw-wrap">
                        <input class="input" id="password" name="password" type="password" required autocomplete="new-password">
                        <button type="button" class="pw-toggle" id="passwordToggle" aria-label="显示密码">
                            <svg id="eyeOpen" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" style="display:none">
                                <path d="M1 12s4-7 11-7 11 7 11 7-4 7-11 7-11-7-11-7z"/>
                                <circle cx="12" cy="12" r="3"/>
                            </svg>
                            <svg id="eyeOff" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"/>
                                <line x1="1" y1="1" x2="23" y2="23"/>
                            </svg>
                        </button>
                    </div>
                </div>
                <button class="btn" type="submit">登录</button>
            </form>

            <p class="switch">还没有账号？<a href="${ctx}/register">立即注册</a></p>
        </div>
    </section>
</div>

<script>
// 关闭浏览器默认填充：即便浏览器忽略 autocomplete="off"，也把已保存的账号密码清掉
(function () {
    var u = document.getElementById('username');
    var p = document.getElementById('password');
    function clearSaved() {
        if (u && u.value) { u.value = ''; }
        if (p && p.value) { p.value = ''; }
    }
    clearSaved();
    window.addEventListener('load', function () {
        clearSaved();
        setTimeout(clearSaved, 200);
    });

    // 密码可见性：password(密文) -> 闭眼/带斜杠；text(明文) -> 睁眼
    var toggle = document.getElementById('passwordToggle');
    var eyeOpen = document.getElementById('eyeOpen');
    var eyeOff = document.getElementById('eyeOff');
    function renderEye() {
        var visible = p.type === 'text';
        eyeOpen.style.display = visible ? 'block' : 'none';
        eyeOff.style.display = visible ? 'none' : 'block';
        toggle.setAttribute('aria-label', visible ? '隐藏密码' : '显示密码');
    }
    toggle.addEventListener('click', function () {
        p.type = p.type === 'password' ? 'text' : 'password';
        renderEye();
        p.focus();
    });
    renderEye();
})();
</script>

</body>
</html>
