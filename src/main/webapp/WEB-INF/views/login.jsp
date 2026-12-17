<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctxPath = request.getContextPath();
    if (session.getAttribute("user") != null) {
        response.sendRedirect(ctxPath + "/");
        return;
    }
%>
<html>
<head>
    <title>登录 - 仓储进销存管理系统</title>
    <link rel="stylesheet" href="<%= ctxPath %>/static/css/app.css">
    <style>
        body { display: flex; align-items: center; justify-content: center; min-height: 100vh; background: #111; }
        .login-box { width: 380px; background: #fff; padding: 40px; border-radius: 8px; box-shadow: 0 10px 40px rgba(0,0,0,.35); }
        .login-box h2 { text-align: center; color: #111; margin: 0 0 6px 0; }
        .login-box .subtitle { text-align: center; color: #777; font-size: 13px; margin-bottom: 28px; }
        .login-box .form-group label { width: auto; display: block; margin-bottom: 6px; }
        .login-box .form-group input { width: 100%; }
        .login-box .btn { width: 100%; padding: 12px; font-size: 16px; }
        .hint { text-align: center; margin-top: 18px; font-size: 12px; color: #999; }
    </style>
    <script src="<%= ctxPath %>/static/js/jquery-3.6.0.min.js"></script>
</head>
<body>
<div class="login-box">
    <h2>仓储进销存管理系统</h2>
    <div class="subtitle">Warehouse Management System</div>

    <div id="msg" class="msg"></div>

    <form id="loginForm">
        <div class="form-group">
            <label>用户名</label>
            <input type="text" id="username" name="username" placeholder="请输入用户名" value="admin" required>
        </div>
        <div class="form-group">
            <label>密码</label>
            <input type="password" id="password" name="password" placeholder="请输入密码" value="admin123" required>
        </div>
        <button type="button" onclick="login()" class="btn btn-submit">登 录</button>
    </form>

    <div class="hint">演示账号：admin / admin123</div>
</div>

<script>
    var ctxPath = '<%= ctxPath %>';
    $(function() {
        $('#password').keyup(function(e) { if (e.keyCode === 13) login(); });
    });

    function login() {
        var username = $('#username').val().trim();
        var password = $('#password').val().trim();
        if (!username) { showMsg('请输入用户名', 'error'); return; }
        if (!password) { showMsg('请输入密码', 'error'); return; }

        $.post(ctxPath + '/user/login', { username: username, password: password }, function(res) {
            if (res.code === 1) {
                showMsg('登录成功，正在跳转...', 'success');
                window.location.href = ctxPath + '/';
            } else {
                showMsg('登录失败：' + res.msg, 'error');
            }
        }).fail(function() { showMsg('网络请求失败，请检查网络', 'error'); });
    }

    function showMsg(text, type) {
        $('#msg').text(text).removeClass('success error').addClass(type).show();
    }
</script>
</body>
</html>