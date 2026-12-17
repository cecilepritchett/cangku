<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String ctxPath = request.getContextPath();
    if (session.getAttribute("user") == null) { response.sendRedirect(ctxPath + "/login"); return; }
%>
<html>
<head>
    <title>新建出入库单</title>
    <link rel="stylesheet" href="<%= ctxPath %>/static/css/app.css">
    <script src="<%= ctxPath %>/static/js/jquery-3.6.0.min.js"></script>
</head>
<body>
<div class="topbar">
    <div class="brand">仓储进销存管理系统</div>
    <div class="user">欢迎，${sessionScope.user.name} <a href="<%= ctxPath %>/stock/list">返回记录列表</a></div>
</div>
<div class="container narrow">
    <h2>新建出入库单</h2>
    <div id="msg" class="msg"></div>
    <form id="stockForm">
        <div class="form-group">
            <label><span class="required">*</span> 类型</label>
            <label style="width:auto;font-weight:400;margin-right:16px;"><input type="radio" name="type" value="1" checked style="width:auto;"> 入库</label>
            <label style="width:auto;font-weight:400;"><input type="radio" name="type" value="2" style="width:auto;"> 出库</label>
        </div>
        <div class="form-group">
            <label><span class="required">*</span> 商品</label>
            <select id="productId" name="productId" required>
                <option value="">请选择商品</option>
                <c:forEach items="${products}" var="p">
                    <option value="${p.id}" data-price="${p.price}" data-stock="${p.stock}">${p.name}（${p.skuNo}）</option>
                </c:forEach>
            </select>
        </div>
        <div class="form-group"><label>当前库存</label><input type="text" id="curStock" disabled value="-"><span class="tip" id="stockTip"></span></div>
        <div class="form-group">
            <label><span class="required">*</span> 供应商</label>
            <select id="supplierId" name="supplierId" required>
                <option value="">请选择供应商</option>
                <c:forEach items="${suppliers}" var="s">
                    <option value="${s.id}">${s.name}</option>
                </c:forEach>
            </select>
        </div>
        <div class="form-group"><label><span class="required">*</span> 数量</label><input type="number" id="quantity" name="quantity" min="1" value="1" required></div>
        <div class="form-group"><label>单价</label><input type="number" id="unitPrice" name="unitPrice" step="0.01" min="0" placeholder="留空则取商品档案价"><span class="tip">金额 = 数量 × 单价，自动计算</span></div>
        <div class="form-group">
            <button type="button" onclick="submitForm()" class="btn btn-submit">提交</button>
            <button type="button" onclick="location.href='<%= ctxPath %>/stock/list'" class="btn btn-back">返回</button>
        </div>
    </form>
</div>
<script>
    var ctxPath = '<%= ctxPath %>';

    // 选中商品后带出档案价与当前库存
    $('#productId').change(function() {
        var opt = $(this).find('option:selected');
        var price = opt.data('price');
        var stock = opt.data('stock');
        if (opt.val()) {
            $('#curStock').val(stock);
            if (!$('#unitPrice').val()) $('#unitPrice').val(price);
            $('#stockTip').text('');
        } else {
            $('#curStock').val('-');
        }
    });

    function submitForm() {
        if (!$('#productId').val()) { showMsg('请选择商品', 'error'); return; }
        if (!$('#supplierId').val()) { showMsg('请选择供应商', 'error'); return; }
        var qty = parseInt($('#quantity').val(), 10);
        if (!qty || qty <= 0) { showMsg('数量必须大于 0', 'error'); return; }

        // 出库时前端先做一次库存提示（后端仍会事务校验兜底）
        var type = $('input[name=type]:checked').val();
        var stock = parseInt($('#curStock').val(), 10);
        if (type === '2' && !isNaN(stock) && qty > stock) {
            showMsg('库存不足，当前库存：' + stock, 'error');
            return;
        }

        // 单价留空时回填商品档案价，避免空字符串绑定 BigDecimal 失败
        if (!$('#unitPrice').val()) {
            var p = $('#productId').find('option:selected').data('price');
            $('#unitPrice').val(p != null ? p : 0);
        }

        $.post(ctxPath + '/stock/add', $('#stockForm').serialize(), function(res) {
            if (res.code === 1) {
                showMsg('操作成功', 'success');
                setTimeout(function() { location.href = ctxPath + '/stock/list'; }, 800);
            } else {
                showMsg(res.msg || '操作失败', 'error');
            }
        });
    }
    function showMsg(text, type) { $('#msg').text(text).removeClass('success error').addClass(type).show(); }
</script>
</body>
</html>