<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>经营统计 | 奢侈品寄售鉴定平台</title>
    <link href="${pageContext.request.contextPath}/static/vendor/bootstrap/bootstrap.min.css" rel="stylesheet">
    <style>
        .chart-box { width: 100%; height: 320px; }
    </style>
</head>
<body class="bg-light">

<nav class="navbar navbar-expand-lg bg-white border-bottom">
    <div class="container">
        <a class="navbar-brand fw-semibold" href="${pageContext.request.contextPath}/product/list">奢侈品寄售鉴定平台</a>
        <div class="navbar-nav ms-auto flex-row gap-3 align-items-center">
            <a class="nav-link small" href="${pageContext.request.contextPath}/brand/list">品牌</a>
            <a class="nav-link small" href="${pageContext.request.contextPath}/product/list">商品</a>
            <a class="nav-link small" href="${pageContext.request.contextPath}/consignment/list">寄售单</a>
            <a class="nav-link small" href="${pageContext.request.contextPath}/authentication/list">鉴定工单</a>
            <a class="nav-link small active" href="${pageContext.request.contextPath}/statistics/index">统计</a>
            <c:choose>
                <c:when test="${not empty sessionScope.sessionUser}">
                    <span class="navbar-text small">当前用户：<strong>${sessionScope.sessionUser.username}</strong></span>
                    <a class="nav-link small" href="${pageContext.request.contextPath}/logout">退出登录</a>
                </c:when>
                <c:otherwise>
                    <a class="nav-link small" href="${pageContext.request.contextPath}/login">登录</a>
                    <a class="nav-link small" href="${pageContext.request.contextPath}/register">注册</a>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</nav>

<main class="container py-4">
    <div class="d-flex align-items-center justify-content-between mb-3">
        <div>
            <h1 class="h4 mb-1">经营统计</h1>
            <span class="text-muted small">数据来自后端 GROUP BY 聚合查询，页面由 ECharts 渲染</span>
        </div>
        <a class="btn btn-sm btn-outline-secondary" href="${pageContext.request.contextPath}/statistics/api/overview">查看聚合接口</a>
    </div>

    <div class="row g-3">
        <div class="col-lg-6">
            <div class="card shadow-sm h-100">
                <div class="card-body">
                    <h2 class="h6 mb-3">各品牌在售商品数</h2>
                    <div id="brandChart" class="chart-box"></div>
                </div>
            </div>
        </div>
        <div class="col-lg-6">
            <div class="card shadow-sm h-100">
                <div class="card-body">
                    <h2 class="h6 mb-3">寄售单状态分布</h2>
                    <div id="consignmentChart" class="chart-box"></div>
                </div>
            </div>
        </div>
        <div class="col-lg-6">
            <div class="card shadow-sm h-100">
                <div class="card-body">
                    <h2 class="h6 mb-3">月度成交额（已支付）</h2>
                    <div id="paymentChart" class="chart-box"></div>
                </div>
            </div>
        </div>
        <div class="col-lg-6">
            <div class="card shadow-sm h-100">
                <div class="card-body">
                    <h2 class="h6 mb-3">鉴定结论分布</h2>
                    <div id="authChart" class="chart-box"></div>
                </div>
            </div>
        </div>
    </div>
</main>

<script src="${pageContext.request.contextPath}/static/vendor/echarts/echarts.min.js"></script>
<script>
    var CONSIGNMENT_STATUS = {0: '待收件', 1: '已收件', 2: '鉴定中', 3: '已通过', 4: '已退回'};
    var AUTH_RESULT = {0: '待复核', 1: '真品', 2: '假货'};

    function labelRows(rows, dict) {
        return (rows || []).map(function (row) {
            var name = row.name;
            if (dict && dict[name] !== undefined) {
                name = dict[name];
            }
            return {name: String(name), value: Number(row.value)};
        });
    }

    function barChart(el, rows, color) {
        var chart = echarts.init(document.getElementById(el));
        chart.setOption({
            tooltip: {trigger: 'axis'},
            grid: {left: 40, right: 20, top: 20, bottom: 40},
            xAxis: {type: 'category', data: rows.map(function (r) { return r.name; }), axisLabel: {interval: 0, rotate: rows.length > 6 ? 25 : 0}},
            yAxis: {type: 'value'},
            series: [{type: 'bar', data: rows.map(function (r) { return r.value; }), itemStyle: {color: color}, barMaxWidth: 40}]
        });
        return chart;
    }

    function pieChart(el, rows) {
        var chart = echarts.init(document.getElementById(el));
        chart.setOption({
            tooltip: {trigger: 'item'},
            legend: {bottom: 0},
            series: [{
                type: 'pie',
                radius: ['40%', '68%'],
                data: rows,
                label: {formatter: '{b}: {c}'}
            }]
        });
        return chart;
    }

    function lineChart(el, rows) {
        var chart = echarts.init(document.getElementById(el));
        chart.setOption({
            tooltip: {trigger: 'axis'},
            grid: {left: 60, right: 20, top: 20, bottom: 40},
            xAxis: {type: 'category', data: rows.map(function (r) { return r.name; })},
            yAxis: {type: 'value'},
            series: [{type: 'line', smooth: true, areaStyle: {}, data: rows.map(function (r) { return r.value; })}]
        });
        return chart;
    }

    var charts = [];
    fetch('${pageContext.request.contextPath}/statistics/api/overview')
        .then(function (resp) { return resp.json(); })
        .then(function (body) {
            var data = body.data || {};
            charts.push(barChart('brandChart', labelRows(data.productByBrand), '#0d6efd'));
            charts.push(pieChart('consignmentChart', labelRows(data.consignmentByStatus, CONSIGNMENT_STATUS)));
            charts.push(lineChart('paymentChart', labelRows(data.paymentByMonth)));
            charts.push(pieChart('authChart', labelRows(data.authByResult, AUTH_RESULT)));
        })
        .catch(function (err) {
            document.querySelectorAll('.chart-box').forEach(function (box) {
                box.innerHTML = '<div class="text-danger small">统计数据加载失败：' + err + '</div>';
            });
        });

    window.addEventListener('resize', function () {
        charts.forEach(function (chart) { chart.resize(); });
    });
</script>
</body>
</html>
