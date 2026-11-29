<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>出错了 | 奢侈品寄售鉴定平台</title>
    <link href="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<main class="container py-5">
    <div class="card shadow-sm mx-auto" style="max-width:720px">
        <div class="card-body">
            <h1 class="h5 text-danger mb-3">请求处理失败</h1>
            <p class="mb-2 text-muted">页面在服务端抛出异常，详细信息见控制台日志。</p>
            <pre class="bg-body-tertiary p-3 rounded small mb-0" style="white-space:pre-wrap">${ex}</pre>
        </div>
        <div class="card-footer bg-white">
            <a class="btn btn-sm btn-outline-secondary" href="${pageContext.request.contextPath}/brand/list">返回品牌列表</a>
        </div>
    </div>
</main>
</body>
</html>
