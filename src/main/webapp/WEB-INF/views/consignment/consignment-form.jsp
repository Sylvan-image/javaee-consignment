<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:choose>
    <c:when test="${order.id == null}">
        <c:set var="formTitle" value="新增寄售单"/>
        <c:set var="formLede" value="登记寄售人提交的物品、品牌、期望价与实物图，提交后进入待收件。"/>
    </c:when>
    <c:otherwise>
        <c:set var="formTitle" value="编辑寄售单"/>
        <c:set var="formLede" value="修改物品信息；状态流转请回到寄售单列表操作。"/>
    </c:otherwise>
</c:choose>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="寄售单"/>
    <jsp:param name="active" value="consignment"/>
</jsp:include>

<div class="page-head">
    <div class="head-row">
        <div>
            <div class="eyebrow">Consignment</div>
            <h1>${formTitle}</h1>
        </div>
        <a class="btn btn-outline" href="${ctx}/consignment/list">返回列表</a>
    </div>
</div>

<c:if test="${order.id != null}">
    <div class="notice">
        单号：${order.orderNo}　寄售人：${order.sellerName}　当前状态：
        <c:choose>
            <c:when test="${order.status == 0}">待收件</c:when>
            <c:when test="${order.status == 1}">已收件</c:when>
            <c:when test="${order.status == 2}">鉴定中</c:when>
            <c:when test="${order.status == 3}">已通过</c:when>
            <c:when test="${order.status == 4}">已退回</c:when>
        </c:choose>
    </div>
</c:if>

<c:url var="actionUrl" value="/consignment/add"/>
<c:if test="${order.id != null}">
    <c:url var="actionUrl" value="/consignment/edit/${order.id}"/>
</c:if>

<form class="form-grid" method="post" action="${actionUrl}">
    <div class="field field-span2">
        <label class="label" for="itemName">物品名称</label>
        <input class="input" id="itemName" name="itemName" value="${order.itemName}" placeholder="例如：香奈儿 Classic Flap 中号 鱼子酱牛皮" required>
    </div>

    <div class="field">
        <label class="label" for="expectedPrice">期望价（元）</label>
        <input class="input" id="expectedPrice" name="expectedPrice" type="number" step="0.01" min="0" value="${empty order.expectedPrice ? 0 : order.expectedPrice}" required>
    </div>

    <div class="field">
        <label class="label" for="brandId">品牌</label>
        <select class="select" id="brandId" name="brandId" required>
            <option value="">请选择品牌</option>
            <c:forEach items="${brands}" var="brand">
                <option value="${brand.id}" ${order.brandId == brand.id ? 'selected' : ''}>${brand.brandNameCn}</option>
            </c:forEach>
        </select>
    </div>

    <div class="field">
        <label class="label" for="categoryId">品类</label>
        <select class="select" id="categoryId" name="categoryId">
            <option value="">请选择品类</option>
            <c:forEach items="${categories}" var="category">
                <option value="${category.id}" ${order.categoryId == category.id ? 'selected' : ''}>${category.categoryName}</option>
            </c:forEach>
        </select>
    </div>

    <div class="field field-span2">
        <label class="label" for="itemDesc">物品描述</label>
        <textarea class="input" id="itemDesc" name="itemDesc" rows="4" placeholder="成色、附件、瑕疵说明">${order.itemDesc}</textarea>
    </div>

    <div class="field field-span2">
        <label class="label" for="pickupAddress">上门取件地址（专员上门，卖家无需自行寄件）</label>
        <input class="input" id="pickupAddress" name="pickupAddress" value="${order.pickupAddress}" placeholder="省市区 + 街道门牌号">
        <p class="form-hint">代卖家登记时填写；管理员在寄售单列表可直接看到地址与预约时段。</p>
    </div>

    <div class="field field-span2">
        <label class="label" for="pickupTime">预约上门时间</label>
        <input class="input" id="pickupTime" name="pickupTime" value="${order.pickupTime}" placeholder="如 2026-12-20 14:00-16:00">
    </div>

    <div class="field field-span2">
        <label class="label" for="remark">实物图地址</label>
        <input class="input" id="remark" name="remark" value="${order.remark}" placeholder="https:// 或 /static/img/products/xxx.jpg">
        <p class="form-hint">填写图片链接后，列表与详情会显示缩略图；留空则不展示。</p>
    </div>

    <div class="field-span2 form-actions">
        <button class="btn" type="submit">保存</button>
        <a class="btn btn-outline" href="${ctx}/consignment/list">取消</a>
    </div>
</form>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
