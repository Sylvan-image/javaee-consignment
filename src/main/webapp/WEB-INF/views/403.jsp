<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="403 无权访问"/>
    <jsp:param name="active" value=""/>
</jsp:include>

<div class="page-head">
    <div class="head-row">
        <div>
            <div class="eyebrow">Access Denied</div>
            <h1>${empty message ? '当前角色无权访问该功能' : message}</h1>
        </div>
        <div class="count">403</div>
    </div>
</div>

<div class="panel">
    <p class="dim">
        当前登录用户：<strong class="strong">${sessionScope.sessionUser.username}</strong>
        <c:choose>
            <c:when test="${sessionScope.sessionUser.roleId == 1}">（管理员）</c:when>
            <c:when test="${sessionScope.sessionUser.roleId == 2}">（鉴定师）</c:when>
            <c:otherwise>（普通用户）</c:otherwise>
        </c:choose>
    </p>
    <div class="form-actions">
        <a class="btn" href="${ctx}/product/list">返回商品列表</a>
        <a class="btn btn-outline" href="${ctx}/logout">切换账号</a>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
