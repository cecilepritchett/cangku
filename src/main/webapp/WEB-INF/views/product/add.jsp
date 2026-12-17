<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctxPath = request.getContextPath();
    if (session.getAttribute("user") == null) { response.sendRedirect(ctxPath + "/login"); return; }
%>
<html>
<head>
    <title>添加商品</title>
    <link rel="stylesheet" href="<%= ctxPath %>/static/css/app.css">
    <script src="<%= ctxPath %>/static/js/jquery-3.6.0.min.js"></script>
</head>
<body>
<div class="topbar">
    <div class="brand">仓储进销存管理系统</div>
    <div class="user">欢迎，${sessionScope.user.name} <a href="<%= ctxPath %>/product/list">返回商品列表</a></div>
</div>
<div class="container narrow">
    <h2>添加商品</h2>
    <div id="msg" class="msg"></div>
    <form id="addForm">
        <div class="form-group"><label><span class="required">*</span> 商品编码</label><input type="text" id="skuNo" name="skuNo" placeholder="如 SKU0013" required></div>
        <div class="form-group"><label><span class="required">*</span> 商品名称</label><input type="text" id="name" name="name" required></div>
        <div class="form-group"><label>规格</label><input type="text" id="spec" name="spec" placeholder="如 i5/16G/512G"></div>
        <div class="form-group"><label>分类</label><input type="text" id="category" name="category" placeholder="如 数码配件"></div>
        <div class="form-group"><label>单位</label><input type="text" id="unit" name="unit" value="个"></div>
        <div class="form-group"><label>单价</label><input type="number" id="price" name="price" step="0.01" min="0" value="0"></div>
        <div class="form-group"><label>初始库存</label><input type="number" id="stock" name="stock" min="0" value="0"></div>
        <div class="form-group"><label>预警阈值</label><input type="number" id="minStock" name="minStock" min="0" value="10"><span class="tip">库存低于该值时标红预警</span></div>
        <div class="form-group">
            <button type="button" onclick="submitForm()" class="btn btn-submit">提交</button>
            <button type="button" onclick="location.href='<%= ctxPath %>/product/list'" class="btn btn-back">返回</button>
        </div>
    </form>
</div>
<script>
    var ctxPath = '<%= ctxPath %>';
    function submitForm() {
        if (!$('#skuNo').val().trim()) { showMsg('请输入商品编码', 'error'); return; }
        if (!$('#name').val().trim()) { showMsg('请输入商品名称', 'error'); return; }
        $.post(ctxPath + '/product/add', $('#addForm').serialize(), function(res) {
            if (res.code === 1) {
                showMsg('添加成功', 'success');
                setTimeout(function() { location.href = ctxPath + '/product/list'; }, 800);
            } else showMsg('添加失败：' + res.msg, 'error');
        });
    }
    function showMsg(text, type) { $('#msg').text(text).removeClass('success error').addClass(type).show(); }
</script>
</body>
</html>