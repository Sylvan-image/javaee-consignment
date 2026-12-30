<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="经营统计"/>
    <jsp:param name="active" value="statistics"/>
</jsp:include>

<div class="page-head">
    <div class="head-row">
        <div>
            <div class="eyebrow">Insights</div>
            <h1>经营统计</h1>
        </div>
        <a class="btn btn-outline" href="${ctx}/statistics/api/overview">查看聚合接口</a>
    </div>
</div>

<div class="stat-grid">
    <section class="panel">
        <header class="panel-head">
            <h2>各品牌在售商品数</h2>
        </header>
        <div id="brandChart" class="chart-box"></div>
    </section>

    <section class="panel">
        <header class="panel-head">
            <h2>寄售单状态分布</h2>
        </header>
        <div id="consignmentChart" class="chart-box"></div>
    </section>

    <section class="panel">
        <header class="panel-head">
            <h2>月度成交额（已支付）</h2>
        </header>
        <div id="paymentChart" class="chart-box"></div>
    </section>

    <section class="panel">
        <header class="panel-head">
            <h2>鉴定结论分布</h2>
        </header>
        <div id="authChart" class="chart-box"></div>
    </section>
</div>

<script src="${ctx}/static/vendor/echarts/echarts.min.js"></script>
<script>
    var CONSIGNMENT_STATUS = {0: '待收件', 1: '已收件', 2: '鉴定中', 3: '已通过', 4: '已退回'};
    var AUTH_RESULT = {0: '待复核', 1: '真品', 2: '假货'};
    var INK = '#14110f';
    var ACCENT = '#7c1f2e';
    var GOLD = '#b08d57';
    var OK = '#2f6b4f';

    function labelRows(rows, dict) {
        return (rows || []).map(function (row) {
            var name = row.name;
            if (dict && dict[name] !== undefined) {
                name = dict[name];
            }
            return {name: String(name), value: Number(row.value)};
        });
    }

    function baseAxis(rows) {
        return {
            axisLine: {lineStyle: {color: '#cfc7bb'}},
            axisTick: {show: false},
            axisLabel: {color: '#3d3935', fontSize: 11, interval: 0, rotate: rows.length > 6 ? 25 : 0},
            splitLine: {lineStyle: {color: '#efeae1'}}
        };
    }

    function barChart(el, rows, color) {
        var chart = echarts.init(document.getElementById(el));
        chart.setOption({
            tooltip: {trigger: 'axis'},
            grid: {left: 8, right: 12, top: 18, bottom: 8, containLabel: true},
            xAxis: Object.assign({type: 'category', data: rows.map(function (r) { return r.name; })}, baseAxis(rows)),
            yAxis: {type: 'value', axisLine: {show: false}, axisTick: {show: false}, axisLabel: {color: '#3d3935', fontSize: 11}, splitLine: {lineStyle: {color: '#efeae1'}}},
            series: [{type: 'bar', data: rows.map(function (r) { return r.value; }), itemStyle: {color: color}, barMaxWidth: 34}]
        });
        return chart;
    }

    function pieChart(el, rows, colors) {
        var chart = echarts.init(document.getElementById(el));
        chart.setOption({
            tooltip: {trigger: 'item'},
            legend: {bottom: 0, icon: 'circle', itemWidth: 8, itemHeight: 8, textStyle: {color: '#3d3935', fontSize: 11}},
            color: colors,
            series: [{
                type: 'pie',
                radius: ['48%', '70%'],
                center: ['50%', '44%'],
                itemStyle: {borderColor: '#fff', borderWidth: 3},
                data: rows,
                label: {color: '#3d3935', fontSize: 11, formatter: '{b} {c}'},
                labelLine: {lineStyle: {color: '#cfc7bb'}}
            }]
        });
        return chart;
    }

    function lineChart(el, rows) {
        var chart = echarts.init(document.getElementById(el));
        chart.setOption({
            tooltip: {trigger: 'axis', valueFormatter: function (v) { return '¥' + Number(v).toLocaleString(); }},
            grid: {left: 8, right: 12, top: 18, bottom: 8, containLabel: true},
            xAxis: Object.assign({type: 'category', data: rows.map(function (r) { return r.name; })}, baseAxis(rows)),
            yAxis: {type: 'value', axisLine: {show: false}, axisTick: {show: false}, axisLabel: {color: '#3d3935', fontSize: 11, formatter: function (v) { return v / 10000 + '万'; }}, splitLine: {lineStyle: {color: '#efeae1'}}},
            series: [{
                type: 'line',
                smooth: true,
                symbol: 'circle',
                symbolSize: 5,
                data: rows.map(function (r) { return r.value; }),
                itemStyle: {color: ACCENT},
                lineStyle: {color: ACCENT, width: 2},
                areaStyle: {color: 'rgba(124,31,46,.08)'}
            }]
        });
        return chart;
    }

    var charts = [];
    fetch('${ctx}/statistics/api/overview')
        .then(function (resp) { return resp.json(); })
        .then(function (body) {
            var data = body.data || {};
            charts.push(barChart('brandChart', labelRows(data.productByBrand), '#7B2D35'));
            charts.push(pieChart('consignmentChart', labelRows(data.consignmentByStatus, CONSIGNMENT_STATUS), [INK, '#5c6b73', GOLD, OK, ACCENT]));
            charts.push(lineChart('paymentChart', labelRows(data.paymentByMonth)));
            charts.push(pieChart('authChart', labelRows(data.authByResult, AUTH_RESULT), [GOLD, OK, ACCENT]));
        })
        .catch(function (err) {
            document.querySelectorAll('.chart-box').forEach(function (box) {
                box.innerHTML = '<p class="dim">统计数据加载失败：' + err + '</p>';
            });
        });

    window.addEventListener('resize', function () {
        charts.forEach(function (chart) { chart.resize(); });
    });
</script>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
