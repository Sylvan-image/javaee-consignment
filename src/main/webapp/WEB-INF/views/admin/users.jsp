<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="普通账户"/>
    <jsp:param name="active" value="admin-users"/>
</jsp:include>

<div class="page-head">
    <div class="head-row">
        <div>
            <div class="eyebrow">Accounts</div>
            <h1>全部普通账户</h1>
        </div>
        <div class="count">共 ${empty users ? 0 : fn:length(users)} 个注册用户</div>
    </div>
    <p class="form-hint" style="margin-top:8px">普通用户可联系管理员进行「重置密码」恢复，恢复的初始密码为123456</p>
</div>

<div class="panel">
    <c:choose>
        <c:when test="${empty users}">
            <div class="empty">
                <div class="mark">还没有普通账户</div>
                <p>用户注册后会自动出现在这里。</p>
            </div>
        </c:when>
        <c:otherwise>
            <table class="data">
                <thead>
                <tr>
                    <th scope="col" style="width:70px">ID</th>
                    <th scope="col">用户名</th>
                    <th scope="col">实名</th>
                    <th scope="col" style="width:140px">手机号</th>
                    <th scope="col" style="width:90px">状态</th>
                    <th scope="col" style="width:180px">注册时间</th>
                    <th scope="col" style="width:100px">操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${users}" var="u">
                    <tr>
                        <td class="dim">${u.id}</td>
                        <td class="strong"><c:out value="${u.username}"/></td>
                        <td><c:out value="${empty u.realName ? '—' : u.realName}"/></td>
                        <td class="dim"><c:out value="${empty u.phone ? '—' : u.phone}"/></td>
                        <td><c:choose><c:when test="${u.status == 1}"><span class="pill pill-ok">正常</span></c:when><c:otherwise><span class="pill pill-bad">已拉黑</span></c:otherwise></c:choose></td>
                        <td class="dim"><c:out value="${u.createTime}"/></td>
                        <td>
                            <form method="post" action="${ctx}/admin/user/status/${u.id}" style="margin:0">
                                <c:choose>
                                    <c:when test="${u.status == 1}">
                                        <input type="hidden" name="status" value="0">
                                        <button class="btn-ghost" type="submit" onclick="return confirm('确认拉黑该用户？拉黑后其无法登录。')">拉黑</button>
                                    </c:when>
                                    <c:otherwise>
                                        <input type="hidden" name="status" value="1">
                                        <button class="btn-ghost" type="submit">恢复</button>
                                    </c:otherwise>
                                </c:choose>
                            </form>
                            <form method="post" action="${ctx}/admin/user/reset-password/${u.id}" style="margin:4px 0 0">
                                <button class="btn-ghost" type="submit" onclick="return confirm('确认将该用户密码重置为 123456？')">重置密码</button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
