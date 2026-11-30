<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="出错了"/>
    <jsp:param name="active" value=""/>
</jsp:include>

<div class="page-head">
    <div class="head-row">
        <div>
            <div class="eyebrow">Error</div>
            <h1>请求处理失败</h1>
        </div>
    </div>
</div>

<div class="panel">
    <pre class="error-trace">${ex}</pre>
    <div class="form-actions">
        <a class="btn" href="${ctx}/product/list">返回商品列表</a>
        <a class="btn btn-outline" href="${ctx}/consignment/list">寄售单</a>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
