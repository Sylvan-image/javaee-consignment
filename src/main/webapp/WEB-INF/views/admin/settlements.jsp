<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="结算单"/>
    <jsp:param name="active" value="settlements"/>
</jsp:include>

<div class="page-head">
    <div class="head-row">
        <div>
            <div class="eyebrow">Settlement</div>
            <h1>成交结算单</h1>
        </div>
        <div class="count">共 ${empty settlements ? 0 : fn:length(settlements)} 笔结算</div>
    </div>
</div>

<div class="panel">
    <p class="form-hint" style="margin:0 0 14px">寄售商品成交后按成交额 10% 计平台佣金，剩余 90% 为卖家实收；自营商品不产生结算单。</p>
    <c:choose>
        <c:when test="${empty settlements}">
            <div class="empty">
                <div class="mark">还没有结算单</div>
                <p>买家购买寄售孤品并完成支付后，结算单会自动出现在这里。</p>
            </div>
        </c:when>
        <c:otherwise>
            <table class="data data-wide">
                <thead>
                <tr>
                    <th scope="col" style="width:170px">结算单号</th>
                    <th scope="col">成交孤品</th>
                    <th scope="col" style="width:110px">卖家</th>
                    <th scope="col" style="width:120px">成交价</th>
                    <th scope="col" style="width:130px">平台佣金 10%</th>
                    <th scope="col" style="width:130px">卖家实收 90%</th>
                    <th scope="col" style="width:100px">状态</th>
                    <th scope="col" style="width:170px">结算时间</th>
                    <th scope="col" style="width:130px">操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${settlements}" var="s">
                    <tr>
                        <td class="mono"><c:out value="${s.settlementNo}"/></td>
                        <td class="cell-title"><c:out value="${s.itemName}"/></td>
                        <td><c:out value="${empty s.sellerName ? '—' : s.sellerName}"/></td>
                        <td class="price-cell">¥<c:out value="${s.salePrice}"/></td>
                        <td class="price-cell">¥<c:out value="${s.commission}"/></td>
                        <td class="price-cell"><strong>¥<c:out value="${s.amount}"/></strong></td>
                        <td>
                            <c:choose>
                                <c:when test="${s.status == 1}"><span class="pill pill-ok">已结算</span></c:when>
                                <c:otherwise><span class="pill pill-warn">待结算</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="dim mono"><c:out value="${empty s.settleTime ? '—' : s.settleTime}"/></td>
                        <td>
                            <c:if test="${s.status == 0}">
                                <form method="post" action="${ctx}/admin/settlement/confirm/${s.id}" style="margin:0"
                                      onsubmit="return confirm('确认已向卖家打款并结清该结算单？')">
                                    <button class="btn-ghost" type="submit">确认结算</button>
                                </form>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
