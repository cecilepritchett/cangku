<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctxPath = request.getContextPath();
    // 检查是否已登录
    Object student = session.getAttribute("student");
    if (student != null) {
        // 已登录，转发到真正的首页
        request.getRequestDispatcher("/WEB-INF/views/index.jsp").forward(request, response);
    } else {
        // 未登录，转发到登录页
        request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
    }
%>