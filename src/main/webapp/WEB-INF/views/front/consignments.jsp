<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="我的寄售"/>
    <jsp:param name="active" value="consignments"/>
</jsp:include>

<div class="f-head">
    <div class="eyebrow">My consignments</div>
    <h1>我的寄售</h1>
    <p>鉴定为真后可选择「存档在仓待售」或「退回自售」；假货仅产生鉴定费。</p>
</div>

<div class="f-panel">
    <h2>提交新的寄售单</h2>
    <form method="post" action="${ctx}/front/consignment/add">
        <div class="f-form-grid">
            <div class="f-field f-full">
                <label for="itemName">物品名称</label>
                <input class="f-input" id="itemName" name="itemName" required placeholder="例如：香奈儿 Classic Flap 中号">
            </div>
            <div class="f-field">
                <label for="brandId">品牌</label>
                <select class="f-select" id="brandId" name="brandId">
                    <option value="">请选择</option>
                    <c:forEach items="${brands}" var="b"><option value="${b.id}"><c:out value="${b.brandNameCn}"/></option></c:forEach>
                </select>
            </div>
            <div class="f-field">
                <label for="categoryId">品类</label>
                <select class="f-select" id="categoryId" name="categoryId">
                    <option value="">请选择</option>
                    <c:forEach items="${categories}" var="c"><option value="${c.id}"><c:out value="${c.categoryName}"/></option></c:forEach>
                </select>
            </div>
            <div class="f-field">
                <label for="expectedPrice">期望售价（元）</label>
                <input class="f-input" id="expectedPrice" name="expectedPrice" type="number" min="0" step="0.01" value="0">
            </div>
            <div class="f-field f-full">
                <label for="itemDesc">成色与瑕疵描述</label>
                <input class="f-input" id="itemDesc" name="itemDesc" placeholder="几成新、附件、瑕疵（如边角磨损）">
            </div>
            <div class="f-field f-full">
                <label for="pickupAddress">上门取件地址</label>
                <input class="f-input" id="pickupAddress" name="pickupAddress" placeholder="省市区 + 街道门牌号" required>
            </div>
            <div class="f-field f-full">
                <label for="pickupTime">预约上门时间</label>
                <input class="f-input" id="pickupTime" name="pickupTime" placeholder="如 2026-12-20 14:00-16:00" required>
            </div>
        </div>
        <div style="margin-top:18px"><button class="f-btn" type="submit">提交寄售单</button></div>
    </form>
</div>

<c:choose>
    <c:when test="${empty list}">
        <div class="f-empty"><h2>还没有寄售单</h2><p class="f-muted">提交后会进入「待寄出」，平台签收后送检。</p></div>
    </c:when>
    <c:otherwise>
        <table class="f-table">
            <thead>
            <tr>
                <th scope="col">单号</th><th scope="col">物品</th>
                <th scope="col" style="width:120px">期望价</th>
                <th scope="col" style="width:150px">状态</th>
                <th scope="col" style="width:250px">操作</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${list}" var="o">
                <tr>
                    <td class="f-num"><c:out value="${o.orderNo}"/></td>
                    <td><c:out value="${o.itemName}"/><div class="f-muted"><c:out value="${o.brandName}"/></div>
                        <c:if test="${not empty o.pickupAddress}">
                            <div class="f-muted">取件：<c:out value="${o.pickupAddress}"/> · <c:out value="${o.pickupTime}"/></div>
                        </c:if>
                    </td>
                    <td class="f-num">¥<c:out value="${o.expectedPrice}"/></td>
                    <td>
                        <c:choose>
                            <c:when test="${o.status == 0}"><span class="f-tag">待寄出</span></c:when>
                            <c:when test="${o.status == 1}"><span class="f-tag f-tag-info">已签收</span></c:when>
                            <c:when test="${o.status == 2}"><span class="f-tag f-tag-warn">鉴定中</span>
                                <c:choose>
                                    <c:when test="${o.authResultLatest == 0}">
                                        <div class="f-muted" style="white-space:normal">鉴定师已给出待复核意见，等待鉴定中心出具最终结论</div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="f-muted" style="white-space:normal">平台已送鉴，鉴定中心尚未出具意见</div>
                                    </c:otherwise>
                                </c:choose>
                            </c:when>
                            <c:when test="${o.status == 3}"><span class="f-tag f-tag-ok">真品 · 待选择</span></c:when>
                            <c:when test="${o.status == 4}"><span class="f-tag f-tag-bad">假货 · 待退回</span></c:when>
                            <c:when test="${o.status == 5}"><span class="f-tag f-tag-ok">存档在仓待售</span></c:when>
                            <c:when test="${o.status == 6}"><span class="f-tag">已退回自售</span></c:when>
                            <c:when test="${o.status == 7}"><span class="f-tag f-tag-ok">已售出</span></c:when>
                            <c:otherwise><span class="f-tag">已取消</span></c:otherwise>
                        </c:choose>
                        <c:if test="${not empty o.authResult}">
                            <div class="f-muted">鉴定：<c:choose><c:when test="${o.authResult == 1}">真品</c:when><c:otherwise>假货</c:otherwise></c:choose></div>
                        </c:if>
                        <c:if test="${o.appraisalStatus == 1 and o.authResult != 2}">
                            <div class="f-muted">平台估价：<strong>¥<c:out value="${o.appraisedPrice}"/></strong>（管理员已审核通过）</div>
                        </c:if>
                        <c:if test="${not empty o.authRemark}">
                            <div class="f-muted" style="white-space:normal">鉴定意见：<c:out value="${o.authRemark}"/></div>
                        </c:if>
                        <c:if test="${not empty o.itemDesc}">
                            <div class="f-muted" style="white-space:normal">瑕疵描述：<c:out value="${o.itemDesc}"/></div>
                        </c:if>
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${o.status == 2}">
                                <span class="f-muted">等待管理员在「鉴定工作台」出具真品 / 假货结论；结论出具后此处会显示「同意上架 / 退回自售」或「假货待退回」</span>
                            </c:when>
                            <c:when test="${o.status == 3}">
                                <div class="f-row">
                                    <form method="post" action="${ctx}/front/choose/${o.id}" style="margin:0">
                                        <input type="hidden" name="choice" value="1">
                                        <button class="f-btn f-btn-sm" type="submit">同意上架</button>
                                    </form>
                                    <form method="post" action="${ctx}/front/choose/${o.id}" style="margin:0">
                                        <input type="hidden" name="choice" value="2">
                                        <button class="f-btn f-btn-outline f-btn-sm" type="submit">退回自售</button>
                                    </form>
                                </div>
                                <div class="f-muted" style="margin-top:6px">上架后开始按月计仓储费 ¥80 + 养护费 ¥50（由卖家承担）；退回自售仅承担鉴定费 ¥199</div>
                            </c:when>
                            <c:when test="${o.status == 4}">
                                <span class="f-muted">假货：仅鉴定费 ¥199，等待平台退回</span>
                                <c:if test="${not empty o.returnTrackingNo}">
                                    <div class="f-muted">回寄单号：<c:out value="${o.returnTrackingNo}"/></div>
                                </c:if>
                            </c:when>
                            <c:when test="${o.status == 5}">
                                <span class="f-muted">在仓待售，等待管理员从鉴定工单一键上架；月度费用记在本寄售单账单中</span>
                            </c:when>
                            <c:when test="${o.status == 6}">
                                <span class="f-muted">已退回自售</span>
                                <c:if test="${not empty o.returnTrackingNo}">
                                    <div class="f-muted">回寄单号：<c:out value="${o.returnTrackingNo}"/></div>
                                </c:if>
                            </c:when>
                            <c:when test="${o.status == 7}">
                                <span class="f-muted">成交价 ¥<c:out value="${o.salePrice}"/></span>
                                <c:forEach items="${settlements}" var="s">
                                    <c:if test="${s.consignmentId == o.id}">
                                        <div class="f-feebox">
                                            <div class="f-feebox-title">结算单 · 成交后按 10% 佣金与卖家结算</div>
                                            <div class="f-fee-row"><span>成交价</span><span>¥<c:out value="${s.salePrice}"/></span></div>
                                            <div class="f-fee-row"><span>平台佣金（10%）</span><span>¥<c:out value="${s.commission}"/></span></div>
                                            <div class="f-fee-row"><span>卖家实收（90%）</span><span>¥<c:out value="${s.amount}"/></span></div>
                                            <div class="f-fee-row"><span>结算状态</span><span>
                                                <c:choose>
                                                    <c:when test="${s.status == 1}"><span class="f-tag f-tag-ok">已结算</span></c:when>
                                                    <c:otherwise><span class="f-tag f-tag-warn">待管理员结算</span></c:otherwise>
                                                </c:choose>
                                            </span></div>
                                        </div>
                                    </c:if>
                                </c:forEach>
                            </c:when>
                            <c:otherwise><span class="f-muted">等待平台处理</span></c:otherwise>
                        </c:choose>
                        <c:set var="hasFee" value="false"/>
                        <c:forEach items="${bills}" var="b">
                            <c:if test="${b.consignmentId == o.id}"><c:set var="hasFee" value="true"/></c:if>
                        </c:forEach>
                        <c:if test="${hasFee}">
                            <div class="f-feebox">
                                <div class="f-feebox-title">鉴定报告 · 扣费明细</div>
                                <c:forEach items="${bills}" var="b">
                                    <c:if test="${b.consignmentId == o.id}">
                                        <div class="f-fee-row">
                                            <span><c:out value="${b.remark}"/>（<c:out value="${b.period}"/>）</span>
                                            <span>¥<c:out value="${b.amount}"/></span>
                                            <c:choose>
                                                <c:when test="${b.status == 1}">
                                                    <span class="f-tag f-tag-ok">已支付</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <form method="post" action="${ctx}/front/bill/pay/${b.id}" style="margin:0">
                                                        <button class="f-btn f-btn-sm" type="submit">去支付</button>
                                                    </form>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </c:if>
                                </c:forEach>
                            </div>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </c:otherwise>
</c:choose>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
