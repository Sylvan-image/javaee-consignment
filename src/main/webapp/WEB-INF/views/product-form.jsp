<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="${product.id == null ? '新增商品' : '编辑商品'}"/>
    <jsp:param name="active" value="product"/>
</jsp:include>

<div class="page-head">
    <div class="head-row">
        <div>
            <div class="eyebrow">Catalogue · ${product.id == null ? 'Create' : 'Edit'}</div>
            <h1>${product.id == null ? '新增商品' : '编辑商品'}</h1>
        </div>
        <a class="btn btn-outline" href="${ctx}/product/list">返回列表</a>
    </div>
</div>

<div class="panel">
    <c:url var="actionUrl" value="/product/add"/>
    <c:if test="${product.id != null}">
        <c:url var="actionUrl" value="/product/edit/${product.id}"/>
    </c:if>

    <div class="form-split">
        <form method="post" action="${actionUrl}" enctype="multipart/form-data">
            <div class="form-grid">
                <div class="form-row">
                    <label class="label" for="productNo">商品编号</label>
                    <input class="input" id="productNo" name="productNo" value="${product.productNo}" required placeholder="P20260901013">
                </div>
                <div class="form-row">
                    <label class="label" for="title">商品标题</label>
                    <input class="input" id="title" name="title" value="${product.title}" required placeholder="路易威登 Zippy 拉链钱包 老花">
                </div>
                <div class="form-row">
                    <label class="label" for="brandId">品牌</label>
                    <select class="select" id="brandId" name="brandId" required>
                        <option value="">请选择品牌</option>
                        <c:forEach items="${brands}" var="brand">
                            <option value="${brand.id}" ${product.brandId == brand.id ? 'selected' : ''}>${brand.brandNameCn}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-row">
                    <label class="label" for="categoryId">品类</label>
                    <select class="select" id="categoryId" name="categoryId" required>
                        <option value="">请选择品类</option>
                        <c:forEach items="${categories}" var="category">
                            <option value="${category.id}" ${product.categoryId == category.id ? 'selected' : ''}>${category.categoryName}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-row">
                    <label class="label" for="consignmentId">来源寄售单 ID</label>
                    <input class="input" id="consignmentId" name="consignmentId" type="number" value="${product.consignmentId}" placeholder="可留空">
                </div>
                <div class="form-row">
                    <label class="label" for="price">售价</label>
                    <input class="input" id="price" name="price" type="number" step="0.01" value="${empty product.price ? 0 : product.price}" required>
                </div>
                <div class="form-row">
                    <label class="label" for="originalPrice">原价</label>
                    <input class="input" id="originalPrice" name="originalPrice" type="number" step="0.01" value="${product.originalPrice}">
                </div>
                <div class="form-row">
                    <label class="label" for="stock">库存</label>
                    <input class="input" id="stock" name="stock" type="number" value="${empty product.stock ? 1 : product.stock}" required>
                </div>
                <div class="form-row">
                    <label class="label" for="status">状态</label>
                    <select class="select" id="status" name="status" required>
                        <option value="0" ${product.status == 0 ? 'selected' : ''}>已下架</option>
                        <option value="1" ${empty product.status || product.status == 1 ? 'selected' : ''}>已上架</option>
                        <option value="2" ${product.status == 2 ? 'selected' : ''}>已售出</option>
                    </select>
                </div>
                <div class="form-row form-row-wide">
                    <label class="label" for="coverUrl">封面图 URL</label>
                    <input class="input" id="coverUrl" name="coverUrl" value="${product.coverUrl}" placeholder="https://... 或上传后自动写入 /upload/xxx.jpg">
                </div>
                <div class="form-row form-row-wide">
                    <label class="label" for="image">上传封面图</label>
                    <input class="input" id="image" name="image" type="file" accept="image/*">
                    <p class="form-hint">支持 jpg / jpeg / png / gif / webp，单张不超过 5MB；上传成功会覆盖上面的封面地址。</p>
                </div>
                <div class="form-row form-row-wide">
                    <label class="label" for="publishTime">上架时间</label>
                    <input class="input" id="publishTime" name="publishTime" value="${product.publishTime}" placeholder="2026-11-01T10:00:00">
                </div>
                <div class="form-row">
                    <label class="label" for="conditionGrade">成色等级</label>
                    <select class="select" id="conditionGrade" name="conditionGrade">
                        <option value="">请选择</option>
                        <option value="全新" ${product.conditionGrade == '全新' ? 'selected' : ''}>全新</option>
                        <option value="98新" ${product.conditionGrade == '98新' ? 'selected' : ''}>98新</option>
                        <option value="95新" ${product.conditionGrade == '95新' ? 'selected' : ''}>95新</option>
                        <option value="9成新" ${product.conditionGrade == '9成新' ? 'selected' : ''}>9成新</option>
                        <option value="85新" ${product.conditionGrade == '85新' ? 'selected' : ''}>85新</option>
                        <option value="8成新" ${product.conditionGrade == '8成新' ? 'selected' : ''}>8成新</option>
                    </select>
                    <p class="form-hint">二手孤品必填，商城卡片会展示成色徽标。</p>
                </div>
                <div class="form-row">
                    <label class="label" for="defectDesc">瑕疵描述</label>
                    <input class="input" id="defectDesc" name="defectDesc" value="${fn:escapeXml(product.defectDesc)}" placeholder="如 边角轻微磨损、内里有使用痕迹">
                </div>
                <div class="form-row form-row-wide">
                    <label class="label" for="description">商品描述</label>
                    <textarea class="input" id="description" name="description" rows="4" placeholder="成色、尺寸、配件、瑕疵说明">${product.description}</textarea>
                </div>
            </div>
            <div class="form-actions">
                <button class="btn" type="submit">保存</button>
                <a class="btn btn-outline" href="${ctx}/product/list">取消</a>
            </div>
        </form>

        <aside class="form-aside">
            <div class="eyebrow">Cover</div>
            <div class="cover-preview">
                <c:choose>
                    <c:when test="${not empty product.coverUrl}">
                        <c:choose>
                            <c:when test="${fn:startsWith(product.coverUrl, 'http')}">
                                <img src="${product.coverUrl}" alt="当前封面">
                            </c:when>
                            <c:otherwise>
                                <img src="${ctx}${product.coverUrl}" alt="当前封面">
                            </c:otherwise>
                        </c:choose>
                    </c:when>
                    <c:otherwise><span class="noimg">尚未设置封面</span></c:otherwise>
                </c:choose>
            </div>
            <p class="form-hint">图片按 4:5 竖版展示效果最好，建议 700×875 像素、白底。</p>
        </aside>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
