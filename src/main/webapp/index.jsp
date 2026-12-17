<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // 欢迎页：按登录态转发到仪表盘或登录页
    if (session.getAttribute("user") != null) {
        request.getRequestDispatcher("/WEB-INF/views/index.jsp").forward(request, response);
    } else {
        request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
    }
%>