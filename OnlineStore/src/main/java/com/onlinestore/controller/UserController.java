package com.onlinestore.controller;

import com.onlinestore.dao.UserDAO;
import com.onlinestore.model.Admin;
import com.onlinestore.model.Customer;
import com.onlinestore.model.DeliveryPerson;
import com.onlinestore.model.User;
import com.onlinestore.model.enums.Role;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

/**
 * UserController
 *
 * Handles user management operations.
 *
 * Routes:
 * GET  /admin/users
 * POST /admin/users
 *
 * GET  /manager/admins
 * POST /manager/admins
 *
 * Manager:
 * - Manage admins
 * - Manage customers
 * - Manage delivery personnel
 *
 * Admin:
 * - Manage customers
 * - Manage delivery personnel
 *
 * Uses the existing users table and UserDAO.
 */
@WebServlet(urlPatterns = {
        "/admin/users",
        "/manager/admins"
})
public class UserController extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    /**
     * Display user management pages.
     */
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        String path = request.getServletPath();

        try {

            User currentUser = getCurrentUser(request);

            if (currentUser == null) {
                response.sendRedirect(
                        request.getContextPath() + "/login"
                );
                return;
            }

            if (path.equals("/manager/admins")) {

                if (currentUser.getRole() != Role.MANAGER) {
                    response.sendError(
                            HttpServletResponse.SC_FORBIDDEN
                    );
                    return;
                }

                List<User> admins =
                        userDAO.findByRole(Role.ADMIN);

                removePasswords(admins);

                request.setAttribute("admins", admins);
                request.setAttribute("currentUser", currentUser);

                request.getRequestDispatcher(
                        "/views/manager/admin-management.jsp"
                ).forward(request, response);

            } else if (path.equals("/admin/users")) {

                if (!isAdminOrManager(currentUser)) {
                    response.sendError(
                            HttpServletResponse.SC_FORBIDDEN
                    );
                    return;
                }

                List<User> customers =
                        userDAO.findByRole(Role.CUSTOMER);

                List<User> deliveryUsers =
                        userDAO.findByRole(Role.DELIVERY);

                removePasswords(customers);
                removePasswords(deliveryUsers);

                // Combine customers and delivery personnel for the JSP table.
                List<User> users = new java.util.ArrayList<>();
                users.addAll(customers);
                users.addAll(deliveryUsers);

                // Send the combined list expected by user-management.jsp.
                request.setAttribute("users", users);

                request.setAttribute("customers", customers);
                request.setAttribute("deliveryUsers", deliveryUsers);
                request.setAttribute("totalCustomers", customers.size());
                request.setAttribute("totalDelivery", deliveryUsers.size());
                request.setAttribute("currentUser", currentUser);

                request.getRequestDispatcher(
                        "/views/admin/user-management.jsp"
                ).forward(request, response);

            } else {

                response.sendError(
                        HttpServletResponse.SC_NOT_FOUND
                );
            }

        } catch (SQLException e) {

            log("User management loading error", e);

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to load users."
            );
        }
    }

    /**
     * Handle user management POST actions.
     */
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        String path = request.getServletPath();

        try {

            User currentUser = getCurrentUser(request);

            if (currentUser == null) {
                response.sendRedirect(
                        request.getContextPath() + "/login"
                );
                return;
            }

            if (path.equals("/manager/admins")) {

                if (currentUser.getRole() != Role.MANAGER) {
                    response.sendError(
                            HttpServletResponse.SC_FORBIDDEN
                    );
                    return;
                }

            } else if (path.equals("/admin/users")) {

                if (!isAdminOrManager(currentUser)) {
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

            String action = trim(
                    request.getParameter("action")
            );

            switch (action) {

                case "create" ->
                        handleCreate(request, response, currentUser);

                case "toggleActive" ->
                        handleToggleActive(
                                request, response, currentUser
                        );

                case "delete" ->
                        handleDelete(
                                request, response, currentUser
                        );

                case "changeRole" ->
                        handleChangeRole(
                                request, response, currentUser
                        );

                default ->
                        redirectWithMessage(
                                request, response, "invalidAction"
                        );
            }

        } catch (SQLException e) {

            log("User management database error", e);

            redirectWithMessage(
                    request, response, "databaseError"
            );
        }
    }

    /**
     * Create a new account.
     *
     * Manager can create ADMIN.
     * Admin and Manager can create CUSTOMER or DELIVERY.
     *
     * Public registration is handled separately
     * by AuthenticationController.
     */
    private void handleCreate(
            HttpServletRequest request,
            HttpServletResponse response,
            User currentUser
    ) throws SQLException, IOException {

        String path = request.getServletPath();

        String username = trim(
                request.getParameter("username")
        );

        String email = trim(
                request.getParameter("email")
        );

        String password =
                request.getParameter("password");

        String phone = trim(
                request.getParameter("phone")
        );

        String roleValue = trim(
                request.getParameter("role")
        );

        if (username.length() < 3 ||
                username.length() > 50 ||
                email.isEmpty() ||
                email.length() > 255 ||
                password == null ||
                password.length() < 8 ||
                password.length() > 255 ||
                phone.length() > 20) {

            redirectWithMessage(
                    request, response, "invalidInput"
            );
            return;
        }

        if (!email.matches(
                "^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$"
        )) {

            redirectWithMessage(
                    request, response, "invalidEmail"
            );
            return;
        }

        if (username.contains("@")) {

            redirectWithMessage(
                    request, response, "invalidUsername"
            );
            return;
        }

        Role role = parseRole(roleValue);

        if (role == null || role == Role.MANAGER) {

            redirectWithMessage(
                    request, response, "invalidRole"
            );
            return;
        }

        if (path.equals("/manager/admins")) {

            if (role != Role.ADMIN) {

                redirectWithMessage(
                        request, response, "accessDenied"
                );
                return;
            }

        } else {

            if (role != Role.CUSTOMER &&
                    role != Role.DELIVERY) {

                redirectWithMessage(
                        request, response, "accessDenied"
                );
                return;
            }
        }

        if (role == Role.ADMIN &&
                currentUser.getRole() != Role.MANAGER) {

            redirectWithMessage(
                    request, response, "accessDenied"
            );
            return;
        }

        if (userDAO.existsByUsername(username)) {

            redirectWithMessage(
                    request, response, "usernameExists"
            );
            return;
        }

        if (userDAO.existsByEmail(email)) {

            redirectWithMessage(
                    request, response, "emailExists"
            );
            return;
        }

        User newUser;

        switch (role) {

            case ADMIN -> {

                Admin admin = new Admin();

                String department = trim(
                        request.getParameter("department")
                );

                int adminLevel = parseInt(
                        request.getParameter("adminLevel")
                );

                if (department.length() > 100 ||
                        adminLevel < 0) {

                    redirectWithMessage(
                            request, response, "invalidInput"
                    );
                    return;
                }

                admin.setDepartment(department);
                admin.setAdminLevel(adminLevel);

                newUser = admin;
            }

            case CUSTOMER -> {

                Customer customer = new Customer();

                String address = trim(
                        request.getParameter("address")
                );

                if (address.length() > 500) {

                    redirectWithMessage(
                            request, response, "invalidInput"
                    );
                    return;
                }

                customer.setAddress(address);
                customer.setLoyaltyPoints(0);

                newUser = customer;
            }

            case DELIVERY -> {

                DeliveryPerson delivery =
                        new DeliveryPerson();

                String vehicle = trim(
                        request.getParameter("vehicle")
                );

                if (vehicle.length() > 100) {

                    redirectWithMessage(
                            request, response, "invalidInput"
                    );
                    return;
                }

                delivery.setVehicle(vehicle);

                newUser = delivery;
            }

            default -> {

                redirectWithMessage(
                        request, response, "invalidRole"
                );
                return;
            }
        }

        newUser.setUsername(username);
        newUser.setEmail(email);

        // Local educational project only.
        // Production applications require password hashing.
        newUser.setPassword(password);

        newUser.setRole(role);
        newUser.setActive(true);
        newUser.setPhone(phone);

        boolean saved = userDAO.save(newUser);

        redirectWithMessage(
                request,
                response,
                saved ? "created" : "createFailed"
        );
    }

    /**
     * Activate or deactivate an account.
     *
     * Users cannot change their own active status.
     * Neither Admin nor Manager can modify MANAGER accounts.
     */
    private void handleToggleActive(
            HttpServletRequest request,
            HttpServletResponse response,
            User currentUser
    ) throws SQLException, IOException {

        int userId = parseInt(
                request.getParameter("userId")
        );

        if (userId <= 0 ||
                userId == currentUser.getId()) {

            redirectWithMessage(
                    request, response, "accessDenied"
            );
            return;
        }

        User targetUser = userDAO.findById(userId);

        if (!canManageTarget(
                request, currentUser, targetUser
        )) {

            redirectWithMessage(
                    request, response, "accessDenied"
            );
            return;
        }

        boolean newStatus = !targetUser.isActive();

        boolean updated = userDAO.setActive(
                userId, newStatus
        );

        redirectWithMessage(
                request,
                response,
                updated ? "updated" : "updateFailed"
        );
    }

    /**
     * Delete an account.
     *
     * Users cannot delete their own account.
     * MANAGER accounts cannot be deleted here.
     *
     * UserDAO preserves order history by rejecting
     * deletion of users with existing orders.
     */
    private void handleDelete(
            HttpServletRequest request,
            HttpServletResponse response,
            User currentUser
    ) throws SQLException, IOException {

        int userId = parseInt(
                request.getParameter("userId")
        );

        if (userId <= 0 ||
                userId == currentUser.getId()) {

            redirectWithMessage(
                    request, response, "accessDenied"
            );
            return;
        }

        User targetUser = userDAO.findById(userId);

        if (!canManageTarget(
                request, currentUser, targetUser
        )) {

            redirectWithMessage(
                    request, response, "accessDenied"
            );
            return;
        }

        try {

            boolean deleted = userDAO.delete(userId);

            redirectWithMessage(
                    request,
                    response,
                    deleted ? "deleted" : "deleteFailed"
            );

        } catch (SQLException e) {

            log("User deletion rejected", e);

            redirectWithMessage(
                    request, response, "deleteFailed"
            );
        }
    }

    /**
     * Change user role.
     *
     * Only MANAGER can change roles.
     *
     * MANAGER role cannot be assigned through
     * this user-management interface.
     *
     * Only ADMIN, CUSTOMER and DELIVERY
     * are allowed as new roles.
     */
    private void handleChangeRole(
            HttpServletRequest request,
            HttpServletResponse response,
            User currentUser
    ) throws SQLException, IOException {

        if (!isAdminOrManager(currentUser)) {

            redirectWithMessage(
                    request, response, "accessDenied"
            );
            return;
        }

        int userId = parseInt(
                request.getParameter("userId")
        );

        if (userId <= 0 ||
                userId == currentUser.getId()) {

            redirectWithMessage(
                    request, response, "accessDenied"
            );
            return;
        }

        User targetUser = userDAO.findById(userId);

        if (!canManageTarget(request, currentUser, targetUser)) {

            redirectWithMessage(
                    request, response, "accessDenied"
            );
            return;
        }

        Role newRole = parseRole(
                request.getParameter("role")
        );

        if (newRole == null ||
                (newRole != Role.CUSTOMER && newRole != Role.DELIVERY)) {

            redirectWithMessage(
                    request, response, "invalidRole"
            );
            return;
        }

        if (newRole == targetUser.getRole()) {

            redirectWithMessage(
                    request, response, "noChanges"
            );
            return;
        }

        /*
         * Role changes are intentionally restricted
         * to accounts without orders or assigned shipments.
         *
         * Existing order and shipment relationships
         * must remain valid.
         */
        if (hasBusinessHistory(userId)) {

            redirectWithMessage(
                    request, response, "roleChangeBlocked"
            );
            return;
        }

        boolean updated = userDAO.updateRole(
                userId, newRole
        );

        redirectWithMessage(
                request,
                response,
                updated ? "roleUpdated" : "updateFailed"
        );
    }

    /**
     * Check whether a user has orders or
     * currently assigned shipments.
     */
    private boolean hasBusinessHistory(int userId)
            throws SQLException {

        String sql = """
                SELECT
                    (SELECT COUNT(*)
                     FROM orders
                     WHERE user_id = ?)
                    +
                    (SELECT COUNT(*)
                     FROM shipments
                     WHERE delivery_user_id = ?)
                """;

        try (java.sql.Connection conn =
                     com.onlinestore.util.DatabaseConnection
                             .getConnection();

             java.sql.PreparedStatement stmt =
                     conn.prepareStatement(sql)) {

            stmt.setInt(1, userId);
            stmt.setInt(2, userId);

            try (java.sql.ResultSet rs =
                         stmt.executeQuery()) {

                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    /**
     * Determine whether the current user
     * can manage the target account.
     */
    private boolean canManageTarget(
            HttpServletRequest request,
            User currentUser,
            User targetUser
    ) {

        if (targetUser == null ||
                targetUser.getRole() == Role.MANAGER) {
            return false;
        }

        if (currentUser.getId() == targetUser.getId()) {
            return false;
        }

        String path = request.getServletPath();

        if (path.equals("/manager/admins")) {

            return currentUser.getRole() == Role.MANAGER
                    && targetUser.getRole() == Role.ADMIN;
        }

        if (path.equals("/admin/users")) {

            return isAdminOrManager(currentUser)
                    && (targetUser.getRole() == Role.CUSTOMER
                    || targetUser.getRole() == Role.DELIVERY);
        }

        return false;
    }

    /**
     * Read the current user from the session,
     * then refresh their permissions from MySQL.
     */
    private User getCurrentUser(
            HttpServletRequest request
    ) throws SQLException {

        HttpSession session = request.getSession(false);

        if (session == null) {
            return null;
        }

        Object sessionObject =
                session.getAttribute("loggedInUser");

        if (!(sessionObject instanceof User)) {
            return null;
        }

        User sessionUser = (User) sessionObject;

        User currentUser = userDAO.findById(
                sessionUser.getId()
        );

        if (currentUser == null ||
                !currentUser.isActive()) {

            session.invalidate();
            return null;
        }

        // Never place the database password in session.
        currentUser.setPassword(null);

        session.setAttribute(
                "loggedInUser", currentUser
        );

        return currentUser;
    }

    /**
     * Check whether a role has admin privileges.
     */
    private boolean isAdminOrManager(User user) {

        return user.getRole() == Role.ADMIN
                || user.getRole() == Role.MANAGER;
    }

    /**
     * Parse a role without throwing an exception.
     */
    private Role parseRole(String value) {

        try {
            return Role.valueOf(
                    trim(value).toUpperCase(
                            java.util.Locale.ROOT
                    )
            );

        } catch (IllegalArgumentException e) {
            return null;
        }
    }

    /**
     * Safely parse an integer.
     */
    private int parseInt(String value) {

        try {
            return Integer.parseInt(trim(value));

        } catch (NumberFormatException e) {
            return -1;
        }
    }

    /**
     * Safely trim string input.
     */
    private String trim(String value) {

        return value == null ? "" : value.trim();
    }

    /**
     * Remove passwords from users sent to JSP pages.
     */
    private void removePasswords(List<User> users) {

        for (User user : users) {
            user.setPassword(null);
        }
    }

    /**
     * Redirect after POST.
     *
     * Uses PRG:
     * Post / Redirect / Get
     */
    private void redirectWithMessage(
            HttpServletRequest request,
            HttpServletResponse response,
            String message
    ) throws IOException {

        String destination =
                request.getServletPath();

        // Create-account requests from the admin form use an inline response.
        // Other actions and the manager page retain their existing redirects.
        if ("/admin/users".equals(destination)
                && "create".equals(request.getParameter("action"))) {

            boolean created = "created".equals(message);

            if ("XMLHttpRequest".equals(request.getHeader("X-Requested-With"))) {
                response.setCharacterEncoding("UTF-8");
                response.setContentType("text/plain");
                response.setHeader("Cache-Control", "no-store");
                response.setHeader("X-Create-Result", "1");

                if (created) {
                    response.setStatus(HttpServletResponse.SC_OK);
                } else if ("emailExists".equals(message)
                        || "usernameExists".equals(message)) {
                    response.setStatus(HttpServletResponse.SC_CONFLICT);
                } else if ("databaseError".equals(message)
                        || "createFailed".equals(message)) {
                    response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                } else {
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                }

                response.getWriter().write(message);
                return;
            }

            // Fallback for browsers without JavaScript: reopen the form on error.
            if (!created) {
                response.sendRedirect(request.getContextPath() + destination
                        + "?createError=" + message + "#createUserPanel");
                return;
            }
        }

        response.sendRedirect(
                request.getContextPath()
                        + destination
                        + "?message="
                        + message
        );
    }
}