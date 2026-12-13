<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctxPath = request.getContextPath();
    if (session.getAttribute("student") == null) {
        response.sendRedirect(ctxPath + "/login");
        return;
    }
%>
<html>
<head>
    <title>课程管理</title>
    <style>
        body { font-family: "Microsoft YaHei", sans-serif; padding: 20px; background: #f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; background: #fff; padding: 20px; border-radius: 8px; }
        h2 { margin: 0 0 20px 0; }
        .toolbar { margin-bottom: 15px; }
        .toolbar a, .toolbar button { padding: 8px 20px; border: none; border-radius: 4px; cursor: pointer; font-size: 14px; text-decoration: none; display: inline-block; }
        .btn-add { background: #2196F3; color: #fff; }
        .btn-add:hover { background: #1976D2; }
        .btn-delete { background: #f44336; color: #fff; }
        .btn-delete:hover { background: #d32f2f; }
        .btn-search { background: #4CAF50; color: #fff; }
        .btn-search:hover { background: #45a049; }
        .btn-edit { background: #FF9800; color: #fff; padding: 4px 12px; font-size: 12px; border: none; border-radius: 4px; cursor: pointer; text-decoration: none; display: inline-block; }
        .btn-edit:hover { background: #F57C00; }
        .btn-del { background: #f44336; color: #fff; padding: 4px 12px; font-size: 12px; border: none; border-radius: 4px; cursor: pointer; }
        .btn-del:hover { background: #d32f2f; }
        .search-box { display: inline-block; margin-left: 10px; }
        .search-box input { padding: 7px 12px; border: 1px solid #ddd; border-radius: 4px; width: 200px; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th { background: #f0f0f0; padding: 12px; text-align: left; border-bottom: 2px solid #ddd; }
        td { padding: 10px 12px; border-bottom: 1px solid #eee; }
        tr:hover { background: #f9f9f9; }
        .checkbox { width: 20px; }
        .empty { text-align: center; color: #999; padding: 40px 0; }
        .msg { padding: 10px; margin-bottom: 15px; border-radius: 4px; display: none; }
        .msg.success { background: #d4edda; color: #155724; display: block; }
        .msg.error { background: #f8d7da; color: #721c24; display: block; }
        .back-link { display: inline-block; margin-top: 15px; color: #666; text-decoration: none; }
        .back-link:hover { text-decoration: underline; }
    </style>
    <script src="<%= ctxPath %>/static/js/jquery-3.6.0.min.js"></script>
</head>
<body>
<div class="container">
    <h2>📖 课程管理</h2>

    <div id="msg" class="msg"></div>

    <div class="toolbar">
        <a href="<%= ctxPath %>/course/add" class="btn-add">➕ 添加课程</a>
        <button onclick="batchDelete()" class="btn-delete">🗑️ 批量删除</button>
        <div class="search-box">
            <input type="text" id="keyword" placeholder="输入课程名或教师搜索" onkeyup="if(event.keyCode==13) search()">
            <button onclick="search()" class="btn-search">搜索</button>
            <button onclick="resetSearch()" style="padding:7px 15px;border:1px solid #ddd;border-radius:4px;background:#fff;cursor:pointer;">重置</button>
        </div>
    </div>

    <table>
        <thead>
        <tr>
            <th class="checkbox"><input type="checkbox" id="checkAll" onclick="toggleAll()"></th>
            <th>ID</th>
            <th>课程编号</th>
            <th>课程名称</th>
            <th>学分</th>
            <th>授课教师</th>
            <th>容量</th>
            <th>操作</th>
        </tr>
        </thead>
        <tbody id="dataBody">
        <tr><td colspan="8" class="empty">加载中...</td></tr>
        </tbody>
    </table>

    <a href="<%= ctxPath %>/" class="back-link">← 返回首页</a>
</div>

<script>
    var ctxPath = '<%= ctxPath %>';

    $(function() { loadData(); });

    function loadData() {
        $.get(ctxPath + '/course/all', function(res) {
            if (res.code === 0) renderTable(res.data);
            else showMsg('加载失败：' + res.msg, 'error');
        });
    }

    function renderTable(data) {
        if (!data || data.length === 0) {
            $('#dataBody').html('<tr><td colspan="8" class="empty">暂无数据</td></tr>');
            return;
        }
        var html = '';
        $.each(data, function(i, c) {
            html += '<tr>';
            html += '<td><input type="checkbox" class="itemCheck" value="' + c.id + '"></td>';
            html += '<td>' + c.id + '</td>';
            html += '<td>' + c.courseNo + '</td>';
            html += '<td>' + c.name + '</td>';
            html += '<td>' + (c.credit || '-') + '</td>';
            html += '<td>' + (c.teacherName || '-') + '</td>';
            html += '<td>' + (c.capacity || '-') + '</td>';
            html += '<td>';
            html += '<a href="' + ctxPath + '/course/update/' + c.id + '" class="btn-edit">编辑</a> ';
            html += '<button onclick="deleteOne(' + c.id + ')" class="btn-del">删除</button>';
            html += '</td>';
            html += '</tr>';
        });
        $('#dataBody').html(html);
    }

    function search() {
        var keyword = $('#keyword').val();
        $.get(ctxPath + '/course/search', {keyword: keyword}, function(res) {
            if (res.code === 0) renderTable(res.data);
            else showMsg('搜索失败：' + res.msg, 'error');
        });
    }

    function resetSearch() {
        $('#keyword').val('');
        loadData();
    }

    function deleteOne(id) {
        if (!confirm('确定要删除该课程吗？')) return;
        $.post(ctxPath + '/course/delete/' + id, function(res) {
            if (res.code === 1) { showMsg('删除成功', 'success'); loadData(); }
            else showMsg('删除失败：' + res.msg, 'error');
        });
    }

    function batchDelete() {
        var ids = [];
        $('.itemCheck:checked').each(function() { ids.push($(this).val()); });
        if (ids.length === 0) { showMsg('请至少选择一条记录', 'error'); return; }
        if (!confirm('确定要删除选中的 ' + ids.length + ' 条记录吗？')) return;
        $.post(ctxPath + '/course/delete/batch', {ids: ids.join(',')}, function(res) {
            if (res.code === 1) { showMsg('批量删除成功', 'success'); loadData(); }
            else showMsg('批量删除失败：' + res.msg, 'error');
        });
    }

    function toggleAll() {
        var checked = $('#checkAll').prop('checked');
        $('.itemCheck').prop('checked', checked);
    }

    function showMsg(text, type) {
        var $msg = $('#msg');
        $msg.text(text).removeClass('success error').addClass(type).show();
        setTimeout(function() { $msg.hide(); }, 3000);
    }
</script>
</body>
</html>