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
    <title>学生信息管理系统</title>
    <style>
        body { font-family: "Microsoft YaHei", sans-serif; text-align: center; padding-top: 80px; background: #f5f5f5; margin: 0; }
        h1 { color: #333; }
        .user-info { position: absolute; top: 20px; right: 30px; font-size: 14px; color: #666; }
        .user-info a { color: #f44336; text-decoration: none; margin-left: 10px; cursor: pointer; }
        .user-info a:hover { text-decoration: underline; }
        .menu { margin-top: 40px; }
        .menu a { display: inline-block; margin: 0 20px; padding: 15px 40px; background: #4CAF50; color: #fff; text-decoration: none; border-radius: 5px; font-size: 18px; }
        .menu a:hover { background: #45a049; }
        .menu a.course { background: #2196F3; }
        .menu a.course:hover { background: #1976D2; }
        .welcome { font-size: 18px; color: #555; margin-top: 30px; }
    </style>
    <script src="<%= ctxPath %>/static/js/jquery-3.6.0.min.js"></script>
</head>
<body>

<div class="user-info">
    欢迎，${sessionScope.student.name}（${sessionScope.student.studentNo}）
    <a onclick="logout()">退出登录</a>
</div>

<h1>📚 学生信息管理系统</h1>
<p style="color: #888; margin-top: 10px;">基于 SSM 框架构建</p>

<div class="menu">
    <a href="<%= ctxPath %>/student/list">👨‍🎓 学生管理</a>
    <a href="<%= ctxPath %>/course/list" class="course">📖 课程管理</a>
    <a href="<%= ctxPath %>/student/course/list" style="background:#FF9800;">📚 我的选课</a>
</div>

<div class="welcome">${sessionScope.student.name}，欢迎使用本系统！</div>

<script>
    var ctxPath = '<%= ctxPath %>';

    function logout() {
        if (!confirm('确定要退出登录吗？')) return;
        $.post(ctxPath + '/user/logout', function(res) {
            if (res.code === 1) {
                window.location.href = ctxPath + '/login';
            }
        });
    }
</script>
</body>
</html>