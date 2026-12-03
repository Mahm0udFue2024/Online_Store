package com.onlinestore.controller;

import com.onlinestore.dao.OrderDAO;
import com.onlinestore.dao.ProductDAO;
import com.onlinestore.dao.UserDAO;

import com.onlinestore.model.User;
import com.onlinestore.model.enums.OrderStatus;
import com.onlinestore.model.enums.Role;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.math.BigDecimal;

/**
 * AdminController
 *
 * Handles:
 * - Admin Dashboard
 * - Manager Dashboard
 *
 * Dashboard statistics are loaded from MySQL.
 *
 * Role-based access is enforced by
 * AuthenticationFilter and this controller.
 */
@WebServlet(urlPatterns = {
        "/admin/dashboard",
        "/manager/dashboard"
})
public class AdminController extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    private final ProductDAO productDAO = new ProductDAO();

    private final OrderDAO orderDAO = new OrderDAO();

    /**
     * Handle dashboard GET requests.
     */
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        String path = request.getServletPath();

        HttpSession session = request.getSession(false);

        if (session == null ||
                !(session.getAttribute("loggedInUser") instanceof User)) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return;
        }

        User sessionUser =
                (User) session.getAttribute("loggedInUser");

        try {

            // Refresh user information from MySQL.
            User currentUser =
                    userDAO.findById(sessionUser.getId());

            if (currentUser == null || !currentUser.isActive()) {

                session.invalidate();

                response.sendRedirect(
                        request.getContextPath() + "/login"
                );

                return;
            }

            Role role = currentUser.getRole();

            // Remove password before updating session.
            currentUser.setPassword(null);

            session.setAttribute("loggedInUser", currentUser);

            // Check permissions.
            if (path.equals("/manager/dashboard")) {

                if (role != Role.MANAGER) {

                    response.sendError(
                            HttpServletResponse.SC_FORBIDDEN
                    );

                    return;
                }

            } else if (path.equals("/admin/dashboard")) {

                if (role != Role.ADMIN &&
                        role != Role.MANAGER) {

                    response.sendError(
                            HttpServletResponse.SC_FORBIDDEN
                    );

                    return;
                }

            } else {

                response.sendError(
                        HttpServletResponse.SC_NOT_FOUND
                );

                return;
            }

            // Load dashboard statistics.
            loadDashboardStatistics(request);

            request.setAttribute(
                    "currentUser",
                    currentUser
            );

            // Forward to the correct JSP.
            if (path.equals("/manager/dashboard")) {

                request.getRequestDispatcher(
                        "/views/manager/dashboard.jsp"
                ).forward(request, response);

            } else {

                request.getRequestDispatcher(
                        "/views/admin/dashboard.jsp"
                ).forward(request, response);
            }

        } catch (SQLException e) {

            log("Dashboard database error", e);

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to load dashboard."
            );
        }
    }

    /**
     * Load statistics from the database.
     *
     * No static or hardcoded dashboard numbers.
     */
    private void loadDashboardStatistics(
            HttpServletRequest request
    ) throws SQLException {

        // Total users.
        int totalUsers =
                userDAO.findAll().size();

        // Total customers.
        int totalCustomers =
                userDAO.findByRole(Role.CUSTOMER).size();

        // Total admins.
        int totalAdmins =
                userDAO.findByRole(Role.ADMIN).size();

        // Total delivery personnel.
        int totalDelivery =
                userDAO.findByRole(Role.DELIVERY).size();

        // Total products, including inactive.
        int totalProducts =
                productDAO.findAllIncludingInactive().size();

        // Active products.
        int activeProducts =
                productDAO.findAll().size();

        // Total orders.
        int totalOrders =
                orderDAO.findAll().size();

        // Pending orders.
        int pendingOrders =
                orderDAO.countByStatus(OrderStatus.PENDING);

        // Paid orders.
        int paidOrders =
                orderDAO.countByStatus(OrderStatus.PAID);

        // Shipped orders.
        int shippedOrders =
                orderDAO.countByStatus(OrderStatus.SHIPPED);

        // Delivered orders.
        int deliveredOrders =
                orderDAO.countByStatus(OrderStatus.DELIVERED);

        // Cancelled orders.
        int cancelledOrders =
                orderDAO.countByStatus(OrderStatus.CANCELLED);

        // Total sales.
        BigDecimal totalSales =
                orderDAO.sumTotalSales();

        // Send statistics to JSP.
        request.setAttribute(
                "totalUsers", totalUsers
        );

        request.setAttribute(
                "totalCustomers", totalCustomers
        );

        request.setAttribute(
                "totalAdmins", totalAdmins
        );

        request.setAttribute(
                "totalDelivery", totalDelivery
        );

        request.setAttribute(
                "totalProducts", totalProducts
        );

        request.setAttribute(
                "activeProducts", activeProducts
        );

        request.setAttribute(
                "totalOrders", totalOrders
        );

        request.setAttribute(
                "pendingOrders", pendingOrders
        );

        request.setAttribute(
                "paidOrders", paidOrders
        );

        request.setAttribute(
                "shippedOrders", shippedOrders
        );

        request.setAttribute(
                "deliveredOrders", deliveredOrders
        );

        request.setAttribute(
                "cancelledOrders", cancelledOrders
        );

        request.setAttribute(
                "totalSales", totalSales
        );
    }
}