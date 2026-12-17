package org.example.interceptor;

import org.springframework.web.servlet.HandlerInterceptor;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.PrintWriter;

/**
 * 登录拦截器：统一校验会话，替代原先散落在各 JSP 里的登录判断。
 * - 页面请求未登录 → 重定向到 /login
 * - AJAX 请求未登录 → 返回 JSON {code:-1, msg:"请先登录"}
 */
public class LoginInterceptor implements HandlerInterceptor {

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        HttpSession session = request.getSession();
        if (session.getAttribute("user") != null) {
            return true;
        }

        String requestedWith = request.getHeader("X-Requested-With");
        boolean isAjax = "XMLHttpRequest".equalsIgnoreCase(requestedWith);
        if (isAjax) {
            response.setContentType("application/json;charset=UTF-8");
            PrintWriter out = response.getWriter();
            out.write("{\"code\":-1,\"msg\":\"请先登录\"}");
            out.flush();
        } else {
            response.sendRedirect(request.getContextPath() + "/login");
        }
        return false;
    }
}