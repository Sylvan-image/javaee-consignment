<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="合作品牌商"/>
    <jsp:param name="active" value="brand"/>
    <jsp:param name="action" value="新增品牌"/>
    <jsp:param name="actionHref" value="/brand/add"/>
</jsp:include>

<div class="page-head">
    <div class="head-row">
        <div>
            <div class="eyebrow">Maisons</div>
            <h1>合作品牌商</h1>
        </div>
        <div class="count">共 ${pageInfo.total} 个品牌 · 第 ${pageInfo.pageNum} / ${pageInfo.pages} 页</div>
    </div>
</div>

<div class="panel">
    <c:choose>
        <c:when test="${empty pageInfo.list}">
            <div class="empty">
                <div class="mark">还没有品牌</div>
                <p>先录入品牌，商品才能归类。</p>
                <a class="btn btn-outline" href="${ctx}/brand/add">新增品牌</a>
            </div>
        </c:when>
        <c:otherwise>
            <table class="data">
                <thead>
                <tr>
                    <th scope="col" style="width:70px">ID</th>
                    <th scope="col">中文名</th>
                    <th scope="col">英文名</th>
                    <th scope="col" style="width:90px">Logo</th>
                    <th scope="col" style="width:90px">排序号</th>
                    <th scope="col" style="width:170px">操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${pageInfo.list}" var="brand">
                    <tr>
                        <td class="dim">${brand.id}</td>
                        <td class="strong">${brand.brandNameCn}</td>
                        <td>${brand.brandNameEn}</td>
                        <td>
                            <c:choose>
                                <c:when test="${not empty brand.logoUrl}">
                                    <img class="thumb-xs" src="${brand.logoUrl}" alt="${brand.brandNameCn}">
                                </c:when>
                                <c:otherwise><span class="dim">无</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="dim">${brand.sortNo}</td>
                        <td>
                            <div class="tools">
                                <a class="btn-ghost" href="${ctx}/brand/edit/${brand.id}">编辑</a>
                                <form method="post" action="${ctx}/brand/delete/${brand.id}" onsubmit="return confirm('确认删除该品牌？')">
                                    <button class="btn-link-quiet" type="submit">删除</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </c:otherwise>
    </c:choose>

    <c:if test="${not empty pageInfo.list}">
        <div class="table-foot">
            <span class="count">每页 ${pageInfo.pageSize} 条</span>
            <nav class="pager" aria-label="品牌分页">
                <a class="${pageInfo.hasPreviousPage ? '' : 'is-disabled'}" href="${ctx}/brand/list?pageNum=${pageInfo.prePage}&pageSize=${pageInfo.pageSize}">上一页</a>
                <c:forEach items="${pageInfo.navigatepageNums}" var="num">
                    <a class="${num == pageInfo.pageNum ? 'is-current' : ''}" href="${ctx}/brand/list?pageNum=${num}&pageSize=${pageInfo.pageSize}">${num}</a>
                </c:forEach>
                <a class="${pageInfo.hasNextPage ? '' : 'is-disabled'}" href="${ctx}/brand/list?pageNum=${pageInfo.nextPage}&pageSize=${pageInfo.pageSize}">下一页</a>
            </nav>
        </div>
    </c:if>
</div>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
