<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="商品详情"/>
    <jsp:param name="active" value="mall"/>
</jsp:include>

<div class="f-detail">
    <div class="f-detail-media">
        <img src="${ctx}${p.coverUrl}" alt="${fn:escapeXml(p.title)}">
    </div>
    <div>
        <div class="eyebrow" style="font-size:11px;letter-spacing:.18em;text-transform:uppercase;color:var(--muted);margin-bottom:12px">
            <c:out value="${p.brandName}"/> / <c:out value="${p.categoryName}"/>
        </div>
        <h1><c:out value="${p.title}"/></h1>
        <p class="f-muted">商品编号 <c:out value="${p.productNo}"/> · 逐件鉴定；每件均为独立孤品</p>
        <div class="f-detail-price">¥<c:out value="${p.price}"/></div>
        <c:if test="${not empty p.originalPrice}">
            <p class="f-muted">专柜参考价 ¥<c:out value="${p.originalPrice}"/></p>
        </c:if>
        <div class="f-detail-cond">
            <div class="f-cond-row"><span class="f-cond-label">成色</span>
                <span class="f-cond-value"><c:out value="${empty p.conditionGrade ? '以实物为准' : p.conditionGrade}"/></span></div>
            <div class="f-cond-row"><span class="f-cond-label">瑕疵</span>
                <span class="f-cond-value"><c:out value="${empty p.defectDesc ? '无明显瑕疵，详见实物' : p.defectDesc}"/></span></div>
        </div>
        <p><c:out value="${p.description}"/></p>
        <div class="f-row" style="margin-top:24px">
            <c:choose>
                <c:when test="${p.status == 1 and p.stock > 0}">
                    <span class="f-tag f-tag-ok">已上架 · 可购买</span>
                    <form method="post" action="${ctx}/front/cart/add" style="margin:0">
                        <input type="hidden" name="productId" value="${p.id}">
                        <button class="f-btn" type="submit">加入购物车</button>
                    </form>
                    <a class="f-btn f-btn-outline" href="${ctx}/front/cart">去购物车</a>
                </c:when>
                <c:otherwise>
                    <span class="f-tag f-tag-bad">已售出 / 已下架</span>
                </c:otherwise>
            </c:choose>
        </div>
        <p class="f-muted" style="margin-top:28px">
            支付为课程演示用的模拟支付；成交后系统会自动生成结算单，按 10% 佣金与卖家结算。
        </p>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
