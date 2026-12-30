<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="商品目录"/>
    <jsp:param name="active" value="product"/>
    <jsp:param name="action" value="新增商品"/>
    <jsp:param name="actionHref" value="/product/add"/>
</jsp:include>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
        <div class="page-head">
            <div class="head-row">
                <div>
                    <div class="eyebrow">Catalogue</div>
                    <h1>在售商品</h1>
                </div>
                <div class="count">共 ${pageInfo.total} 件 · 第 ${pageInfo.pageNum} / ${pageInfo.pages} 页</div>
            </div>
        </div>

        <section class="filters">
            <form method="get" action="${ctx}/product/list">
                <div class="field">
                    <label class="label" for="brandId">品牌</label>
                    <select class="select" id="brandId" name="brandId">
                        <option value="">全部品牌</option>
                        <c:forEach items="${brands}" var="brand">
                            <option value="${brand.id}" ${query.brandId == brand.id ? 'selected' : ''}>${brand.brandNameCn}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="field">
                    <label class="label" for="categoryId">品类</label>
                    <select class="select" id="categoryId" name="categoryId">
                        <option value="">全部品类</option>
                        <c:forEach items="${categories}" var="category">
                            <option value="${category.id}" ${query.categoryId == category.id ? 'selected' : ''}>${category.categoryName}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="field field-span2">
                    <label class="label" for="keyword">关键词</label>
                    <input class="input" id="keyword" name="keyword" value="${query.keyword}" placeholder="标题或商品编号">
                </div>
                <div class="field">
                    <label class="label" for="minPrice">最低价</label>
                    <input class="input" id="minPrice" name="minPrice" type="number" step="0.01" value="${query.minPrice}" placeholder="0">
                </div>
                <div class="field">
                    <label class="label" for="maxPrice">最高价</label>
                    <input class="input" id="maxPrice" name="maxPrice" type="number" step="0.01" value="${query.maxPrice}" placeholder="不限">
                </div>
                <div class="field">
                    <label class="label" for="status">状态</label>
                    <select class="select" id="status" name="status">
                        <option value="">全部状态</option>
                        <option value="0" ${query.status == 0 ? 'selected' : ''}>已下架</option>
                        <option value="1" ${query.status == 1 ? 'selected' : ''}>已上架</option>
                        <option value="2" ${query.status == 2 ? 'selected' : ''}>已售出</option>
                    </select>
                </div>
                <div class="field actions">
                    <button class="btn btn-sm" type="submit">查询</button>
                    <a class="btn btn-sm btn-outline" href="${ctx}/product/list">重置</a>
                </div>
            </form>
        </section>

        <c:choose>
            <c:when test="${empty pageInfo.list}">
                <div class="empty">
                    <div class="mark">暂无符合条件的商品</div>
                    <p>换一个品牌、价格区间或关键词再试一次。</p>
                    <a class="btn btn-outline" href="${ctx}/product/list">查看全部商品</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="grid">
                    <c:forEach items="${pageInfo.list}" var="product">
                        <article class="pcard">
                            <div class="frame">
                                <c:choose>
                                    <c:when test="${not empty product.coverUrl}">
                                        <c:choose>
                                            <c:when test="${fn:startsWith(product.coverUrl, 'http')}">
                                                <img src="${product.coverUrl}" alt="${product.title}" loading="lazy" onerror="this.style.display='none'">
                                            </c:when>
                                            <c:otherwise>
                                                <img src="${ctx}${product.coverUrl}" alt="${product.title}" loading="lazy" onerror="this.style.display='none'">
                                            </c:otherwise>
                                        </c:choose>
                                    </c:when>
                                    <c:otherwise><span class="noimg">无图</span></c:otherwise>
                                </c:choose>
                                <c:if test="${product.status == 2}"><span class="flag">已售出</span></c:if>
                                <c:if test="${product.status == 0}"><span class="flag">已下架</span></c:if>
                            </div>
                            <div class="body">
                                <span class="brand">${product.brandName} · ${product.categoryName}</span>
                                <a class="title" href="${ctx}/product/edit/${product.id}">${product.title}</a>
                                <span class="price">¥ ${product.price}</span>
                                <div class="dim" style="margin-top:4px;font-size:12px">
                                    成色：<c:out value="${empty product.conditionGrade ? '未登记' : product.conditionGrade}"/>
                                    <c:if test="${not empty product.defectDesc}">
                                        · 瑕疵：<c:out value="${fn:substring(product.defectDesc, 0, 28)}"/>
                                    </c:if>
                                </div>
                                <div class="foot">
                                    <c:choose>
                                        <c:when test="${product.status == 1}"><span class="pill pill-ok">已上架</span></c:when>
                                        <c:when test="${product.status == 2}"><span class="pill pill-sold">已售出</span></c:when>
                                        <c:when test="${product.status == 0}"><span class="pill pill-off">已下架</span></c:when>
                                        <c:otherwise><span class="pill">未知</span></c:otherwise>
                                    </c:choose>
                                    <div class="tools">
                                        <a class="btn-ghost" href="${ctx}/product/edit/${product.id}">编辑</a>
                                        <form method="post" action="${ctx}/product/delete/${product.id}" onsubmit="return confirm('确认删除该商品？')">
                                            <button class="btn-link-quiet" type="submit">删除</button>
                                        </form>
                                    </div>
                                </div>
                            </div>
                        </article>
                    </c:forEach>
                </div>

                <div class="table-foot">
                    <span class="count">每页 ${pageInfo.pageSize} 件 · 第 ${pageInfo.pageNum} / ${pageInfo.pages} 页</span>
                    <nav class="pager" aria-label="商品分页">
                        <c:url var="prevUrl" value="/product/list">
                            <c:param name="pageNum" value="${pageInfo.prePage}"/>
                            <c:param name="pageSize" value="${pageInfo.pageSize}"/>
                            <c:if test="${not empty query.brandId}"><c:param name="brandId" value="${query.brandId}"/></c:if>
                            <c:if test="${not empty query.categoryId}"><c:param name="categoryId" value="${query.categoryId}"/></c:if>
                            <c:if test="${not empty query.keyword}"><c:param name="keyword" value="${query.keyword}"/></c:if>
                            <c:if test="${not empty query.minPrice}"><c:param name="minPrice" value="${query.minPrice}"/></c:if>
                            <c:if test="${not empty query.maxPrice}"><c:param name="maxPrice" value="${query.maxPrice}"/></c:if>
                            <c:if test="${not empty query.status}"><c:param name="status" value="${query.status}"/></c:if>
                        </c:url>
                        <a class="${pageInfo.hasPreviousPage ? '' : 'is-disabled'}" href="${prevUrl}">上一页</a>
                        <c:forEach items="${pageInfo.navigatepageNums}" var="num">
                            <c:url var="pageUrl" value="/product/list">
                                <c:param name="pageNum" value="${num}"/>
                                <c:param name="pageSize" value="${pageInfo.pageSize}"/>
                                <c:if test="${not empty query.brandId}"><c:param name="brandId" value="${query.brandId}"/></c:if>
                                <c:if test="${not empty query.categoryId}"><c:param name="categoryId" value="${query.categoryId}"/></c:if>
                                <c:if test="${not empty query.keyword}"><c:param name="keyword" value="${query.keyword}"/></c:if>
                                <c:if test="${not empty query.minPrice}"><c:param name="minPrice" value="${query.minPrice}"/></c:if>
                                <c:if test="${not empty query.maxPrice}"><c:param name="maxPrice" value="${query.maxPrice}"/></c:if>
                                <c:if test="${not empty query.status}"><c:param name="status" value="${query.status}"/></c:if>
                            </c:url>
                            <a class="${num == pageInfo.pageNum ? 'is-current' : ''}" href="${pageUrl}">${num}</a>
                        </c:forEach>
                        <c:url var="nextUrl" value="/product/list">
                            <c:param name="pageNum" value="${pageInfo.nextPage}"/>
                            <c:param name="pageSize" value="${pageInfo.pageSize}"/>
                            <c:if test="${not empty query.brandId}"><c:param name="brandId" value="${query.brandId}"/></c:if>
                            <c:if test="${not empty query.categoryId}"><c:param name="categoryId" value="${query.categoryId}"/></c:if>
                            <c:if test="${not empty query.keyword}"><c:param name="keyword" value="${query.keyword}"/></c:if>
                            <c:if test="${not empty query.minPrice}"><c:param name="minPrice" value="${query.minPrice}"/></c:if>
                            <c:if test="${not empty query.maxPrice}"><c:param name="maxPrice" value="${query.maxPrice}"/></c:if>
                            <c:if test="${not empty query.status}"><c:param name="status" value="${query.status}"/></c:if>
                        </c:url>
                        <a class="${pageInfo.hasNextPage ? '' : 'is-disabled'}" href="${nextUrl}">下一页</a>
                    </nav>
                </div>
            </c:otherwise>
        </c:choose>
<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
