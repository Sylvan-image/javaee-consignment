<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="鉴定工单"/>
    <jsp:param name="active" value="authentication"/>
    <jsp:param name="action" value="选择寄售单"/>
    <jsp:param name="actionHref" value="/consignment/list"/>
</jsp:include>

<div class="page-head">
    <div class="head-row">
        <div>
            <div class="eyebrow">Authentication</div>
            <h1>鉴定工单</h1>
        </div>
        <div class="count">共 ${pageInfo.total} 条 · 第 ${pageInfo.pageNum} / ${pageInfo.pages} 页</div>
    </div>
</div>

<div class="panel panel-flush">
    <c:choose>
        <c:when test="${empty pageInfo.list}">
            <div class="empty">
                <div class="mark">暂无鉴定记录</div>
                <p>寄售单进入「鉴定中」后，在寄售单列表打开该单的鉴定工作台录入结论。</p>
                <a class="btn btn-outline" href="${ctx}/consignment/list">去寄售单列表</a>
            </div>
        </c:when>
        <c:otherwise>
            <table class="data data-wide">
                <thead>
                <tr>
                    <th scope="col" style="width:140px">寄售单号</th>
                    <th scope="col">物品</th>
                    <th scope="col" style="width:110px">鉴定师</th>
                    <th scope="col" style="width:92px">结论</th>
                    <th scope="col" style="width:170px">成色 / 瑕疵</th>
                    <th scope="col" style="width:136px">鉴定时间</th>
                    <th scope="col" style="width:92px">凭证</th>
                    <th scope="col">意见</th>
                    <th scope="col" style="width:130px">操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${pageInfo.list}" var="auth">
                    <tr>
                        <td class="mono">${auth.orderNo}</td>
                        <td class="cell-title">${auth.itemName}</td>
                        <td>${auth.authenticatorName}</td>
                        <td>
                            <c:choose>
                                <c:when test="${auth.result == 0}"><span class="pill pill-warn">待复核</span></c:when>
                                <c:when test="${auth.result == 1}"><span class="pill pill-ok">真品</span></c:when>
                                <c:when test="${auth.result == 2}"><span class="pill pill-bad">假货</span></c:when>
                                <c:otherwise><span class="pill">未知</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="dim" style="white-space:normal">
                            <c:choose>
                                <c:when test="${not empty auth.conditionGrade}"><span class="pill pill-ok"><c:out value="${auth.conditionGrade}"/></span></c:when>
                                <c:otherwise><span class="dim">未登记</span></c:otherwise>
                            </c:choose>
                            <c:if test="${not empty auth.defectDesc}"><br><c:out value="${fn:substring(auth.defectDesc, 0, 30)}"/></c:if>
                        </td>
                        <td class="dim mono">${auth.authTime}</td>
                        <td>
                            <c:choose>
                                <c:when test="${not empty auth.evidenceUrl}">
                                    <img class="thumb-xs" src="${auth.evidenceUrl}" alt="鉴定凭证" onerror="this.style.display='none'">
                                </c:when>
                                <c:otherwise><span class="dim">无</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="dim">${auth.remark}</td>
                        <td>
                            <div class="tools tools-nowrap">
                                <a class="btn-ghost" href="${ctx}/authentication/workbench/${auth.consignmentId}">工作台</a>
                                <form method="post" action="${ctx}/authentication/delete/${auth.id}" onsubmit="return confirm('确认删除该鉴定记录？')">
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
                <nav class="pager" aria-label="鉴定工单分页">
                    <a class="${pageInfo.hasPreviousPage ? '' : 'is-disabled'}" href="${ctx}/authentication/list?pageNum=${pageInfo.prePage}&pageSize=${pageInfo.pageSize}">上一页</a>
                    <c:forEach items="${pageInfo.navigatepageNums}" var="num">
                        <a class="${num == pageInfo.pageNum ? 'is-current' : ''}" href="${ctx}/authentication/list?pageNum=${num}&pageSize=${pageInfo.pageSize}">${num}</a>
                    </c:forEach>
                    <a class="${pageInfo.hasNextPage ? '' : 'is-disabled'}" href="${ctx}/authentication/list?pageNum=${pageInfo.nextPage}&pageSize=${pageInfo.pageSize}">下一页</a>
                </nav>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<c:if test="${not empty appraisals}">
    <div class="panel panel-flush" style="margin-top:20px">
        <div class="page-head"><div class="head-row"><div>
            <div class="eyebrow">Appraisal · 第二级</div>
            <h1>平台估价审核</h1>
        </div></div></div>
        <p class="form-hint" style="margin:0 0 14px">鉴定师给出估价 → 管理员审核；通过后卖家才能在「我的寄售」看到平台估价。</p>
        <table class="data data-wide">
            <thead>
            <tr>
                <th scope="col" style="width:150px">寄售单号</th>
                <th scope="col">物品</th>
                <th scope="col" style="width:120px">卖家期望价</th>
                <th scope="col" style="width:120px">平台估价</th>
                <th scope="col" style="width:110px">鉴定师</th>
                <th scope="col" style="width:110px">状态</th>
                <th scope="col" style="width:170px">操作</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${appraisals}" var="a">
                <tr>
                    <td class="mono"><c:out value="${a.orderNo}"/></td>
                    <td class="cell-title"><c:out value="${a.itemName}"/></td>
                    <td class="price-cell">¥<c:out value="${a.expectedPrice}"/></td>
                    <td class="price-cell">¥<c:out value="${a.appraisedPrice}"/></td>
                    <td><c:out value="${a.appraiserName}"/></td>
                    <td>
                        <c:choose>
                            <c:when test="${a.appraisalStatus == 0}"><span class="pill pill-warn">待审核</span></c:when>
                            <c:when test="${a.appraisalStatus == 1}"><span class="pill pill-ok">已通过</span></c:when>
                            <c:otherwise><span class="pill pill-bad">已驳回</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <c:if test="${a.appraisalStatus == 0 and sessionScope.sessionUser.roleId == 1}">
                            <div class="tools tools-nowrap">
                                <form method="post" action="${ctx}/authentication/appraise/review/${a.consignmentId}" style="margin:0">
                                    <input type="hidden" name="status" value="1">
                                    <button class="btn-ghost" type="submit">通过</button>
                                </form>
                                <form method="post" action="${ctx}/authentication/appraise/review/${a.consignmentId}" style="margin:0">
                                    <input type="hidden" name="status" value="2">
                                    <button class="btn-ghost" type="submit">驳回</button>
                                </form>
                            </div>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</c:if>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
