<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>注册 | AURUM 奢侈品寄售鉴定</title>
    <link href="${ctx}/static/css/app.css?v=5" rel="stylesheet">
    <style>
        .auth .form-box .input { margin-bottom: 0; }
        .pw-wrap { position: relative; }
        .pw-wrap .input { padding-right: 34px; }
        /* 隐藏 Edge/IE 自带的密码小眼睛，避免与自定义图标重叠 */
        .pw-wrap input::-ms-reveal, .pw-wrap input::-ms-clear { display: none; }
        .pw-toggle {
            position: absolute; right: 0; top: 50%; transform: translateY(-50%);
            width: 30px; height: 30px; display: flex; align-items: center; justify-content: center;
            background: transparent; border: 0; padding: 0; cursor: pointer; color: #999;
        }
        .pw-toggle:hover { color: var(--ink); }
        .pw-toggle svg { width: 18px; height: 18px; display: block; }
        /* 固定 24px 报错占位：红字出现时表单高度与下方 DOM 完全不变 */
        .field-slot {
            height: 24px; box-sizing: border-box; padding-top: 5px;
            font-size: 12px; line-height: 1.4; color: #c0392b;
        }
    </style>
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
                <div class="notice is-error" role="alert"><c:out value="${error}"/></div>
            </c:if>

            <form id="registerForm" method="post" action="${ctx}/register" autocomplete="off" novalidate>
                <div class="form-row">
                    <label class="label" for="username">用户名</label>
                    <input class="input" id="username" name="username" value="${fn:escapeXml(user.username)}"
                           placeholder="请输入中文或纯英文名"
                           required minlength="2" maxlength="20" pattern="(?:[一-龥]{2,20}|[A-Za-z]{2,20})"
                           autocomplete="off">
                    <div class="field-slot" id="usernameSlot" aria-live="polite"></div>
                </div>
                <div class="form-row">
                    <label class="label" for="password">密码</label>
                    <div class="pw-wrap">
                        <input class="input" id="password" name="password" type="password"
                               placeholder="至少 6 位密码"
                               required minlength="6" maxlength="32" pattern="\S{6,32}"
                               autocomplete="new-password">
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
                    <div class="field-slot" id="passwordSlot" aria-live="polite"></div>
                </div>
                <div class="form-row">
                    <label class="label" for="phone">手机号</label>
                    <input class="input" id="phone" name="phone" value="${fn:escapeXml(user.phone)}"
                           placeholder="请输入 11 位手机号"
                           required minlength="11" maxlength="11" inputmode="numeric" pattern="1[3-9][0-9]{9}"
                           autocomplete="off">
                    <div class="field-slot" id="phoneSlot" aria-live="polite"></div>
                </div>
                <div class="form-row">
                    <label class="label" for="realName">姓名或昵称</label>
                    <input class="input" id="realName" name="realName" value="${fn:escapeXml(user.realName)}"
                           placeholder="请输入中文或纯英文名"
                           required maxlength="30" pattern="(?:[一-龥]{2,20}|[A-Za-z]{2,30}(?: [A-Za-z]{2,30})*)"
                           autocomplete="off">
                    <div class="field-slot" id="realNameSlot" aria-live="polite"></div>
                </div>
                <button class="btn" type="submit">注册</button>
            </form>

            <p class="switch">已有账号？<a href="${ctx}/login">返回登录</a></p>
        </div>
    </section>
</div>

<script>
// 状态防抖：只在 blur / submit 校验；focus 或重新输入立刻清空错误
(function () {
    var fields = [
        { id: 'username', slot: 'usernameSlot', re: /^(?:[\u4e00-\u9fa5]{2,20}|[A-Za-z]{2,20})$/,
          empty: '请填写用户名', bad: '用户名需 2-20 位中文或纯英文名' },
        { id: 'password', slot: 'passwordSlot', re: /^\S{6,32}$/,
          empty: '请设置密码', bad: '密码至少 6 位，不能含空格' },
        { id: 'phone', slot: 'phoneSlot', re: /^1[3-9]\d{9}$/,
          empty: '请填写手机号', bad: '请输入 11 位手机号' },
        { id: 'realName', slot: 'realNameSlot', re: /^(?:[\u4e00-\u9fa5]{2,20}|[A-Za-z]{2,30}(?: [A-Za-z]{2,30})*)$/,
          empty: '请填写姓名', bad: '姓名需中文或纯英文名' }
    ];

    function slot(f) { return document.getElementById(f.slot); }
    function input(f) { return document.getElementById(f.id); }

    function clearError(f) { slot(f).textContent = ''; }

    function validate(f) {
        var el = input(f);
        var value = el.value.trim();
        if (!value) { slot(f).textContent = f.empty; return false; }
        if (!f.re.test(value)) { slot(f).textContent = f.bad; return false; }
        slot(f).textContent = '';
        return true;
    }

    fields.forEach(function (f) {
        var el = input(f);
        el.addEventListener('focus', function () { clearError(f); });
        el.addEventListener('click', function () { clearError(f); });
        el.addEventListener('input', function () { clearError(f); });
        el.addEventListener('blur', function () { validate(f); });
    });

    document.getElementById('registerForm').addEventListener('submit', function (e) {
        var firstInvalid = null;
        fields.forEach(function (f) {
            if (!validate(f) && !firstInvalid) { firstInvalid = input(f); }
        });
        if (firstInvalid) {
            e.preventDefault();
            firstInvalid.focus();
            // focus 会清空该字段错误，重新补上，保证提交时能看到提示
            var f = fields.filter(function (item) { return item.id === firstInvalid.id; })[0];
            validate(f);
        }
    });

    // 密码可见性：password(密文) -> 闭眼/带斜杠；text(明文) -> 睁眼
    var pw = document.getElementById('password');
    var toggle = document.getElementById('passwordToggle');
    var eyeOpen = document.getElementById('eyeOpen');
    var eyeOff = document.getElementById('eyeOff');
    function renderEye() {
        var visible = pw.type === 'text';
        eyeOpen.style.display = visible ? 'block' : 'none';
        eyeOff.style.display = visible ? 'none' : 'block';
        toggle.setAttribute('aria-label', visible ? '隐藏密码' : '显示密码');
    }
    toggle.addEventListener('click', function () {
        pw.type = pw.type === 'password' ? 'text' : 'password';
        renderEye();
        pw.focus();
    });
    renderEye();
})();
</script>

</body>
</html>
