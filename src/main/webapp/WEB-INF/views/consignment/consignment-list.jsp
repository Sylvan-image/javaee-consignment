<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="寄售单"/>
    <jsp:param name="active" value="consignment"/>
    <jsp:param name="action" value="新增寄售单"/>
    <jsp:param name="actionHref" value="/consignment/add"/>
</jsp:include>

<div class="page-head">
    <div class="head-row">
        <div>
            <div class="eyebrow">Consignment · 后台</div>
            <h1>寄售单</h1>
        </div>
        <div class="count">共 ${pageInfo.total} 张 · 第 ${pageInfo.pageNum} / ${pageInfo.pages} 页</div>
    </div>
</div>

<section class="filters">
    <form method="get" action="${ctx}/consignment/list">
        <div class="field">
            <label class="label" for="status">状态</label>
            <select class="select" id="status" name="status">
                <option value="">全部状态</option>
                <option value="0" ${query.status == 0 ? 'selected' : ''}>待寄出</option>
                <option value="1" ${query.status == 1 ? 'selected' : ''}>已签收</option>
                <option value="2" ${query.status == 2 ? 'selected' : ''}>鉴定中</option>
                <option value="3" ${query.status == 3 ? 'selected' : ''}>真品·待选择</option>
                <option value="4" ${query.status == 4 ? 'selected' : ''}>假货·待退回</option>
                <option value="5" ${query.status == 5 ? 'selected' : ''}>存档在仓待售</option>
                <option value="6" ${query.status == 6 ? 'selected' : ''}>已退回自售</option>
                <option value="7" ${query.status == 7 ? 'selected' : ''}>已售出</option>
                <option value="8" ${query.status == 8 ? 'selected' : ''}>已取消</option>
            </select>
        </div>
        <div class="field field-span2">
            <label class="label" for="keyword">寄售人</label>
            <input class="input" id="keyword" name="keyword" value="${query.keyword}" placeholder="按用户名关键字搜索">
        </div>
        <div class="field actions">
            <button class="btn btn-sm" type="submit">查询</button>
            <a class="btn btn-sm btn-outline" href="${ctx}/consignment/list">重置</a>
        </div>
    </form>
</section>

<div class="panel panel-flush">
    <c:choose>
        <c:when test="${empty pageInfo.list}">
            <div class="empty">
                <div class="mark">没有符合条件的寄售单</div>
                <p>调整状态或寄售人关键字后再试一次。</p>
                <a class="btn btn-outline" href="${ctx}/consignment/list">查看全部</a>
            </div>
        </c:when>
        <c:otherwise>
            <table class="data data-wide data-consignment">
                <thead>
                <tr>
                    <th scope="col" style="width:132px">单号</th>
                    <th scope="col" style="width:92px">寄售人</th>
                    <th scope="col" class="col-item">物品</th>
                    <th scope="col" style="width:104px">期望价</th>
                    <th scope="col" style="width:112px">状态</th>
                    <th scope="col" style="width:132px">签收时间</th>
                    <th scope="col" class="col-pickup" style="width:250px">上门取件信息</th>
                    <th scope="col" style="width:238px">操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${pageInfo.list}" var="order">
                    <tr>
                        <td class="mono"><c:out value="${order.orderNo}"/></td>
                        <td><c:out value="${order.sellerName}"/></td>
                        <td>
                            <div class="cell-title"><c:out value="${order.itemName}"/></div>
                            <div class="cell-sub"><c:out value="${order.brandName}"/></div>
                            <c:if test="${not empty order.remark}"><div class="cell-note"><c:out value="${order.remark}"/></div></c:if>
                        </td>
                        <td class="price-cell">¥<c:out value="${order.expectedPrice}"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${order.status == 0}"><span class="pill">待寄出</span></c:when>
                                <c:when test="${order.status == 1}"><span class="pill pill-info">已签收</span></c:when>
                                <c:when test="${order.status == 2}"><span class="pill pill-warn">鉴定中</span></c:when>
                                <c:when test="${order.status == 3}"><span class="pill pill-ok">真品·待选择</span></c:when>
                                <c:when test="${order.status == 4}"><span class="pill pill-bad">假货·待退回</span></c:when>
                                <c:when test="${order.status == 5}"><span class="pill pill-ok">存档在仓</span></c:when>
                                <c:when test="${order.status == 6}"><span class="pill">已退回自售</span></c:when>
                                <c:when test="${order.status == 7}"><span class="pill pill-ok">已售出</span></c:when>
                                <c:otherwise><span class="pill">已取消</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="dim mono"><c:out value="${order.receiveTime}"/></td>
                        <td class="dim col-pickup" style="white-space:normal">
                            <c:choose>
                                <c:when test="${not empty order.pickupAddress}">
                                    <div>地址：<c:out value="${order.pickupAddress}"/></div>
                                    <div>预约：<c:out value="${order.pickupTime}"/></div>
                                    <c:if test="${not empty order.returnTrackingNo}">
                                        <div>回寄单号：<c:out value="${order.returnTrackingNo}"/></div>
                                    </c:if>
                                </c:when>
                                <c:otherwise><span class="dim">卖家未填写</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <div class="tools tools-nowrap">
                                <c:if test="${order.status == 0}">
                                    <form method="post" action="${ctx}/admin/consignment/status/${order.id}">
                                        <input type="hidden" name="status" value="1"><button class="btn-ghost" type="submit">签收</button>
                                    </form>
                                </c:if>
                                <c:if test="${order.status == 1}">
                                    <form method="post" action="${ctx}/admin/consignment/status/${order.id}">
                                        <input type="hidden" name="status" value="2"><button class="btn-ghost" type="submit">确认送鉴</button>
                                    </form>
                                </c:if>
                                <c:if test="${order.status == 5}">
                                    <form method="post" action="${ctx}/admin/consignment/status/${order.id}">
                                        <input type="hidden" name="status" value="6"><button class="btn-ghost" type="submit">撤仓退回</button>
                                    </form>
                                </c:if>
                                <c:if test="${order.status == 2}">
                                    <a class="btn-ghost" href="${ctx}/authentication/workbench/${order.id}">鉴定工作台</a>
                                </c:if>
                                <c:if test="${order.status == 3}">
                                    <span class="dim">等待卖家在个人中心选择上架 / 退回</span>
                                </c:if>
                                <c:if test="${order.status == 4}">
                                    <form method="post" action="${ctx}/admin/consignment/status/${order.id}">
                                        <input type="hidden" name="status" value="6"><button class="btn-ghost" type="submit">确认退回</button>
                                    </form>
                                    <span class="dim">假货：仅鉴定费 ¥199，待回寄</span>
                                </c:if>
                                <c:if test="${order.status == 4 or order.status == 6}">
                                    <c:choose>
                                        <c:when test="${empty order.returnTrackingNo}">
                                            <form method="post" action="${ctx}/admin/consignment/return-track/${order.id}" style="margin:0" class="tools-nowrap">
                                                <input class="input" type="text" name="trackingNo" maxlength="64"
                                                       placeholder="回寄单号" required style="width:120px">
                                                <button class="btn-ghost" type="submit">登记回寄</button>
                                            </form>
                                        </c:when>
                                        <c:otherwise><span class="pill pill-info">已回寄 ${order.returnTrackingNo}</span></c:otherwise>
                                    </c:choose>
                                </c:if>
                                <form method="post" action="${ctx}/consignment/delete/${order.id}" onsubmit="return confirm('确认删除该寄售单？')">
                                    <button class="btn-link-quiet" type="submit">删除</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>

            <div class="table-foot">
                <span class="count">每页 ${pageInfo.pageSize} 条</span>
                <nav class="pager" aria-label="寄售单分页">
                    <c:url var="prevUrl" value="/consignment/list">
                        <c:param name="pageNum" value="${pageInfo.prePage}"/>
                        <c:param name="pageSize" value="${pageInfo.pageSize}"/>
                        <c:if test="${not empty query.status}"><c:param name="status" value="${query.status}"/></c:if>
                        <c:if test="${not empty query.keyword}"><c:param name="keyword" value="${query.keyword}"/></c:if>
                    </c:url>
                    <a class="${pageInfo.hasPreviousPage ? '' : 'is-disabled'}" href="${prevUrl}">上一页</a>
                    <c:forEach items="${pageInfo.navigatepageNums}" var="num">
                        <c:url var="pageUrl" value="/consignment/list">
                            <c:param name="pageNum" value="${num}"/>
                            <c:param name="pageSize" value="${pageInfo.pageSize}"/>
                            <c:if test="${not empty query.status}"><c:param name="status" value="${query.status}"/></c:if>
                            <c:if test="${not empty query.keyword}"><c:param name="keyword" value="${query.keyword}"/></c:if>
                        </c:url>
                        <a class="${num == pageInfo.pageNum ? 'is-current' : ''}" href="${pageUrl}">${num}</a>
                    </c:forEach>
                    <c:url var="nextUrl" value="/consignment/list">
                        <c:param name="pageNum" value="${pageInfo.nextPage}"/>
                        <c:param name="pageSize" value="${pageInfo.pageSize}"/>
                        <c:if test="${not empty query.status}"><c:param name="status" value="${query.status}"/></c:if>
                        <c:if test="${not empty query.keyword}"><c:param name="keyword" value="${query.keyword}"/></c:if>
                    </c:url>
                    <a class="${pageInfo.hasNextPage ? '' : 'is-disabled'}" href="${nextUrl}">下一页</a>
                </nav>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
