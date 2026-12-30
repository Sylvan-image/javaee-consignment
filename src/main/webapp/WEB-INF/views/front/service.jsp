<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="人工客服"/>
    <jsp:param name="active" value="service"/>
</jsp:include>

<div class="f-head">
    <div class="eyebrow">Customer service</div>
    <h1>人工客服</h1>
</div>

<c:if test="${not isAdmin}">
    <div class="f-panel">
        <h2>提交新问题</h2>
        <form method="post" action="${ctx}/front/service">
            <div class="f-form-grid">
                <div class="f-field f-full">
                    <label for="subject">主题</label>
                    <input class="f-input" id="subject" name="subject" required placeholder="例如：鉴定进度咨询">
                </div>
                <div class="f-field f-full">
                    <label for="content">问题描述</label>
                    <textarea class="f-input f-textarea" id="content" name="content" required placeholder="请描述遇到的问题"></textarea>
                </div>
            </div>
            <div style="margin-top:16px"><button class="f-btn" type="submit">提交工单</button></div>
        </form>
    </div>
</c:if>

<c:choose>
    <c:when test="${empty tickets}">
        <div class="f-empty"><h2>暂无工单</h2><p class="f-muted">有问题随时在上面提交。</p></div>
    </c:when>
    <c:otherwise>
        <table class="f-table">
            <thead>
            <tr><th scope="col">主题</th><th scope="col">内容</th><th scope="col" style="width:110px">状态</th><th scope="col">回复</th><c:if test="${isAdmin}"><th scope="col" style="width:200px">操作</th></c:if></tr>
            </thead>
            <tbody>
            <c:forEach items="${tickets}" var="t">
                <tr>
                    <td><c:out value="${t.subject}"/><c:if test="${isAdmin}"><div class="f-muted"><c:out value="${t.username}"/></div></c:if></td>
                    <td class="f-muted"><c:out value="${t.content}"/></td>
                    <td><c:choose><c:when test="${t.status == 1}"><span class="f-tag f-tag-ok">已回复</span></c:when><c:otherwise><span class="f-tag f-tag-warn">待回复</span></c:otherwise></c:choose></td>
                    <td><c:out value="${empty t.reply ? '—' : t.reply}"/></td>
                    <c:if test="${isAdmin}">
                        <td>
                            <c:if test="${t.status == 0}">
                                <form method="post" action="${ctx}/front/service/reply/${t.id}" class="f-stack" style="margin:0">
                                    <input class="f-input" name="reply" placeholder="输入回复" required>
                                    <button class="f-btn f-btn-sm" type="submit">回复</button>
                                </form>
                            </c:if>
                        </td>
                    </c:if>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </c:otherwise>
</c:choose>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
