<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctxPath = request.getContextPath();
    if (session.getAttribute("user") == null) { response.sendRedirect(ctxPath + "/login"); return; }
%>
<html>
<head>
    <title>供应商管理</title>
    <link rel="stylesheet" href="<%= ctxPath %>/static/css/app.css">
    <script src="<%= ctxPath %>/static/js/jquery-3.6.0.min.js"></script>
</head>
<body>
<div class="topbar">
    <div class="brand">仓储进销存管理系统</div>
    <div class="user">欢迎，${sessionScope.user.name} <a href="<%= ctxPath %>/">返回首页</a></div>
</div>
<div class="container">
    <h2>供应商管理</h2>
    <div id="msg" class="msg"></div>

    <div class="toolbar">
        <a href="<%= ctxPath %>/supplier/add" class="btn-add">添加供应商</a>
        <button onclick="batchDelete()" class="btn-delete">批量删除</button>
        <div class="search-box">
            <input type="text" id="keyword" placeholder="名称 / 编号 / 联系人" onkeyup="if(event.keyCode==13) search()">
            <button onclick="search()" class="btn-search">搜索</button>
            <button onclick="resetSearch()" class="btn-plain">重置</button>
        </div>
    </div>

    <table>
        <thead>
        <tr>
            <th class="checkbox"><input type="checkbox" id="checkAll" onclick="toggleAll()"></th>
            <th>ID</th><th>编号</th><th>名称</th><th>联系人</th><th>电话</th><th>地址</th><th>操作</th>
        </tr>
        </thead>
        <tbody id="dataBody"><tr><td colspan="8" class="empty">加载中...</td></tr></tbody>
    </table>

    <a href="<%= ctxPath %>/" class="back-link">← 返回首页</a>
</div>
<script>
    var ctxPath = '<%= ctxPath %>';
    $(function() { loadData(); });

    function loadData() {
        $.get(ctxPath + '/supplier/all', function(res) {
            if (res.code === 0) renderTable(res.data);
            else showMsg('加载失败：' + res.msg, 'error');
        });
    }
    function renderTable(data) {
        if (!data || !data.length) { $('#dataBody').html('<tr><td colspan="8" class="empty">暂无数据</td></tr>'); return; }
        var html = '';
        $.each(data, function(i, s) {
            html += '<tr>' +
                '<td><input type="checkbox" class="itemCheck" value="' + s.id + '"></td>' +
                '<td>' + s.id + '</td>' +
                '<td>' + s.supplierNo + '</td>' +
                '<td>' + s.name + '</td>' +
                '<td>' + (s.contact || '-') + '</td>' +
                '<td>' + (s.phone || '-') + '</td>' +
                '<td>' + (s.address || '-') + '</td>' +
                '<td><a href="' + ctxPath + '/supplier/update/' + s.id + '" class="btn-edit">编辑</a> ' +
                '<button onclick="deleteOne(' + s.id + ')" class="btn-del">删除</button></td>' +
                '</tr>';
        });
        $('#dataBody').html(html);
    }
    function search() {
        $.get(ctxPath + '/supplier/search', { keyword: $('#keyword').val() }, function(res) {
            if (res.code === 0) renderTable(res.data);
            else showMsg('搜索失败：' + res.msg, 'error');
        });
    }
    function resetSearch() { $('#keyword').val(''); loadData(); }
    function deleteOne(id) {
        if (!confirm('确定要删除该供应商吗？')) return;
        $.post(ctxPath + '/supplier/delete/' + id, function(res) {
            if (res.code === 1) { showMsg('删除成功', 'success'); loadData(); }
            else showMsg('删除失败：' + res.msg, 'error');
        });
    }
    function batchDelete() {
        var ids = [];
        $('.itemCheck:checked').each(function() { ids.push($(this).val()); });
        if (!ids.length) { showMsg('请至少选择一条记录', 'error'); return; }
        if (!confirm('确定要删除选中的 ' + ids.length + ' 条记录吗？')) return;
        $.post(ctxPath + '/supplier/delete/batch', { ids: ids.join(',') }, function(res) {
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