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
    <title>编辑课程</title>
    <style>
        body { font-family: "Microsoft YaHei", sans-serif; padding: 20px; background: #f5f5f5; }
        .container { max-width: 600px; margin: 0 auto; background: #fff; padding: 30px; border-radius: 8px; }
        h2 { margin: 0 0 20px 0; }
        .form-group { margin-bottom: 15px; }
        .form-group label { display: inline-block; width: 80px; font-weight: bold; }
        .form-group input { padding: 8px 12px; border: 1px solid #ddd; border-radius: 4px; width: 300px; }
        .form-group .required { color: red; }
        .btn { padding: 10px 30px; border: none; border-radius: 4px; cursor: pointer; font-size: 16px; }
        .btn-submit { background: #FF9800; color: #fff; }
        .btn-submit:hover { background: #F57C00; }
        .btn-back { background: #999; color: #fff; margin-left: 10px; }
        .btn-back:hover { background: #777; }
        .msg { padding: 10px; margin-bottom: 15px; border-radius: 4px; display: none; }
        .msg.success { background: #d4edda; color: #155724; display: block; }
        .msg.error { background: #f8d7da; color: #721c24; display: block; }
    </style>
    <script src="<%= ctxPath %>/static/js/jquery-3.6.0.min.js"></script>
</head>
<body>
<div class="container">
    <h2>✏️ 编辑课程</h2>
    <div id="msg" class="msg"></div>
    <form id="updateForm">
        <input type="hidden" id="id" name="id" value="${course.id}">
        <div class="form-group">
            <label><span class="required">*</span> 课程编号：</label>
            <input type="text" id="courseNo" name="courseNo" value="${course.courseNo}" required>
        </div>
        <div class="form-group">
            <label><span class="required">*</span> 课程名称：</label>
            <input type="text" id="name" name="name" value="${course.name}" required>
        </div>
        <div class="form-group">
            <label>学分：</label>
            <input type="number" id="credit" name="credit" step="0.5" value="${course.credit}">
        </div>
        <div class="form-group">
            <label>授课教师：</label>
            <input type="text" id="teacherName" name="teacherName" value="${course.teacherName}">
        </div>
        <div class="form-group">
            <label>容量：</label>
            <input type="number" id="capacity" name="capacity" value="${course.capacity}">
        </div>
        <div class="form-group">
            <button type="button" onclick="submitForm()" class="btn btn-submit">更新</button>
            <button type="button" onclick="location.href='<%= ctxPath %>/course/list'" class="btn btn-back">返回</button>
        </div>
    </form>
</div>

<script>
    var ctxPath = '<%= ctxPath %>';

    function submitForm() {
        var courseNo = $('#courseNo').val().trim();
        var name = $('#name').val().trim();
        if (!courseNo) { showMsg('请输入课程编号', 'error'); return; }
        if (!name) { showMsg('请输入课程名称', 'error'); return; }

        $.post(ctxPath + '/course/update', $('#updateForm').serialize(), function(res) {
            if (res.code === 1) {
                showMsg('更新成功', 'success');
                setTimeout(function() {
                    location.href = ctxPath + '/course/list';
                }, 1000);
            } else {
                showMsg('更新失败：' + res.msg, 'error');
            }
        });
    }

    function showMsg(text, type) {
        var $msg = $('#msg');
        $msg.text(text).removeClass('success error').addClass(type).show();
    }
</script>
</body>
</html>