<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="${brand.id == null ? '新增品牌' : '编辑品牌'}"/>
    <jsp:param name="active" value="brand"/>
</jsp:include>

<div class="page-head">
    <div class="head-row">
        <div>
            <div class="eyebrow">Maisons · ${brand.id == null ? 'Create' : 'Edit'}</div>
            <h1>${brand.id == null ? '新增品牌' : '编辑品牌'}</h1>
        </div>
        <a class="btn btn-outline" href="${ctx}/brand/list">返回列表</a>
    </div>
</div>

<div class="panel form-narrow">
    <c:url var="actionUrl" value="/brand/add"/>
    <c:if test="${brand.id != null}">
        <c:url var="actionUrl" value="/brand/edit/${brand.id}"/>
    </c:if>
    <form method="post" action="${actionUrl}">
        <div class="form-grid">
            <div class="form-row">
                <label class="label" for="brandNameCn">品牌中文名</label>
                <input class="input" id="brandNameCn" name="brandNameCn" value="${brand.brandNameCn}" required placeholder="路易威登">
            </div>
            <div class="form-row">
                <label class="label" for="brandNameEn">品牌英文名</label>
                <input class="input" id="brandNameEn" name="brandNameEn" value="${brand.brandNameEn}" required placeholder="Louis Vuitton">
            </div>
            <div class="form-row">
                <label class="label" for="logoUrl">Logo 地址</label>
                <input class="input" id="logoUrl" name="logoUrl" value="${brand.logoUrl}" placeholder="https:// 或 /static/img/... 可留空">
            </div>
            <div class="form-row">
                <label class="label" for="sortNo">排序号</label>
                <input class="input" id="sortNo" name="sortNo" type="number" value="${empty brand.sortNo ? 0 : brand.sortNo}" required>
                <p class="form-hint">数字越小越靠前。</p>
            </div>
        </div>
        <div class="form-actions">
            <button class="btn" type="submit">保存</button>
            <a class="btn btn-outline" href="${ctx}/brand/list">取消</a>
        </div>
    </form>
</div>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
