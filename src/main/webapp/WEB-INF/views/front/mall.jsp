<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="在售商品"/>
    <jsp:param name="active" value="mall"/>
</jsp:include>

<style>
  /* 已售出孤品：保留在列表中，灰标 + 图片置灰 + 禁止购买，不让商品凭空消失 */
  .f-card-sold { background: var(--cream); }
  .f-card-sold:hover { transform: none; box-shadow: none; }
  .f-card-sold .f-card-media { position: relative; }
  .f-card-sold .f-card-media img { filter: grayscale(1); opacity: .55; }
  .f-card-sold:hover .f-card-media img { transform: none; }
  .f-card-sold .f-card-brand, .f-card-sold .f-card-title,
  .f-card-sold .f-price, .f-card-sold .f-price-old { color: var(--muted); }
  .f-tag-sold {
    position: absolute; top: 12px; left: 12px; z-index: 1;
    background: #6f6a63; color: #fff; font-size: 11px; letter-spacing: .12em;
    padding: 5px 10px; text-transform: uppercase;
  }
  .f-btn-sold { flex: 1; background: var(--sand); color: var(--muted); border-color: var(--line-strong); cursor: not-allowed; }
</style>

<section class="f-hero">
    <div>
        <h1>经鉴定的奢侈品，<br>在这里等下一位主人。</h1>
        <p>每件在售商品都来自真实寄售单，鉴定为真后由卖家选择存档在仓；平台负责保管与养护，成交后按 10% 佣金与卖家结算。</p>
        <a class="f-btn" href="${ctx}/front/consignments">我要寄售</a>
        <a class="f-btn f-btn-outline" href="${ctx}/front/cart">查看购物车</a>
    </div>
    <div class="f-hero-figure">
        <img src="${ctx}/static/img/products/watch-cartier.jpg" alt="卡地亚 Ballon Bleu 36mm 镶钻腕表实物">
    </div>
</section>

<div class="f-head">
    <div class="eyebrow">Catalogue</div>
    <h1>在售商品</h1>
</div>

<form class="f-filters" method="get" action="${ctx}/front/mall">
    <div class="f-field">
        <label for="brandId">品牌</label>
        <select class="f-select" id="brandId" name="brandId">
            <option value="">全部品牌</option>
            <c:forEach items="${brands}" var="b">
                <option value="${b.id}" ${brandId == b.id ? 'selected' : ''}><c:out value="${b.name}"/></option>
            </c:forEach>
        </select>
    </div>
    <div class="f-field">
        <label for="categoryId">品类</label>
        <select class="f-select" id="categoryId" name="categoryId">
            <option value="">全部品类</option>
            <c:forEach items="${categories}" var="c">
                <option value="${c.id}" ${categoryId == c.id ? 'selected' : ''}><c:out value="${c.name}"/></option>
            </c:forEach>
        </select>
    </div>
    <div class="f-field" style="flex:1;min-width:200px">
        <label for="keyword">搜索</label>
        <input class="f-input" id="keyword" name="keyword" value="${fn:escapeXml(keyword)}" placeholder="商品名称关键字">
    </div>
    <button class="f-btn" type="submit">筛选</button>
    <a class="f-btn f-btn-outline" href="${ctx}/front/mall">重置</a>
</form>

<c:choose>
    <c:when test="${empty products}">
        <div class="f-empty">
            <h2>没有符合条件的商品</h2>
            <p class="f-muted">换个品牌或清空搜索条件再试一次。</p>
            <a class="f-btn f-btn-outline" href="${ctx}/front/mall">查看全部</a>
        </div>
    </c:when>
    <c:otherwise>
        <div class="f-grid">
            <c:forEach items="${products}" var="p">
                <article class="f-card ${p.status == 2 ? 'f-card-sold' : ''}">
                    <a class="f-card-media" href="${ctx}/front/product/${p.id}">
                        <img src="${ctx}${p.coverUrl}" alt="${fn:escapeXml(p.title)}" loading="lazy">
                        <c:if test="${p.status == 2}"><span class="f-tag-sold">已售出 · SOLD</span></c:if>
                    </a>
                    <div class="f-card-body">
                        <div class="f-card-brand"><c:out value="${p.brandName}"/> · <c:out value="${p.categoryName}"/></div>
                        <a class="f-card-title" href="${ctx}/front/product/${p.id}"><c:out value="${p.title}"/></a>
                        <div class="f-card-price">
                            <span class="f-price">¥<c:out value="${p.price}"/></span>
                            <c:if test="${not empty p.originalPrice}">
                                <span class="f-price-old">¥<c:out value="${p.originalPrice}"/></span>
                            </c:if>
                        </div>
                        <div class="f-card-cond">
                            <c:choose>
                                <c:when test="${not empty p.conditionGrade}">
                                    <span class="f-cond-badge">成色 <c:out value="${p.conditionGrade}"/></span>
                                </c:when>
                                <c:otherwise><span class="f-cond-badge">成色 以实物为准</span></c:otherwise>
                            </c:choose>
                            <c:if test="${not empty p.defectDesc}">
                                <span class="f-card-defect">瑕疵：<c:out value="${p.defectDesc}"/></span>
                            </c:if>
                        </div>
                    </div>
                    <div class="f-card-actions">
                        <a class="f-btn f-btn-outline f-btn-sm" style="width:100%"
                           href="${ctx}/front/product/${p.id}">查看详情</a>
                    </div>
                </article>
            </c:forEach>
        </div>
    </c:otherwise>
</c:choose>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
