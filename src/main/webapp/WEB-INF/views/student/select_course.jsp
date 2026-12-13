<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String ctxPath = request.getContextPath();
    if (session.getAttribute("student") == null) {
        response.sendRedirect(ctxPath + "/login");
        return;
    }
%>
<html>
<head>
    <title>选课</title>
    <style>
        body { font-family: "Microsoft YaHei", sans-serif; padding: 20px; background: #f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; background: #fff; padding: 20px; border-radius: 8px; }
        h2 { margin: 0 0 20px 0; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th { background: #f0f0f0; padding: 12px; text-align: left; border-bottom: 2px solid #ddd; }
        td { padding: 10px 12px; border-bottom: 1px solid #eee; }
        tr:hover { background: #f9f9f9; }
        .empty { text-align: center; color: #999; padding: 40px 0; }
        .btn-select { background: #4CAF50; color: #fff; border: none; padding: 5px 15px; border-radius: 4px; cursor: pointer; }
        .btn-select:hover { background: #45a049; }
        .btn-select:disabled { background: #ccc; cursor: not-allowed; }
        .btn-back { background: #999; color: #fff; border: none; padding: 8px 20px; border-radius: 4px; cursor: pointer; text-decoration: none; display: inline-block; }
        .btn-back:hover { background: #777; }
        .selected-badge { background: #e8f5e9; color: #4CAF50; padding: 2px 10px; border-radius: 12px; font-size: 12px; }
        .msg { padding: 10px; margin-bottom: 15px; border-radius: 4px; display: none; }
        .msg.success { background: #d4edda; color: #155724; display: block; }
        .msg.error { background: #f8d7da; color: #721c24; display: block; }
    </style>
    <script src="<%= ctxPath %>/static/js/jquery-3.6.0.min.js"></script>
</head>
<body>
<div class="container">
    <h2>📖 可选课程</h2>
    <div id="msg" class="msg"></div>
    <table>
        <thead>
        <tr>
            <th>课程编号</th>
            <th>课程名称</th>
            <th>学分</th>
            <th>授课教师</th>
            <th>容量</th>
            <th>已选人数</th>
            <th>操作</th>
        </tr>
        </thead>
        <tbody>
        <c:forEach items="${courses}" var="c">
            <tr>
                <td>${c.courseNo}</td>
                <td>${c.name}</td>
                <td>${c.credit}</td>
                <td>${c.teacherName}</td>
                <td>${c.capacity}</td>
                <td id="count_${c.id}">加载中...</td>
                <td>
                    <button class="btn-select" id="btn_${c.id}" onclick="selectCourse(${c.id})">选课</button>
                </td>
            </tr>
        </c:forEach>
        <c:if test="${empty courses}">
            <tr><td colspan="7" class="empty">暂无课程可选</td></tr>
        </c:if>
        </tbody>
    </table>
    <div style="margin-top: 15px;">
        <a href="<%= ctxPath %>/student/course/list" class="btn-back">← 返回我的选课</a>
    </div>
</div>
<script>
    var ctxPath = '<%= ctxPath %>';
    var selectedCourses = [];

    $(function() {
        // 获取已选课程
        $.get(ctxPath + '/student/course/selected', function(res) {
            if (res.code === 0) {
                selectedCourses = res.data;
                $.each(selectedCourses, function(i, id) {
                    $('#btn_' + id).prop('disabled', true).text('已选');
                });
            }
        });
        // 获取各课程已选人数
        <c:forEach items="${courses}" var="c">
        $.get(ctxPath + '/course/select/count/' + ${c.id}, function(res) {
            $('#count_${c.id}').text(res.count || 0);
        });
        </c:forEach>
    });

    function selectCourse(courseId) {
        if (!confirm('确定要选择该课程吗？')) return;
        $.post(ctxPath + '/student/course/add', {courseId: courseId}, function(res) {
            if (res.code === 1) {
                showMsg('选课成功！', 'success');
                $('#btn_' + courseId).prop('disabled', true).text('已选');
                var count = parseInt($('#count_' + courseId).text()) || 0;
                $('#count_' + courseId).text(count + 1);
            } else {
                showMsg('选课失败：' + res.msg, 'error');
            }
        });
    }

    function showMsg(text, type) {
        var $msg = $('#msg');
        $msg.text(text).removeClass('success error').addClass(type).show();
        setTimeout(function() { $msg.hide(); }, 3000);
    }
</script>
</body>
</html>