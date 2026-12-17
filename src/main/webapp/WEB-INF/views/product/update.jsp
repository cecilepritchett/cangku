<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctxPath = request.getContextPath();
    if (session.getAttribute("user") == null) { response.sendRedirect(ctxPath + "/login"); return; }
%>
<html>
<head>
    <title>编辑商品</title>
    <link rel="stylesheet" href="<%= ctxPath %>/static/css/app.css">
    <script src="<%= ctxPath %>/static/js/jquery-3.6.0.min.js"></script>
</head>
<body>
<div class="topbar">
    <div class="brand">仓储进销存管理系统</div>
    <div class="user">欢迎，${sessionScope.user.name} <a href="<%= ctxPath %>/product/list">返回商品列表</a></div>
</div>
<div class="container narrow">
    <h2>编辑商品</h2>
    <div id="msg" class="msg"></div>
    <form id="updateForm">
        <input type="hidden" id="id" name="id" value="${product.id}">
        <div class="form-group"><label><span class="required">*</span> 商品编码</label><input type="text" id="skuNo" name="skuNo" value="${product.skuNo}" required></div>
        <div class="form-group"><label><span class="required">*</span> 商品名称</label><input type="text" id="name" name="name" value="${product.name}" required></div>
        <div class="form-group"><label>规格</label><input type="text" id="spec" name="spec" value="${product.spec}"></div>
        <div class="form-group"><label>分类</label><input type="text" id="category" name="category" value="${product.category}"></div>
        <div class="form-group"><label>单位</label><input type="text" id="unit" name="unit" value="${product.unit}"></div>
        <div class="form-group"><label>单价</label><input type="number" id="price" name="price" step="0.01" min="0" value="${product.price}"></div>
        <div class="form-group"><label>当前库存</label><input type="text" value="${product.stock}" disabled><span class="tip">库存通过出入库单调整，不在此直接修改</span></div>
        <div class="form-group"><label>预警阈值</label><input type="number" id="minStock" name="minStock" min="0" value="${product.minStock}"></div>
        <div class="form-group">
            <button type="button" onclick="submitForm()" class="btn btn-submit">更新</button>
            <button type="button" onclick="location.href='<%= ctxPath %>/product/list'" class="btn btn-back">返回</button>
        </div>
    </form>
</div>
<script>
    var ctxPath = '<%= ctxPath %>';
    function submitForm() {
        if (!$('#skuNo').val().trim()) { showMsg('请输入商品编码', 'error'); return; }
        if (!$('#name').val().trim()) { showMsg('请输入商品名称', 'error'); return; }
        $.post(ctxPath + '/product/update', $('#updateForm').serialize(), function(res) {
            if (res.code === 1) {
                showMsg('更新成功', 'success');
                setTimeout(function() { location.href = ctxPath + '/product/list'; }, 800);
            } else showMsg('更新失败：' + res.msg, 'error');
        });
    }
    function showMsg(text, type) { $('#msg').text(text).removeClass('success error').addClass(type).show(); }
</script>
</body>
</html>