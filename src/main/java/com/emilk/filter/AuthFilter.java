package com.emilk.filter;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Arrays;
import java.util.List;

/**
 * AuthFilter — applied to all URLs (/*).
 * Allows: /login, /logout, and static resources (/resources/**).
 * Blocks everything else if no user is in session.
 */
public class AuthFilter implements Filter {

    // URLs that do NOT require authentication
    private static final List<String> PUBLIC_PATHS = Arrays.asList(
            "/login",
            "/logout"
    );

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  req  = (HttpServletRequest)  request;
        HttpServletResponse resp = (HttpServletResponse) response;

        String path = req.getServletPath();

        // Allow public paths and static resources without a session
        if (isPublicPath(path)) {
            chain.doFilter(request, response);
            return;
        }

        // Check session for logged-in user
        HttpSession session = req.getSession(false);
        boolean loggedIn = (session != null && session.getAttribute("loggedInUser") != null);

        if (loggedIn) {
            chain.doFilter(request, response);
        } else {
            // Not logged in — redirect to /login
            resp.sendRedirect(req.getContextPath() + "/login");
        }
    }

    private boolean isPublicPath(String path) {
        // Exact public paths
        for (String pub : PUBLIC_PATHS) {
            if (path.equals(pub)) return true;
        }
        // Static resources: CSS, JS, images
        if (path.startsWith("/resources/")) return true;

        return false;
    }

    @Override
    public void destroy() {}
}
