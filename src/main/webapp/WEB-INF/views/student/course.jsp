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
    <title>我的选课</title>
    <style>
        body { font-family: "Microsoft YaHei", sans-serif; padding: 20px; background: #f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; background: #fff; padding: 20px; border-radius: 8px; }
        h2 { margin: 0 0 20px 0; }
        .toolbar { margin-bottom: 15px; }
        .toolbar a, .toolbar button { padding: 8px 20px; border: none; border-radius: 4px; cursor: pointer; font-size: 14px; text-decoration: none; display: inline-block; }
        .btn-add { background: #4CAF50; color: #fff; }
        .btn-add:hover { background: #45a049; }
        .btn-delete { background: #f44336; color: #fff; }
        .btn-delete:hover { background: #d32f2f; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th { background: #f0f0f0; padding: 12px; text-align: left; border-bottom: 2px solid #ddd; }
        td { padding: 10px 12px; border-bottom: 1px solid #eee; }
        tr:hover { background: #f9f9f9; }
        .checkbox { width: 20px; }
        .empty { text-align: center; color: #999; padding: 40px 0; }
        .msg { padding: 10px; margin-bottom: 15px; border-radius: 4px; display: none; }
        .msg.success { background: #d4edda; color: #155724; display: block; }
        .msg.error { background: #f8d7da; color: #721c24; display: block; }
        .score { font-weight: bold; color: #FF9800; }
        .back-link { display: inline-block; margin-top: 15px; color: #666; text-decoration: none; }
        .back-link:hover { text-decoration: underline; }
    </style>
    <script src="<%= ctxPath %>/static/js/jquery-3.6.0.min.js"></script>
</head>
<body>
<div class="container">
    <h2>📚 我的选课</h2>
    <div id="msg" class="msg"></div>
    <div class="toolbar">
        <a href="<%= ctxPath %>/student/course/select" class="btn-add">➕ 选课</a>
        <button onclick="batchDelete()" class="btn-delete">🗑️ 退选</button>
    </div>
    <table>
        <thead>
        <tr>
            <th class="checkbox"><input type="checkbox" id="checkAll" onclick="toggleAll()"></th>
            <th>课程编号</th>
            <th>课程名称</th>
            <th>学分</th>
            <th>授课教师</th>
            <th>成绩</th>
            <th>选课时间</th>
        </tr>
        </thead>
        <tbody id="dataBody">
        <tr><td colspan="7" class="empty">加载中...</td></tr>
        </tbody>
    </table>
    <a href="<%= ctxPath %>/" class="back-link">← 返回首页</a>
</div>
<script>
    var ctxPath = '<%= ctxPath %>';
    $(function() { loadData(); });
    function loadData() {
        $.get(ctxPath + '/student/course/list/data', function(res) {
            if (res.code === 0) renderTable(res.data);
            else showMsg('加载失败', 'error');
        });
    }
    function renderTable(data) {
        if (!data || data.length === 0) {
            $('#dataBody').html('<tr><td colspan="7" class="empty">暂无选课记录</td></tr>');
            return;
        }
        var html = '';
        $.each(data, function(i, c) {
            html += '<tr>';
            html += '<td><input type="checkbox" class="itemCheck" value="' + c.id + '"></td>';
            html += '<td>' + c.courseNo + '</td>';
            html += '<td>' + c.courseName + '</td>';
            html += '<td>' + (c.credit || '-') + '</td>';
            html += '<td>' + (c.teacherName || '-') + '</td>';
            html += '<td class="score">' + (c.score ? c.score : '未评分') + '</td>';
            html += '<td>' + (c.createTime || '-') + '</td>';
            html += '</tr>';
        });
        $('#dataBody').html(html);
    }
    function batchDelete() {
        var ids = [];
        $('.itemCheck:checked').each(function() { ids.push($(this).val()); });
        if (ids.length === 0) { showMsg('请至少选择一条记录', 'error'); return; }
        if (!confirm('确定要退选选中的课程吗？')) return;
        $.post(ctxPath + '/student/course/delete/batch', {ids: ids.join(',')}, function(res) {
            if (res.code === 1) { showMsg('退选成功', 'success'); loadData(); }
            else showMsg('退选失败：' + res.msg, 'error');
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