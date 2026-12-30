<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
    </div>
</main>

<footer class="site-foot">
    <div class="wrap">
        <div class="cols">
            <div>
                <div class="mark">Aurum</div>
                <p style="max-width:34ch;margin:10px 0 0">奢侈品寄售与鉴定平台 · 课程项目演示环境</p>
            </div>
            <c:if test="${sessionScope.sessionUser.roleId != 3}">
                <div>流程：寄出 → 签收 → 鉴定 → 真品（存档在仓 / 退回自售）· 假货（仅鉴定费后退回）</div>
                <div>在仓期间按月计仓储滞留费与养护费 · 成交后按 10% 佣金结算给卖家</div>
            </c:if>
        </div>
        <div class="fine">
            <span>© 2026 AURUM · 演示数据</span>
            <span>Spring + Spring MVC + MyBatis</span>
        </div>
    </div>
</footer>

<script>
(function () {
    // 当前页面的完整站内地址（含筛选与分页参数），用于操作后回跳
    var ctx = '${ctx}';
    var back = location.pathname.indexOf(ctx) === 0 ? location.pathname.substring(ctx.length) : location.pathname;
    if (location.search) back += location.search;
    // 操作后回到原来的筛选 / 分页地址，而不是无条件跳回列表首页
    document.querySelectorAll('form').forEach(function (f) {
        if ((f.getAttribute('method') || '').toLowerCase() !== 'post') return;
        if (f.querySelector('input[name="returnUrl"]')) return;
        var h = document.createElement('input');
        h.type = 'hidden';
        h.name = 'returnUrl';
        h.value = back;
        f.appendChild(h);
    });
    // 提交前记住滚动位置，重定向回来后恢复，避免「重新找到原来那个位置」
    var pendingY = null;
    try {
        pendingY = sessionStorage.getItem('aurumScrollY');
        // 关掉浏览器自带的滚动恢复，避免它把位置重置为 0 覆盖我们的值
        if ('scrollRestoration' in history) history.scrollRestoration = 'manual';
    } catch (e) { /* 隐私模式下忽略 */ }
    var applyScroll = function () {
        if (pendingY) { window.scrollTo(0, parseInt(pendingY, 10)); }
    };
    applyScroll();
    // 页面布局稳定后再滚一次，确保长列表已经算好高度
    window.addEventListener('load', function () {
        applyScroll();
        try { sessionStorage.removeItem('aurumScrollY'); } catch (e) { /* 隐私模式下忽略 */ }
    });
    document.addEventListener('submit', function () {
        try {
            sessionStorage.setItem('aurumScrollY', String(window.scrollY || window.pageYOffset || 0));
        } catch (e) { /* 隐私模式下忽略 */ }
    });
})();
</script>

</body>
</html>
