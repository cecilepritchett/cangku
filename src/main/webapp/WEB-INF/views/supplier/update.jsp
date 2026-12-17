<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctxPath = request.getContextPath();
    if (session.getAttribute("user") == null) { response.sendRedirect(ctxPath + "/login"); return; }
%>
<html>
<head>
    <title>编辑供应商</title>
    <link rel="stylesheet" href="<%= ctxPath %>/static/css/app.css">
    <script src="<%= ctxPath %>/static/js/jquery-3.6.0.min.js"></script>
</head>
<body>
<div class="topbar">
    <div class="brand">仓储进销存管理系统</div>
    <div class="user">欢迎，${sessionScope.user.name} <a href="<%= ctxPath %>/supplier/list">返回供应商列表</a></div>
</div>
<div class="container narrow">
    <h2>编辑供应商</h2>
    <div id="msg" class="msg"></div>
    <form id="updateForm">
        <input type="hidden" id="id" name="id" value="${supplier.id}">
        <div class="form-group"><label><span class="required">*</span> 供应商编号</label><input type="text" id="supplierNo" name="supplierNo" value="${supplier.supplierNo}" required></div>
        <div class="form-group"><label><span class="required">*</span> 名称</label><input type="text" id="name" name="name" value="${supplier.name}" required></div>
        <div class="form-group"><label>联系人</label><input type="text" id="contact" name="contact" value="${supplier.contact}"></div>
        <div class="form-group"><label>电话</label><input type="text" id="phone" name="phone" value="${supplier.phone}"></div>
        <div class="form-group"><label>地址</label><input type="text" id="address" name="address" value="${supplier.address}"></div>
        <div class="form-group">
            <button type="button" onclick="submitForm()" class="btn btn-submit">更新</button>
            <button type="button" onclick="location.href='<%= ctxPath %>/supplier/list'" class="btn btn-back">返回</button>
        </div>
    </form>
</div>
<script>
    var ctxPath = '<%= ctxPath %>';
    function submitForm() {
        if (!$('#supplierNo').val().trim()) { showMsg('请输入供应商编号', 'error'); return; }
        if (!$('#name').val().trim()) { showMsg('请输入名称', 'error'); return; }
        $.post(ctxPath + '/supplier/update', $('#updateForm').serialize(), function(res) {
            if (res.code === 1) {
                showMsg('更新成功', 'success');
                setTimeout(function() { location.href = ctxPath + '/supplier/list'; }, 800);
            } else showMsg('更新失败：' + res.msg, 'error');
        });
    }
    function showMsg(text, type) { $('#msg').text(text).removeClass('success error').addClass(type).show(); }
</script>
</body>
</html>