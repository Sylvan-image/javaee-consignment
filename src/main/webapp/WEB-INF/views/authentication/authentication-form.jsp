<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="roleId" value="${sessionScope.sessionUser.roleId}"/>
<c:set var="stage1Done" value="${hasFinalAuth}"/>
<c:set var="stage2Done" value="${consignment.appraisalStatus == 1}"/>
<c:set var="stage3Done" value="${not empty product}"/>
<c:choose>
    <c:when test="${not stage1Done}"><c:set var="curStage" value="1"/></c:when>
    <c:when test="${not stage2Done}"><c:set var="curStage" value="2"/></c:when>
    <c:when test="${not stage3Done}"><c:set var="curStage" value="3"/></c:when>
    <c:otherwise><c:set var="curStage" value="4"/></c:otherwise>
</c:choose>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="鉴定工作台"/>
    <jsp:param name="active" value="authentication"/>
</jsp:include>

<div class="page-head">
    <div class="head-row">
        <div>
            <div class="eyebrow">Authentication Workbench</div>
            <h1>鉴定工作台</h1>
        </div>
        <a class="btn btn-outline" href="${ctx}/authentication/list">返回工单列表</a>
    </div>
</div>

<!-- 阶段化动作：一个寄售单一个工作台，按顺序推进，不跨阶段暴露动作 -->
<div class="panel" style="margin-bottom:20px">
    <div class="eyebrow">Workflow</div>
    <h2>流程进度</h2>
    <p class="form-hint" style="margin:0 0 12px">一个寄售单对应一个工作台；下面的动作只按当前阶段出现，避免出现「还没出结论就能定价 / 已经上架还能再上架」。</p>
    <div style="display:flex;flex-wrap:wrap;gap:10px;align-items:center">
        <c:choose>
            <c:when test="${isFake}">
                <span class="pill pill-ok">① 出具鉴定结论 · 已完成（假货）</span>
                <span class="dim">→</span>
                <span class="pill ${consignmentStatus == 6 ? 'pill-ok' : 'pill-warn'}">② 登记回寄单号 ${consignmentStatus == 6 ? '· 已完成' : ''}</span>
                <span class="dim">→</span>
                <span class="pill ${consignmentStatus == 6 ? 'pill-ok' : ''}">完成 · 已退回自售</span>
                <span class="pill pill-bad">假货：退回自售，不上架</span>
            </c:when>
            <c:otherwise>
                <c:set var="s1cls" value="${stage1Done ? 'pill-ok' : (curStage == 1 ? 'pill-warn' : '')}"/>
                <c:set var="s2cls" value="${stage2Done ? 'pill-ok' : (curStage == 2 ? 'pill-warn' : '')}"/>
                <c:set var="s3cls" value="${stage3Done ? 'pill-ok' : (curStage == 3 ? 'pill-warn' : '')}"/>
                <span class="pill ${s1cls}">① 出具鉴定结论 ${stage1Done ? '· 已完成' : ''}</span>
                <span class="dim">→</span>
                <span class="pill ${s2cls}">② 设定平台估价 ${stage2Done ? '· 已完成' : ''}</span>
                <span class="dim">→</span>
                <span class="pill ${s3cls}">③ 上架至商品库 ${stage3Done ? '· 已完成' : ''}</span>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<c:if test="${not empty consignment}">
    <div class="panel">
        <div class="eyebrow">Consignment</div>
        <h2>寄售单信息</h2>
        <p class="form-hint" style="margin:0 0 12px">本页唯一的信息来源：期望价、估价、成色、瑕疵、关联商品都在这里汇总，下面的动作面板只负责写入当前阶段该写的字段。</p>
        <table class="data">
            <tbody>
            <tr><th scope="row" style="width:140px">单号</th><td class="mono"><c:out value="${consignment.orderNo}"/></td></tr>
            <tr><th scope="row">物品</th><td><c:out value="${consignment.itemName}"/></td></tr>
            <tr><th scope="row">寄售单状态</th><td><span class="pill">status ${consignmentStatus}</span> <span class="dim">（2 鉴定中 · 3 待卖家选择 · 5 存档在仓待售）</span></td></tr>
            <tr><th scope="row">卖家期望价</th><td class="price-cell">¥<c:out value="${consignment.expectedPrice}"/></td></tr>
            <tr><th scope="row">平台估价</th>
                <td>
                    <c:choose>
                        <c:when test="${isFake}"><span class="dim">不适用 · 假货不估价、不上架，只产生鉴定费</span></c:when>
                        <c:when test="${consignment.appraisalStatus == 1}">
                            <strong class="price-cell">¥<c:out value="${consignment.appraisedPrice}"/></strong>
                            <span class="pill pill-ok">已审核通过 · 卖家可见</span>
                        </c:when>
                        <c:when test="${consignment.appraisalStatus == 2}">
                            <span class="pill pill-bad">已驳回</span> 可重新给价
                        </c:when>
                        <c:when test="${consignment.appraisalStatus == 0}">
                            <span class="pill pill-warn">¥<c:out value="${consignment.appraisedPrice}"/> · 待管理员审核</span>
                        </c:when>
                        <c:otherwise><span class="dim">鉴定师尚未给出估价</span></c:otherwise>
                    </c:choose>
                </td>
            </tr>
            <tr><th scope="row">成色等级</th>
                <td><c:choose>
                    <c:when test="${not empty authentication.conditionGrade}"><span class="pill pill-ok"><c:out value="${authentication.conditionGrade}"/></span></c:when>
                    <c:when test="${not empty product.conditionGrade}"><span class="pill pill-ok"><c:out value="${product.conditionGrade}"/></span></c:when>
                    <c:otherwise><span class="dim">鉴定结论尚未登记</span></c:otherwise>
                </c:choose></td>
            </tr>
            <tr><th scope="row">瑕疵描述</th>
                <td><c:choose>
                    <c:when test="${not empty authentication.defectDesc}"><c:out value="${authentication.defectDesc}"/></c:when>
                    <c:when test="${not empty product.defectDesc}"><c:out value="${product.defectDesc}"/></c:when>
                    <c:otherwise><span class="dim">鉴定结论尚未登记</span></c:otherwise>
                </c:choose></td>
            </tr>
            <tr><th scope="row">鉴定师</th>
                <td><c:choose>
                    <c:when test="${not empty authentication.authenticatorName}"><c:out value="${authentication.authenticatorName}"/></c:when>
                    <c:otherwise><span class="dim">尚未指定</span></c:otherwise>
                </c:choose></td>
            </tr>
            <tr><th scope="row">关联商品</th>
                <td><c:choose>
                    <c:when test="${not empty product}">
                        <span class="mono"><c:out value="${product.productNo}"/></span>
                        · 挂牌价 ¥<c:out value="${product.listPrice}"/>
                        <c:if test="${not empty product.conditionGrade}">· 成色 <c:out value="${product.conditionGrade}"/></c:if>
                        <c:if test="${not empty product.defectDesc}">· 瑕疵 <c:out value="${fn:substring(product.defectDesc, 0, 40)}"/></c:if>
                        <c:if test="${not empty product.coverUrl}"><br><span class="dim">封面图：<c:out value="${product.coverUrl}"/></span></c:if>
                    </c:when>
                    <c:otherwise><span class="dim">尚未上架生成商品</span></c:otherwise>
                </c:choose></td>
            </tr>
            </tbody>
        </table>
    </div>
</c:if>

<!-- 阶段 ①：出具 / 复核鉴定结论（成色、瑕疵只在这里录一次） -->
<div class="panel" style="margin-top:20px">
    <div class="eyebrow">Stage 1 · Conclusion</div>
    <h2>鉴定结论</h2>
    <c:choose>
        <c:when test="${hasFinalAuth}">
            <p class="form-hint" style="margin:0 0 12px">已出具最终结论，不可修改；如需更正请在工单列表删除记录后重新出具。</p>
            <table class="data">
                <tbody>
                <tr><th scope="row" style="width:140px">结论</th><td>
                    <c:choose>
                        <c:when test="${authentication.result == 1}"><span class="pill pill-ok">真品</span></c:when>
                        <c:otherwise><span class="pill pill-bad">假货</span></c:otherwise>
                    </c:choose>
                </td></tr>
                <tr><th scope="row">鉴定师</th><td><c:out value="${authentication.authenticatorName}"/></td></tr>
                <tr><th scope="row">成色等级</th><td><c:out value="${authentication.conditionGrade}"/></td></tr>
                <tr><th scope="row">瑕疵描述</th><td><c:out value="${authentication.defectDesc}"/></td></tr>
                <tr><th scope="row">凭证图片</th><td class="mono"><c:out value="${authentication.evidenceUrl}"/></td></tr>
                <tr><th scope="row">鉴定意见</th><td><c:out value="${authentication.remark}"/></td></tr>
                <tr><th scope="row">鉴定时间</th><td class="mono"><c:out value="${authentication.authTime}"/></td></tr>
                </tbody>
            </table>
        </c:when>
        <c:when test="${consignmentStatus == 2}">
            <c:url var="actionUrl" value="/authentication/add"/>
            <c:if test="${authentication.id != null}">
                <c:url var="actionUrl" value="/authentication/edit/${authentication.id}"/>
            </c:if>
            <p class="form-hint" style="margin:0 0 12px">${authentication.id == null ? '选择鉴定师，给出真品 / 假货 / 待复核结论，并登记成色、瑕疵与凭证。' : '复核并修正待复核结论；保存后寄售单状态会随之更新。'}</p>
            <form class="form-grid" method="post" action="${actionUrl}">
                <div class="field field-span2">
                    <label class="label">寄售单</label>
                    <input type="hidden" name="consignmentId" value="${authentication.consignmentId}">
                    <div class="input" style="background:#f6f4f0;color:#6b6258" readonly><c:out value="${consignment.orderNo}"/> - <c:out value="${consignment.itemName}"/>（期望价 ¥<c:out value="${consignment.expectedPrice}"/>）</div>
                    <p class="form-hint">工作台已绑定本寄售单，不可在此改选。</p>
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
                        <option value="">请选择鉴定结论</option>
                        <option value="0" ${authentication.result == 0 ? 'selected' : ''}>待复核（不出最终结论）</option>
                        <option value="1" ${authentication.result == 1 ? 'selected' : ''}>真品</option>
                        <option value="2" ${authentication.result == 2 ? 'selected' : ''}>假货</option>
                    </select>
                    <p class="form-hint">必须明确选择「真品」或「假货」才会推进寄售单状态并生成鉴定费账单；选「待复核」只记录意见，卖家侧仍显示「鉴定中」。</p>
                </div>

                <div class="field">
                    <label class="label" for="conditionGrade">成色等级</label>
                    <select class="select" id="conditionGrade" name="conditionGrade">
                        <option value="">请选择</option>
                        <option value="全新" ${authentication.conditionGrade == '全新' ? 'selected' : ''}>全新</option>
                        <option value="98新" ${authentication.conditionGrade == '98新' ? 'selected' : ''}>98新</option>
                        <option value="95新" ${authentication.conditionGrade == '95新' ? 'selected' : ''}>95新</option>
                        <option value="9成新" ${authentication.conditionGrade == '9成新' ? 'selected' : ''}>9成新</option>
                        <option value="85新" ${authentication.conditionGrade == '85新' ? 'selected' : ''}>85新</option>
                        <option value="8成新" ${authentication.conditionGrade == '8成新' ? 'selected' : ''}>8成新</option>
                    </select>
                    <p class="form-hint">成色只在这里登记一次，上架时自动带入商品，商城卡片会展示徽标。</p>
                </div>

                <div class="field">
                    <label class="label" for="defectDesc">瑕疵描述</label>
                    <input class="input" id="defectDesc" name="defectDesc" value="${fn:escapeXml(authentication.defectDesc)}" placeholder="如 边角轻微磨损、内里有使用痕迹">
                </div>

                <div class="field field-span2">
                    <label class="label" for="evidenceUrl">凭证图片</label>
                    <input class="input" id="evidenceUrl" name="evidenceUrl" value="${fn:escapeXml(authentication.evidenceUrl)}" placeholder="https:// 或 /static/img/products/xxx.jpg">
                    <p class="form-hint">鉴定凭证可为细节图、编号照或检测报告截图。</p>
                </div>

                <div class="field field-span2">
                    <label class="label" for="remark">鉴定意见</label>
                    <textarea class="input" id="remark" name="remark" rows="4" placeholder="结论依据、疑点说明"><c:out value="${authentication.remark}"/></textarea>
                </div>

                <div class="field-span2 form-actions">
                    <button class="btn" type="submit">保存鉴定结论</button>
                    <a class="btn btn-outline" href="${ctx}/authentication/list">取消</a>
                </div>
            </form>
        </c:when>
        <c:otherwise>
            <p class="form-hint" style="margin:0">当前寄售单状态（${consignmentStatus}）不是「2 鉴定中」，不能出具鉴定结论。请先在寄售单列表完成签收与送鉴。</p>
        </c:otherwise>
    </c:choose>
</div>

<!-- 阶段 ②：平台估价。仅真品有估价意义；写入口只在工作台，审核动作只在工单列表审核区，职责单一 -->
<c:if test="${isGenuine}">
    <div class="panel" style="margin-top:20px">
        <div class="eyebrow">Stage 2 · Appraisal</div>
        <h2>平台估价</h2>
        <c:choose>
            <c:when test="${roleId == 1}">
                <p class="form-hint" style="margin:0 0 12px">鉴定中心线下鉴定后回传结果：录入预估价格，保存即通过审核、卖家在「我的寄售」可见。鉴定师取本工单指定的 <strong><c:out value="${authentication.authenticatorName}"/></strong>，不再单独选人，避免两套鉴定师字段不一致。</p>
                <form method="post" action="${ctx}/authentication/appraise/admin/${authentication.consignmentId}" class="f-row" style="margin-top:12px;flex-wrap:wrap;gap:10px">
                    <input class="input" type="number" name="appraisedPrice" min="1" step="0.01" required
                           value="${consignment.appraisedPrice}" placeholder="平台估价（元）" style="width:220px">
                    <button class="btn" type="submit">保存并发布估价</button>
                </form>
            </c:when>
            <c:when test="${roleId == 2}">
                <p class="form-hint" style="margin:0 0 12px">鉴定师给出平台估价</p>
                <p class="form-hint" style="margin:0 0 12px">估价提交后进入「待管理员审核」，审核通过后卖家才能在「我的寄售」看到这个价格。</p>
                <form method="post" action="${ctx}/authentication/appraise/${authentication.consignmentId}" class="f-row" style="margin-top:12px">
                    <input class="input" id="appraisedPrice" type="number" name="appraisedPrice" min="1" step="0.01" required
                           placeholder="平台估价（元）" style="width:220px">
                    <button class="btn" type="submit">提交估价</button>
                </form>
            </c:when>
        </c:choose>
        <c:if test="${consignment.appraisalStatus == 0}">
            <p class="form-hint" style="margin:12px 0 0">当前为待审核状态：请管理员到「鉴定工单 → 平台估价审核」区处理，本工作台不重复提供审核按钮。</p>
        </c:if>
    </div>
</c:if>

<!-- 阶段 ③：上架。只有真品、在仓、且尚未生成商品时才出现，杜绝幽灵上架按钮 -->
<c:if test="${not isFake}">
<c:choose>
    <c:when test="${canPublish and roleId == 1}">
        <div class="panel" style="margin-top:20px">
            <div class="eyebrow">Stage 3 · Publish</div>
            <h2>真品已获卖家同意上架</h2>
            <p class="form-hint" style="margin:0 0 12px">该寄售单已鉴定为真品，卖家已同意上架并进入在仓待售。<strong>必须先选定封面图</strong>并填写挂牌价；成色与瑕疵从鉴定结论自动带入，不再重复录入。</p>
            <form method="post" action="${ctx}/authentication/publish/${authentication.consignmentId}" class="form-grid" style="margin-top:12px"
                  onsubmit="return confirm('确认将此真品一键上架到商品库？')">
                <div class="field">
                    <label class="label" for="coverUrl">封面图（必选）</label>
                    <select class="select" id="coverUrl" name="coverUrl" required>
                        <option value="">请选择图片</option>
                        <c:forEach items="${imageOptions}" var="img">
                            <option value="${img}"><c:out value="${img}"/></option>
                        </c:forEach>
                    </select>
                    <p class="form-hint">只能从图片库已上传的图片中选择，未选图无法上架。</p>
                </div>
                <div class="field">
                    <label class="label" for="listPrice">挂牌价（元）</label>
                    <input class="input" id="listPrice" name="listPrice" type="number" min="1" step="0.01"
                           value="${not empty consignment.appraisedPrice ? consignment.appraisedPrice : consignment.expectedPrice}" required>
                    <p class="form-hint">默认取平台估价（无估价时取卖家期望价），可在此调整。</p>
                </div>
                <div class="field">
                    <label class="label">成色等级</label>
                    <div class="input" style="background:#f6f4f0;color:#6b6258" readonly><c:out value="${authentication.conditionGrade}"/></div>
                    <p class="form-hint">取自鉴定结论，上架自动带入。</p>
                </div>
                <div class="field field-span2">
                    <label class="label">瑕疵描述</label>
                    <div class="input" style="background:#f6f4f0;color:#6b6258;white-space:normal" readonly><c:out value="${authentication.defectDesc}"/></div>
                    <p class="form-hint">取自鉴定结论，上架自动带入。</p>
                </div>
                <div class="field-span2 form-actions">
                    <button class="btn" type="submit">上架至商品库</button>
                </div>
            </form>
        </div>
    </c:when>
    <c:when test="${stage3Done}">
        <div class="panel" style="margin-top:20px">
            <div class="eyebrow">Stage 3 · Publish</div>
            <h2>已上架至商品库</h2>
            <p class="form-hint" style="margin:0">本寄售单已生成商品 <span class="mono"><c:out value="${product.productNo}"/></span>，无需也不允许重复上架；商品信息见上方「寄售单信息」。</p>
        </div>
    </c:when>
    <c:when test="${stage1Done and authentication.result == 1}">
        <div class="panel" style="margin-top:20px">
            <div class="eyebrow">Stage 3 · Publish</div>
            <h2>等待上架条件</h2>
            <p class="form-hint" style="margin:0">真品需卖家同意上架（寄售单状态 5 存档在仓）后，管理员才能在此选封面图并上架。</p>
        </div>
    </c:when>
</c:choose>
</c:if>

<!-- 假货分支：不做平台估价、不上架，直接登记回寄单号完成退回；卖家只承担鉴定费 -->
<c:if test="${isFake}">
    <div class="panel" style="margin-top:20px">
        <div class="eyebrow">Stage 2 · Return</div>
        <h2>假货退回自售</h2>
        <p class="form-hint" style="margin:0 0 12px">该寄售单已判定为假货：无需设定平台估价、不会上架生成商品；只产生一次性鉴定费 ¥199，由卖家本人在「费用账单」支付。</p>
        <table class="data" style="margin-bottom:14px">
            <thead><tr><th scope="col">账单号</th><th scope="col">费用类型</th><th scope="col">金额</th><th scope="col">状态</th></tr></thead>
            <tbody>
            <c:forEach items="${fakeBills}" var="b">
                <tr>
                    <td class="mono"><c:out value="${b.billNo}"/></td>
                    <td><c:choose><c:when test="${b.feeType == 1}">鉴定费</c:when><c:otherwise>其他费用</c:otherwise></c:choose></td>
                    <td class="price-cell">¥<c:out value="${b.amount}"/></td>
                    <td><c:choose><c:when test="${b.status == 1}"><span class="pill pill-ok">已支付</span></c:when><c:otherwise><span class="pill pill-warn">待卖家支付</span></c:otherwise></c:choose></td>
                </tr>
            </c:forEach>
            <c:if test="${empty fakeBills}"><tr><td colspan="4" class="dim">暂无费用账单</td></tr></c:if>
            </tbody>
        </table>
        <c:choose>
            <c:when test="${consignmentStatus == 6}">
                <p class="form-hint" style="margin:0"><span class="pill pill-ok">已退回自售</span> 回寄单号：<strong><c:out value="${consignment.returnTrackingNo}"/></strong>；卖家端可见单号，闭环完成。</p>
            </c:when>
            <c:when test="${roleId == 1}">
                <form method="post" action="${ctx}/admin/consignment/return-track/${authentication.consignmentId}" class="f-row" style="margin-top:12px;flex-wrap:wrap;gap:10px">
                    <input class="input" type="text" name="trackingNo" maxlength="64" placeholder="回寄单号" required style="width:220px">
                    <button class="btn" type="submit">登记回寄并退回</button>
                </form>
                <p class="form-hint" style="margin:10px 0 0">登记后寄售单状态由 4 假货待退回 → 6 已退回自售，卖家在「我的寄售」看到回寄单号；此单不再提供估价与上架动作。</p>
            </c:when>
            <c:otherwise>
                <p class="form-hint" style="margin:0">鉴定师可查看结论与账单，登记回寄单号由管理员完成。</p>
            </c:otherwise>
        </c:choose>
    </div>
</c:if>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
