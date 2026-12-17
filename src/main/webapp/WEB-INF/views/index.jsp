<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctxPath = request.getContextPath();
    if (session.getAttribute("user") == null) {
        response.sendRedirect(ctxPath + "/login");
        return;
    }
%>
<html>
<head>
    <title>库存仪表盘 - 仓储进销存管理系统</title>
    <link rel="stylesheet" href="<%= ctxPath %>/static/css/app.css">
    <script src="<%= ctxPath %>/static/js/jquery-3.6.0.min.js"></script>
</head>
<body>
<div class="topbar">
    <div class="brand">仓储进销存管理系统</div>
    <div class="user">
        欢迎，${sessionScope.user.name}
        <a onclick="logout()">退出登录</a>
    </div>
</div>

<div class="container">
    <h2>库存仪表盘</h2>

    <div class="cards">
        <div class="card"><div class="label">商品总数</div><div class="num" id="productCount">-</div><div class="sub">在库 SKU 数</div></div>
        <div class="card"><div class="label">库存总量</div><div class="num" id="totalStock">-</div><div class="sub">所有商品库存合计</div></div>
        <div class="card"><div class="label">累计入库金额</div><div class="num" id="inAmount">-</div><div class="sub">采购入库总额</div></div>
        <div class="card"><div class="label">累计出库金额</div><div class="num" id="outAmount">-</div><div class="sub">领用出库总额</div></div>
    </div>

    <div class="panel-row">
        <div class="panel">
            <h3>分类库存分布</h3>
            <div id="categoryChart"><div class="empty">加载中...</div></div>
        </div>
        <div class="panel">
            <h3>低库存预警 <span class="badge badge-low" id="lowCount">0</span></h3>
            <div id="lowList"><div class="empty">加载中...</div></div>
        </div>
    </div>

    <div class="menu">
        <a href="<%= ctxPath %>/product/list" class="m-product">商品管理</a>
        <a href="<%= ctxPath %>/supplier/list" class="m-supplier">供应商管理</a>
        <a href="<%= ctxPath %>/stock/list" class="m-stock">出入库记录</a>
        <a href="<%= ctxPath %>/stock/create" class="m-primary">新建出入库单</a>
    </div>
</div>

<script>
    var ctxPath = '<%= ctxPath %>';
    $(function() { loadStats(); });

    function loadStats() {
        $.get(ctxPath + '/stock/stats', function(res) {
            if (res.code !== 0) return;
            var d = res.data;
            $('#productCount').text(d.productCount);
            $('#totalStock').text(d.totalStock);
            $('#inAmount').text('¥' + Number(d.inAmount).toLocaleString());
            $('#outAmount').text('¥' + Number(d.outAmount).toLocaleString());
            $('#lowCount').text(d.lowStockCount);
            renderChart(d.categoryStock || []);
            renderLow(d.lowStockList || []);
        });
    }

    function renderChart(list) {
        if (!list.length) { $('#categoryChart').html('<div class="empty">暂无数据</div>'); return; }
        var max = 0;
        $.each(list, function(i, it) { max = Math.max(max, Number(it.totalStock)); });
        var html = '';
        $.each(list, function(i, it) {
            var pct = max > 0 ? Math.round(Number(it.totalStock) / max * 100) : 0;
            html += '<div class="bar-row">' +
                '<div class="bar-label">' + (it.category || '未分类') + '</div>' +
                '<div class="bar-track"><div class="bar-fill" style="width:' + pct + '%"></div></div>' +
                '<div class="bar-val">' + it.totalStock + '</div></div>';
        });
        $('#categoryChart').html(html);
    }

    function renderLow(list) {
        if (!list.length) { $('#lowList').html('<div class="empty">库存充足，无预警</div>'); return; }
        var html = '';
        $.each(list, function(i, p) {
            html += '<div class="low-item"><span class="name">' + p.name + '（' + p.skuNo + '）</span>' +
                '<span class="qty">' + p.stock + ' / 阈值 ' + p.minStock + '</span></div>';
        });
        $('#lowList').html(html);
    }

    function logout() {
        if (!confirm('确定要退出登录吗？')) return;
        $.post(ctxPath + '/user/logout', function(res) {
            if (res.code === 1) window.location.href = ctxPath + '/login';
        });
    }
</script>
</body>
</html>