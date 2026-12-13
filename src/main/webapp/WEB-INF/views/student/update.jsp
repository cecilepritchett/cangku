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
    <title>编辑学生</title>
    <style>
        body { font-family: "Microsoft YaHei", sans-serif; padding: 20px; background: #f5f5f5; }
        .container { max-width: 600px; margin: 0 auto; background: #fff; padding: 30px; border-radius: 8px; }
        h2 { margin: 0 0 20px 0; }
        .form-group { margin-bottom: 15px; }
        .form-group label { display: inline-block; width: 80px; font-weight: bold; }
        .form-group input, .form-group select { padding: 8px 12px; border: 1px solid #ddd; border-radius: 4px; width: 300px; }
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
    <h2>✏️ 编辑学生</h2>
    <div id="msg" class="msg"></div>
    <form id="updateForm">
        <input type="hidden" id="id" name="id" value="${student.id}">
        <div class="form-group">
            <label><span class="required">*</span> 学号：</label>
            <input type="text" id="studentNo" name="studentNo" value="${student.studentNo}" required>
        </div>
        <div class="form-group">
            <label><span class="required">*</span> 姓名：</label>
            <input type="text" id="name" name="name" value="${student.name}" required>
        </div>
        <div class="form-group">
            <label>性别：</label>
            <select id="gender" name="gender">
                <option value="男" ${student.gender == '男' ? 'selected' : ''}>男</option>
                <option value="女" ${student.gender == '女' ? 'selected' : ''}>女</option>
            </select>
        </div>
        <div class="form-group">
            <label>专业：</label>
            <input type="text" id="major" name="major" value="${student.major}">
        </div>
        <div class="form-group">
            <label>手机：</label>
            <input type="text" id="phone" name="phone" value="${student.phone}">
        </div>
        <div class="form-group">
            <label>邮箱：</label>
            <input type="email" id="email" name="email" value="${student.email}">
        </div>
        <div class="form-group">
            <button type="button" onclick="submitForm()" class="btn btn-submit">更新</button>
            <button type="button" onclick="location.href='<%= ctxPath %>/student/list'" class="btn btn-back">返回</button>
        </div>
    </form>
</div>

<script>
    var ctxPath = '<%= ctxPath %>';

    function submitForm() {
        var studentNo = $('#studentNo').val().trim();
        var name = $('#name').val().trim();
        if (!studentNo) { showMsg('请输入学号', 'error'); return; }
        if (!name) { showMsg('请输入姓名', 'error'); return; }

        $.post(ctxPath + '/student/update', $('#updateForm').serialize(), function(res) {
            if (res.code === 1) {
                showMsg('更新成功', 'success');
                setTimeout(function() {
                    location.href = ctxPath + '/student/list';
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