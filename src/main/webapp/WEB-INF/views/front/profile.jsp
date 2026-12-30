<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="个人主页"/>
    <jsp:param name="active" value="profile"/>
</jsp:include>

<style>
    .f-hint { font-size: 12px; line-height: 1.5; color: var(--muted); }
    .f-hint.is-ok { color: #2f6b4f; }
    .f-hint.is-bad { color: #7c1f2e; }
</style>

<div class="f-head">
    <div class="eyebrow">Profile</div>
    <h1>个人主页</h1>
    <p>登录名：<strong><c:out value="${user.username}"/></strong>（<c:choose><c:when test="${user.roleId == 1}">管理员</c:when><c:when test="${user.roleId == 2}">鉴定师</c:when><c:otherwise>普通用户</c:otherwise></c:choose>）</p>
</div>

<div class="f-panel">
    <h2>修改资料</h2>
    <form id="profileForm" method="post" action="${ctx}/user/profile" autocomplete="off">
        <div class="f-form-grid">
            <div class="f-field">
                <label for="phone">手机号</label>
                <input class="f-input" id="phone" name="phone" value="${fn:escapeXml(user.phone)}"
                       required minlength="11" maxlength="11" inputmode="numeric" pattern="1[3-9][0-9]{9}"
                       title="11 位中国大陆手机号，以 1 开头">
                <small class="f-hint" id="phoneHint">11 位中国大陆手机号，以 1 开头</small>
            </div>
            <div class="f-field">
                <label for="realName">昵称 / 真实姓名</label>
                <input class="f-input" id="realName" name="realName" value="${fn:escapeXml(user.realName)}"
                       required maxlength="30" pattern="(?:[一-龥]{2,20}|[A-Za-z]{2,30}(?: [A-Za-z]{2,30})*)"
                       title="请输入中文或纯英文名">
                <small class="f-hint" id="realNameHint">实名</small>
            </div>
            <div class="f-field f-full">
                <label for="avatar">头像 URL</label>
                <input class="f-input" id="avatar" name="avatar" value="${fn:escapeXml(user.avatar)}" placeholder="可选，留空表示不设置">
            </div>
        </div>
        <div style="margin-top:18px"><button class="f-btn" type="submit">保存资料</button></div>
    </form>
</div>

<div class="f-panel">
    <h2>修改密码</h2>
    <p class="f-muted">修改后下次登录需使用新密码。</p>
    <form id="passwordForm" method="post" action="${ctx}/user/password" autocomplete="off">
        <div class="f-form-grid">
            <div class="f-field">
                <label for="oldPassword">原密码</label>
                <input class="f-input" id="oldPassword" name="oldPassword" type="password" required autocomplete="off">
            </div>
            <div class="f-field">
                <label for="newPassword">新密码（至少 6 位）</label>
                <input class="f-input" id="newPassword" name="newPassword" type="password"
                       required minlength="6" maxlength="32" pattern="\S{6,32}"
                       title="6-32 位，不能包含空格" autocomplete="new-password">
                <small class="f-hint" id="newPasswordHint">6-32 位，不能包含空格或换行</small>
            </div>
        </div>
        <div style="margin-top:18px"><button class="f-btn" type="submit">修改密码</button></div>
    </form>
</div>

<script>
// 前端实时提示 + 中文原生气泡，Service 层仍有同样的强制校验
(function () {
    var fields = [
        { id: 'phone', hint: 'phoneHint', required: true,
          rule: '11 位中国大陆手机号，以 1 开头',
          empty: '手机号不能为空', ok: '手机号格式正确',
          bad: '手机号需为 11 位中国大陆号码（1 开头，第二位 3-9）' },
        { id: 'realName', hint: 'realNameHint', required: true,
          rule: '实名', empty: '姓名/昵称不能为空',
          ok: '姓名格式正确',
          bad: '姓名/昵称仅支持 2-20 位中文，或纯英文字母（可用空格分隔）' },
        { id: 'newPassword', hint: 'newPasswordHint', required: true,
          rule: '6-32 位，不能包含空格或换行',
          empty: '新密码不能为空', ok: '新密码格式正确',
          bad: '新密码需 6-32 位，且不能包含空格或换行等空白字符' }
    ];

    function sync(f) {
        var el = document.getElementById(f.id);
        var hint = document.getElementById(f.hint);
        var value = el.value.trim();
        el.setCustomValidity('');
        if (!value) {
            hint.textContent = f.rule;
            hint.className = 'f-hint';
            if (f.required) { el.setCustomValidity(f.empty); }
            return;
        }
        if (el.checkValidity()) {
            hint.textContent = f.ok;
            hint.className = 'f-hint is-ok';
        } else {
            hint.textContent = f.bad;
            hint.className = 'f-hint is-bad';
            el.setCustomValidity(f.bad);
        }
    }

    fields.forEach(function (f) {
        var el = document.getElementById(f.id);
        el.addEventListener('input', function () { sync(f); });
        el.addEventListener('blur', function () { sync(f); });
        sync(f);
    });

    ['profileForm', 'passwordForm'].forEach(function (formId) {
        var form = document.getElementById(formId);
        form.addEventListener('submit', function (e) {
            var valid = true;
            form.querySelectorAll('input').forEach(function (el) {
                var f = fields.filter(function (item) { return item.id === el.id; })[0];
                if (f) { sync(f); }
                if (!el.checkValidity()) { valid = false; }
            });
            if (!valid) {
                e.preventDefault();
                var firstBad = form.querySelector('.f-hint.is-bad');
                if (firstBad) { firstBad.previousElementSibling.focus(); }
            }
        });
    });
})();
</script>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
