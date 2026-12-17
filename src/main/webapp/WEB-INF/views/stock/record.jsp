<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String ctxPath = request.getContextPath();
    if (session.getAttribute("user") == null) { response.sendRedirect(ctxPath + "/login"); return; }
%>
<html>
<head>
    <title>出入库记录</title>
    <link rel="stylesheet" href="<%= ctxPath %>/static/css/app.css">
    <script src="<%= ctxPath %>/static/js/jquery-3.6.0.min.js"></script>
</head>
<body>
<div class="topbar">
    <div class="brand">仓储进销存管理系统</div>
    <div class="user">欢迎，${sessionScope.user.name} <a href="<%= ctxPath %>/">返回首页</a></div>
</div>
<div class="container">
    <h2>出入库记录</h2>
    <div id="msg" class="msg"></div>

    <div class="toolbar">
        <a href="<%= ctxPath %>/stock/create" class="btn-add">新建出入库单</a>
        <button onclick="batchDelete()" class="btn-delete">批量删除</button>
        <div class="search-box">
            <input type="text" id="keyword" placeholder="商品名 / 编码" onkeyup="if(event.keyCode==13) search()">
            <select id="type">
                <option value="">全部类型</option>
                <option value="1">入库</option>
                <option value="2">出库</option>
            </select>
            <select id="supplierId">
                <option value="">全部供应商</option>
                <c:forEach items="${suppliers}" var="s">
                    <option value="${s.id}">${s.name}</option>
                </c:forEach>
            </select>
            <button onclick="search()" class="btn-search">筛选</button>
            <button onclick="resetSearch()" class="btn-plain">重置</button>
        </div>
    </div>

    <table>
        <thead>
        <tr>
            <th class="checkbox"><input type="checkbox" id="checkAll" onclick="toggleAll()"></th>
            <th>ID</th><th>类型</th><th>商品</th><th>供应商</th>
            <th>数量</th><th>单价</th><th>金额</th><th>经办人</th><th>时间</th><th>操作</th>
        </tr>
        </thead>
        <tbody id="dataBody"><tr><td colspan="11" class="empty">加载中...</td></tr></tbody>
    </table>

    <a href="<%= ctxPath %>/" class="back-link">← 返回首页</a>
</div>
<script>
    var ctxPath = '<%= ctxPath %>';
    $(function() { loadData(); });

    function params() {
        return {
            keyword: $('#keyword').val(),
            type: $('#type').val() || null,
            supplierId: $('#supplierId').val() || null
        };
    }
    function loadData() {
        $.get(ctxPath + '/stock/list/data', params(), function(res) {
            if (res.code === 0) renderTable(res.data);
            else showMsg('加载失败：' + res.msg, 'error');
        });
    }
    function search() { loadData(); }
    function resetSearch() { $('#keyword').val(''); $('#type').val(''); $('#supplierId').val(''); loadData(); }

    function renderTable(data) {
        if (!data || !data.length) { $('#dataBody').html('<tr><td colspan="11" class="empty">暂无记录</td></tr>'); return; }
        var html = '';
        $.each(data, function(i, r) {
            var badge = r.type === 1
                ? '<span class="badge badge-in">入库</span>'
                : '<span class="badge badge-out">出库</span>';
            html += '<tr>' +
                '<td><input type="checkbox" class="itemCheck" value="' + r.id + '"></td>' +
                '<td>' + r.id + '</td>' +
                '<td>' + badge + '</td>' +
                '<td>' + (r.productName || '-') + '<br><small style="color:#9ca3af">' + (r.skuNo || '') + '</small></td>' +
                '<td>' + (r.supplierName || '-') + '</td>' +
                '<td>' + r.quantity + '</td>' +
                '<td>¥' + Number(r.unitPrice).toFixed(2) + '</td>' +
                '<td>¥' + Number(r.amount).toFixed(2) + '</td>' +
                '<td>' + (r.operator || '-') + '</td>' +
                '<td>' + (r.createTime || '-') + '</td>' +
                '<td><button onclick="deleteOne(' + r.id + ')" class="btn-del">删除</button></td>' +
                '</tr>';
        });
        $('#dataBody').html(html);
    }

    function deleteOne(id) {
        if (!confirm('删除记录将同时冲销对应库存，确定继续吗？')) return;
        $.post(ctxPath + '/stock/delete/' + id, function(res) {
            if (res.code === 1) { showMsg('删除成功', 'success'); loadData(); }
            else showMsg('删除失败：' + res.msg, 'error');
        });
    }
    function batchDelete() {
        var ids = [];
        $('.itemCheck:checked').each(function() { ids.push($(this).val()); });
        if (!ids.length) { showMsg('请至少选择一条记录', 'error'); return; }
        if (!confirm('批量删除 ' + ids.length + ' 条记录将同时冲销对应库存，确定继续吗？')) return;
        $.post(ctxPath + '/stock/delete/batch', { ids: ids.join(',') }, function(res) {
            if (res.code === 1) { showMsg('批量删除成功', 'success'); loadData(); }
            else showMsg('批量删除失败：' + res.msg, 'error');
        });
    }
    function toggleAll() { $('.itemCheck').prop('checked', $('#checkAll').prop('checked')); }
    function showMsg(text, type) {
        $('#msg').text(text).removeClass('success error').addClass(type).show();
        setTimeout(function() { $('#msg').hide(); }, 3000);
    }
</script>
</body>
</html>