package com.onlinestore.filter;

import com.onlinestore.model.User;
import com.onlinestore.model.enums.Role;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;

import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.annotation.WebInitParam;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * AuthenticationFilter
 *
 * Protects private routes and enforces
 * role-based access control.
 *
 * Roles:
 * - CUSTOMER
 * - DELIVERY
 * - ADMIN
 * - MANAGER
 */
@WebFilter(
        urlPatterns = {
                "/admin/*",
                "/manager/*",
                "/delivery/*",
                "/cart",
                "/cart/*",
                "/checkout",
                "/orders",
                "/orders/*",
                "/payment",
                "/payment/*",
                "/views/*"
        }
)
public class AuthenticationFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig)
            throws ServletException {

        // No initialization required.
    }

    /**
     * Check authentication and authorization
     * before allowing access to protected routes.
     */
    @Override
    public void doFilter(
            ServletRequest servletRequest,
            ServletResponse servletResponse,
            FilterChain chain
    ) throws IOException, ServletException {

        HttpServletRequest request =
                (HttpServletRequest) servletRequest;

        HttpServletResponse response =
                (HttpServletResponse) servletResponse;

        String path = request.getServletPath();

        String contextPath = request.getContextPath();

        /*
         * Prevent users from opening JSP view files
         * directly through the browser.
         *
         * Controllers can still forward to these JSPs.
         */
        if (path.startsWith("/views/")) {

            response.sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );

            return;
        }

        // Retrieve the existing session without creating one.
        HttpSession session = request.getSession(false);

        User user = null;

        if (session != null) {

            Object sessionUser =
                    session.getAttribute("loggedInUser");

            if (sessionUser instanceof User) {
                user = (User) sessionUser;
            }
        }

        /*
         * Check authentication.
         */
        if (user == null) {

            response.sendRedirect(
                    contextPath + "/login"
            );

            return;
        }

        /*
         * Reject inactive accounts.
         *
         * Fresh account status will also be checked
         * by controllers for sensitive operations.
         */
        if (!user.isActive()) {

            session.invalidate();

            response.sendRedirect(
                    contextPath + "/login"
            );

            return;
        }

        Role role = user.getRole();

        /*
         * Check administrative routes.
         */
        if (path.startsWith("/admin/")) {

            if (role != Role.ADMIN &&
                    role != Role.MANAGER) {

                denyAccess(response);
                return;
            }

        } else if (path.startsWith("/manager/")) {

            /*
             * Only managers can access
             * manager-specific pages.
             */
            if (role != Role.MANAGER) {

                denyAccess(response);
                return;
            }

        } else if (path.startsWith("/delivery/")) {

            /*
             * Delivery routes are restricted
             * to delivery personnel.
             */
            if (role != Role.DELIVERY) {

                denyAccess(response);
                return;
            }

        } else if (
                path.equals("/cart") ||
                path.startsWith("/cart/") ||
                path.equals("/checkout") ||
                path.equals("/orders") ||
                path.startsWith("/orders/") ||
                path.equals("/payment") ||
                path.startsWith("/payment/")
        ) {

            /*
             * Customer shopping routes.
             */
            if (role != Role.CUSTOMER) {

                denyAccess(response);
                return;
            }
        }

        /*
         * Authentication and authorization passed.
         */
        chain.doFilter(request, response);
    }

    /**
     * Return HTTP 403 Forbidden.
     */
    private void denyAccess(HttpServletResponse response)
            throws IOException {

        response.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "You do not have permission to access this page."
        );
    }

    @Override
    public void destroy() {

        // No cleanup required.
    }
}