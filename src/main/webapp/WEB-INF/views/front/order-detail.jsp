<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="订单明细"/>
    <jsp:param name="active" value="orders"/>
</jsp:include>

<div class="f-head">
    <div class="eyebrow">Order detail</div>
    <h1>订单 <c:out value="${order.orderNo}"/></h1>
    <p>金额 ¥<c:out value="${order.totalAmount}"/> · 下单时间 <c:out value="${order.createTime}"/> · 快递单号
        <c:choose>
            <c:when test="${not empty order.trackingNo}"><c:out value="${order.trackingNo}"/></c:when>
            <c:otherwise>待管理员发货</c:otherwise>
        </c:choose>
    </p>
    <p class="f-muted">收货人：<c:out value="${order.receiverAddress}"/> · <c:out value="${order.receiverPhone}"/></p>
</div>

<div class="f-panel">
    <table class="f-table">
        <thead>
        <tr><th scope="col">商品</th><th scope="col" style="width:130px">单价</th><th scope="col" style="width:90px">数量</th><th scope="col" style="width:130px">小计</th></tr>
        </thead>
        <tbody>
        <c:forEach items="${items}" var="it">
            <tr>
                <td><c:out value="${it.title}"/></td>
                <td class="f-num">¥<c:out value="${it.price}"/></td>
                <td class="f-num"><c:out value="${it.quantity}"/></td>
                <td class="f-num">¥<c:out value="${it.subtotal}"/></td>
            </tr>
        </c:forEach>
        </tbody>
    </table>
</div>

<c:if test="${not empty fees}">
    <div class="f-panel">
        <h2>费用明细</h2>
        <table class="f-table">
            <thead><tr><th scope="col">项目</th><th scope="col" style="width:130px">金额</th></tr></thead>
            <tbody>
            <c:forEach items="${fees}" var="fee">
                <tr>
                    <td><c:out value="${fee.feeName}"/></td>
                    <td class="f-num">¥<c:out value="${fee.amount}"/></td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</c:if>

<a class="f-btn f-btn-outline" href="${ctx}/front/orders">返回订单列表</a>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
