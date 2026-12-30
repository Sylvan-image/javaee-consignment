<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="用户订单"/>
    <jsp:param name="active" value="admin-orders"/>
</jsp:include>

<div class="page-head">
    <div class="head-row">
        <div>
            <div class="eyebrow">Orders</div>
            <h1>普通用户订单</h1>
        </div>
        <div class="count">共 ${empty orders ? 0 : fn:length(orders)} 笔订单</div>
    </div>
</div>

<div class="panel">
    <c:choose>
        <c:when test="${empty orders}">
            <div class="empty">
                <div class="mark">还没有订单</div>
                <p>普通用户在购物车结算后，订单会自动出现在这里。</p>
            </div>
        </c:when>
        <c:otherwise>
            <table class="data">
                <thead>
                <tr>
                    <th scope="col">订单号</th>
                    <th scope="col">买家</th>
                    <th scope="col" style="width:130px">金额</th>
                    <th scope="col" style="width:80px">商品数</th>
                    <th scope="col" style="width:180px">收货信息</th>
                    <th scope="col" style="width:100px">状态</th>
                    <th scope="col" style="width:170px">下单时间</th>
                    <th scope="col" style="width:210px">操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${orders}" var="o">
                    <tr>
                        <td class="strong"><c:out value="${o.orderNo}"/></td>
                        <td><c:out value="${empty o.username ? '—' : o.username}"/></td>
                        <td class="num">¥<c:out value="${o.totalAmount}"/></td>
                        <td class="dim"><c:out value="${o.itemCount}"/></td>
                        <td class="dim" style="white-space:normal">
                            <c:out value="${empty o.receiverAddress ? '—' : o.receiverAddress}"/>
                            <c:if test="${not empty o.receiverPhone}"><br><c:out value="${o.receiverPhone}"/></c:if>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${o.status == 0}">待支付</c:when>
                                <c:when test="${o.status == 1}">待发货</c:when>
                                <c:when test="${o.status == 4}">运输中</c:when>
                                <c:when test="${o.status == 5}">已签收</c:when>
                                <c:when test="${o.status == 2}">已完成</c:when>
                                <c:otherwise>已取消</c:otherwise>
                            </c:choose>
                        </td>
                        <td class="dim"><c:out value="${o.createTime}"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${o.status == 1}">
                                    <form method="post" action="${ctx}/admin/ship/${o.id}" style="margin:0" class="f-row">
                                        <input class="input" type="text" name="trackingNo" maxlength="64"
                                               placeholder="快递单号" required style="width:118px">
                                        <button class="btn-ghost" type="submit">发货</button>
                                    </form>
                                </c:when>
                                <c:when test="${o.status == 4}">
                                    <div class="f-row" style="margin-bottom:5px">
                                        <span class="dim"><c:out value="${o.trackingNo}"/></span>
                                    </div>
                                    <span class="dim">等待买家确认收货</span>
                                </c:when>
                                <c:when test="${not empty o.trackingNo}">
                                    <span class="dim"><c:out value="${o.trackingNo}"/></span>
                                </c:when>
                                <c:otherwise><span class="dim">—</span></c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
