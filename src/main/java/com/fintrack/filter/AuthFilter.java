package com.fintrack.filter;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebFilter("/*")
public class AuthFilter implements Filter {
    
    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        
        // Get URI relative to context root
        String path = httpRequest.getRequestURI().substring(httpRequest.getContextPath().length());
        
        // Bypass lists
        boolean isStaticAsset = path.startsWith("/css/") || path.startsWith("/js/") || path.startsWith("/images/") || path.endsWith(".css") || path.endsWith(".js");
        boolean isAuthPage = path.equals("/login.jsp") || path.equals("/register.jsp") || 
                             path.equals("/login") || path.equals("/register");
        boolean isIndex = path.equals("/") || path.equals("/index.jsp");

        HttpSession session = httpRequest.getSession(false);
        boolean isLoggedIn = (session != null && session.getAttribute("user") != null);

        if (isLoggedIn || isStaticAsset || isAuthPage || isIndex) {
            chain.doFilter(request, response);
        } else {
            // Redirect unauthenticated requests to login page
            httpResponse.sendRedirect(httpRequest.getContextPath() + "/login.jsp");
        }
    }

    @Override
    public void destroy() {}
}
