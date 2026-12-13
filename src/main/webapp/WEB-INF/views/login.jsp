<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctxPath = request.getContextPath();
    // 如果已经登录，直接跳转到首页
    if (session.getAttribute("student") != null) {
        response.sendRedirect(ctxPath + "/");
        return;
    }
%>
<html>
<head>
    <title>登录 - 学生信息管理系统</title>
    <style>
        body { font-family: "Microsoft YaHei", sans-serif; background: #f0f2f5; margin: 0; padding: 0; }
        .login-box { width: 360px; margin: 100px auto; background: #fff; padding: 40px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .login-box h2 { text-align: center; color: #333; margin: 0 0 10px 0; }
        .login-box .subtitle { text-align: center; color: #888; font-size: 14px; margin-bottom: 30px; }
        .form-group { margin-bottom: 20px; }
        .form-group label { display: block; font-weight: bold; color: #555; margin-bottom: 5px; }
        .form-group input { width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 4px; box-sizing: border-box; font-size: 14px; }
        .form-group input:focus { border-color: #4CAF50; outline: none; }
        .btn { width: 100%; padding: 12px; border: none; border-radius: 4px; cursor: pointer; font-size: 16px; color: #fff; background: #4CAF50; }
        .btn:hover { background: #45a049; }
        .msg { padding: 10px; margin-bottom: 15px; border-radius: 4px; text-align: center; display: none; }
        .msg.error { background: #f8d7da; color: #721c24; display: block; }
        .msg.success { background: #d4edda; color: #155724; display: block; }
        .hint { text-align: center; margin-top: 20px; font-size: 13px; color: #999; }
    </style>
    <script src="<%= ctxPath %>/static/js/jquery-3.6.0.min.js"></script>
</head>
<body>
<div class="login-box">
    <h2>📚 学生信息管理系统</h2>
    <div class="subtitle">请使用学号登录</div>

    <div id="msg" class="msg"></div>

    <form id="loginForm">
        <div class="form-group">
            <label>学号</label>
            <input type="text" id="studentNo" name="studentNo" placeholder="请输入学号" value="2024001" required>
        </div>
        <div class="form-group">
            <label>密码</label>
            <input type="password" id="password" name="password" placeholder="请输入密码（默认学号）" value="2024001" required>
        </div>
        <button type="button" onclick="login()" class="btn">登 录</button>
    </form>

    <div class="hint">💡 默认账号：2024001 / 2024001</div>
</div>

<script>
    var ctxPath = '<%= ctxPath %>';

    $(function() {
        $('#password').keyup(function(e) {
            if (e.keyCode === 13) login();
        });
    });

    function login() {
        var studentNo = $('#studentNo').val().trim();
        var password = $('#password').val().trim();

        if (!studentNo) { showMsg('请输入学号', 'error'); return; }
        if (!password) { showMsg('请输入密码', 'error'); return; }

        $.post(ctxPath + '/user/login', {
            studentNo: studentNo,
            password: password
        }, function(res) {
            if (res.code === 1) {
                showMsg('登录成功，正在跳转...', 'success');
                // 直接跳转到首页
                window.location.href = ctxPath + '/';
            } else {
                showMsg('登录失败：' + res.msg, 'error');
            }
        }).fail(function() {
            showMsg('网络请求失败，请检查网络', 'error');
        });
    }

    function showMsg(text, type) {
        var $msg = $('#msg');
        $msg.text(text).removeClass('success error').addClass(type).show();
    }
</script>
</body>
</html>