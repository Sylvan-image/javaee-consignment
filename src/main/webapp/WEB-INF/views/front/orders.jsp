<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="我的订单"/>
    <jsp:param name="active" value="orders"/>
</jsp:include>

<div class="f-head">
    <div class="eyebrow">Orders</div>
    <h1>我的订单</h1>
    <p>已下单商品需在此页面进行支付</p>
</div>

<c:choose>
    <c:when test="${empty orders}">
        <div class="f-empty">
            <h2>还没有订单</h2>
            <p class="f-muted">在商品页加入购物车并结算即可生成订单。</p>
            <a class="f-btn" href="${ctx}/front/mall">去逛逛</a>
        </div>
    </c:when>
    <c:otherwise>
        <table class="f-table">
            <thead>
            <tr>
                <th scope="col">订单号</th>
                <th scope="col" style="width:130px">金额</th>
                <th scope="col" style="width:120px">状态</th>
                <th scope="col" style="width:200px">快递单号</th>
                <th scope="col" style="width:160px">下单时间</th>
                <th scope="col" style="width:190px">操作</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${orders}" var="o">
                <tr>
                    <td><a href="${ctx}/front/order/${o.id}"><c:out value="${o.orderNo}"/></a></td>
                    <td class="f-num">¥<c:out value="${o.totalAmount}"/></td>
                    <td>
                        <c:choose>
                            <c:when test="${o.status == 0}"><span class="f-tag f-tag-warn">待支付</span></c:when>
                            <c:when test="${o.status == 1}"><span class="f-tag f-tag-ok">待发货</span></c:when>
                            <c:when test="${o.status == 4}"><span class="f-tag f-tag-info">运输中</span></c:when>
                            <c:when test="${o.status == 5}"><span class="f-tag f-tag-ok">已签收</span></c:when>
                            <c:when test="${o.status == 2}"><span class="f-tag">已完成</span></c:when>
                            <c:otherwise><span class="f-tag">已取消</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${not empty o.trackingNo}">
                                <span class="f-tag f-tag-info"><c:out value="${o.trackingNo}"/></span>
                            </c:when>
                            <c:otherwise><span class="f-muted">待管理员发货</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td class="f-num f-muted"><c:out value="${o.createTime}"/></td>
                    <td>
                        <div class="f-row">
                            <a class="f-btn f-btn-outline f-btn-sm" href="${ctx}/front/order/${o.id}">明细</a>
                            <c:if test="${o.status == 0}">
                                <form method="post" action="${ctx}/front/pay/${o.id}" style="margin:0">
                                    <button class="f-btn f-btn-sm" type="submit">模拟支付</button>
                                </form>
                            </c:if>
                            <c:if test="${o.status == 4}">
                                <form method="post" action="${ctx}/front/receive/${o.id}" style="margin:0">
                                    <button class="f-btn f-btn-sm" type="submit" onclick="return confirm('确认已收到商品？')">确认收货</button>
                                </form>
                            </c:if>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </c:otherwise>
</c:choose>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
