<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="费用账单"/>
    <jsp:param name="active" value="bills"/>
</jsp:include>

<div class="f-head">
    <div class="eyebrow">Fees</div>
    <h1>费用账单</h1>
    <p>鉴定结论出具时产生一次性鉴定费；真品存档在仓期间，按月产生仓储滞留费与养护费。</p>
    <c:if test="${isAdmin}">
        <p class="f-muted">当前为管理员总账视图：可查看全部卖家账单并执行月度出账。</p>
    </c:if>
</div>

<div class="f-panel">
    <h2>计费规则</h2>
    <table class="f-table">
        <thead><tr><th scope="col">费用项</th><th scope="col" style="width:130px">金额</th><th scope="col" style="width:120px">计费方式</th><th scope="col">说明</th></tr></thead>
        <tbody>
        <c:forEach items="${feeRules}" var="r">
            <tr>
                <td><c:out value="${r.feeName}"/></td>
                <td class="f-num">¥<c:out value="${r.amount}"/></td>
                <td><c:choose><c:when test="${r.unit == 2}"><span class="f-tag f-tag-warn">按月</span></c:when><c:otherwise><span class="f-tag">一次性</span></c:otherwise></c:choose></td>
                <td class="f-muted"><c:out value="${r.remark}"/></td>
            </tr>
        </c:forEach>
        </tbody>
    </table>
</div>

<c:if test="${isAdmin}">
    <div class="f-panel">
        <h2>月度出账（管理员）</h2>
        <p class="f-muted">对所有在仓记录生成指定月份账单；同一单同一期不会重复生成。</p>
        <form method="post" action="${ctx}/front/bill/monthly" class="f-row">
            <div class="f-field">
                <label for="period">账期</label>
                <input class="f-input" id="period" name="period" placeholder="留空为当前月，如 2026-12">
            </div>
            <button class="f-btn" type="submit">执行月度出账</button>
        </form>
        <c:if test="${not empty storage}">
            <table class="f-table" style="margin-top:18px">
                <thead><tr><th scope="col">在仓物品</th><th scope="col" style="width:120px">仓储费/月</th><th scope="col" style="width:120px">养护费/月</th><th scope="col" style="width:130px">上次出账</th></tr></thead>
                <tbody>
                <c:forEach items="${storage}" var="s">
                    <tr>
                        <td><c:out value="${s.itemName}"/></td>
                        <td class="f-num">¥<c:out value="${s.storageFee}"/></td>
                        <td class="f-num">¥<c:out value="${s.careFee}"/></td>
                        <td class="f-num f-muted"><c:out value="${s.lastBilledPeriod}"/></td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </c:if>
    </div>
</c:if>

<c:choose>
    <c:when test="${empty bills}">
        <div class="f-empty"><h2>暂无账单</h2><p class="f-muted">鉴定结论出具或真品存档在仓后会自动生成。</p></div>
    </c:when>
    <c:otherwise>
        <table class="f-table">
            <thead>
            <tr>
                <th scope="col">账单号</th><th scope="col">关联寄售品</th>
                <th scope="col" style="width:120px">费用类型</th>
                <th scope="col" style="width:110px">账期</th>
                <th scope="col" style="width:110px">金额</th>
                <th scope="col" style="width:110px">状态</th>
                <th scope="col" style="width:110px">操作</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${bills}" var="b">
                <tr>
                    <td class="f-num"><c:out value="${b.billNo}"/></td>
                    <td><c:out value="${b.itemName}"/><c:if test="${isAdmin}"><div class="f-muted">卖家：<c:out value="${b.sellerName}"/></div></c:if></td>
                    <td>
                        <c:choose>
                            <c:when test="${b.feeType == 1}">鉴定费</c:when>
                            <c:when test="${b.feeType == 2}">仓储滞留费</c:when>
                            <c:otherwise>养护费</c:otherwise>
                        </c:choose>
                    </td>
                    <td class="f-num"><c:out value="${b.period}"/></td>
                    <td class="f-num">¥<c:out value="${b.amount}"/></td>
                    <td><c:choose><c:when test="${b.status == 1}"><span class="f-tag f-tag-ok">已支付</span></c:when><c:otherwise><span class="f-tag f-tag-warn">待支付</span></c:otherwise></c:choose></td>
                    <td>
                        <c:if test="${b.status == 0 && !isAdmin}">
                            <form method="post" action="${ctx}/front/bill/pay/${b.id}" style="margin:0">
                                <button class="f-btn f-btn-sm" type="submit">标记支付</button>
                            </form>
                        </c:if>
                        <c:if test="${b.status == 0 && isAdmin}">
                            <span class="f-muted">待卖家支付</span>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </c:otherwise>
</c:choose>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
