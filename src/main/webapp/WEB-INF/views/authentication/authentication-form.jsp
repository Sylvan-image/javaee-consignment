<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:choose>
    <c:when test="${authentication.id == null}">
        <c:set var="formTitle" value="录入鉴定结论"/>
        <c:set var="formLede" value="选择寄售单与鉴定师，给出真品 / 假货 / 待复核结论，并附凭证与意见。"/>
    </c:when>
    <c:otherwise>
        <c:set var="formTitle" value="编辑鉴定结论"/>
        <c:set var="formLede" value="复核并修正既有结论；保存后寄售单状态会随之更新。"/>
    </c:otherwise>
</c:choose>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="鉴定工单"/>
    <jsp:param name="active" value="authentication"/>
</jsp:include>

<div class="page-head">
    <div class="head-row">
        <div>
            <div class="eyebrow">Authentication</div>
            <h1>${formTitle}</h1>
        </div>
        <a class="btn btn-outline" href="${ctx}/authentication/list">返回列表</a>
    </div>
</div>

<c:url var="actionUrl" value="/authentication/add"/>
<c:if test="${authentication.id != null}">
    <c:url var="actionUrl" value="/authentication/edit/${authentication.id}"/>
</c:if>

<form class="form-grid" method="post" action="${actionUrl}">
    <div class="field field-span2">
        <label class="label" for="consignmentId">寄售单</label>
        <select class="select" id="consignmentId" name="consignmentId" required>
            <option value="">请选择寄售单</option>
            <c:forEach items="${consignments}" var="order">
                <option value="${order.id}" ${authentication.consignmentId == order.id ? 'selected' : ''}>${order.orderNo} - ${order.itemName}</option>
            </c:forEach>
        </select>
    </div>

    <div class="field">
        <label class="label" for="authenticatorId">鉴定师</label>
        <select class="select" id="authenticatorId" name="authenticatorId" required>
            <option value="">请选择鉴定师</option>
            <c:forEach items="${authenticators}" var="user">
                <option value="${user.id}" ${authentication.authenticatorId == user.id ? 'selected' : ''}>${user.username} - ${user.realName}</option>
            </c:forEach>
        </select>
    </div>

    <div class="field">
        <label class="label" for="result">鉴定结论</label>
        <select class="select" id="result" name="result" required>
            <option value="0" ${authentication.result == 0 ? 'selected' : ''}>待复核</option>
            <option value="1" ${authentication.result == 1 ? 'selected' : ''}>真品</option>
            <option value="2" ${authentication.result == 2 ? 'selected' : ''}>假货</option>
        </select>
    </div>

    <div class="field field-span2">
        <label class="label" for="evidenceUrl">凭证图片</label>
        <input class="input" id="evidenceUrl" name="evidenceUrl" value="${authentication.evidenceUrl}" placeholder="https:// 或 /static/img/products/xxx.jpg">
        <p class="form-hint">鉴定凭证可为细节图、编号照或检测报告截图。</p>
    </div>

    <div class="field field-span2">
        <label class="label" for="remark">鉴定意见</label>
        <textarea class="input" id="remark" name="remark" rows="4" placeholder="结论依据、疑点说明">${authentication.remark}</textarea>
    </div>

    <div class="field-span2 form-actions">
        <button class="btn" type="submit">保存</button>
        <a class="btn btn-outline" href="${ctx}/authentication/list">取消</a>
    </div>
</form>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
