package com.onlinestore.controller;

import com.onlinestore.dao.UserDAO;
import com.onlinestore.model.Customer;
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

/**
 * AuthenticationController
 *
 * Handles:
 * - Login
 * - Customer registration
 * - Logout
 *
 * Login and registration forms are displayed
 * inside the same login.jsp page.
 *
 * All users are stored in the users table.
 */
@WebServlet(urlPatterns = {
        "/login",
        "/register",
        "/logout"
})
public class AuthenticationController extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    /**
     * Handle GET requests.
     */
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        String path = request.getServletPath();

        switch (path) {

            case "/login" -> {

                HttpSession session = request.getSession(false);

                if (session != null &&
                        session.getAttribute("loggedInUser") instanceof User) {

                    User user = (User) session.getAttribute("loggedInUser");

                    redirectByRole(request, response, user);
                    return;
                }

                forwardLogin(request, response);
            }

            case "/register" -> {

                HttpSession session = request.getSession(false);

                if (session != null &&
                        session.getAttribute("loggedInUser") instanceof User) {

                    User user = (User) session.getAttribute("loggedInUser");

                    redirectByRole(request, response, user);
                    return;
                }

                request.setAttribute("showRegister", true);

                forwardLogin(request, response);
            }

            case "/logout" -> {

                response.sendRedirect(
                        request.getContextPath() + "/login"
                );
            }

            default -> response.sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );
        }
    }

    /**
     * Handle POST requests.
     */
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        String path = request.getServletPath();

        switch (path) {

            case "/login" -> handleLogin(request, response);

            case "/register" -> handleRegister(request, response);

            case "/logout" -> handleLogout(request, response);

            default -> response.sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );
        }
    }

    /**
     * Authenticate an existing user.
     */
    private void handleLogin(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        String identifier = trim(
                request.getParameter("identifier")
        );

        String password = request.getParameter("password");

        // Validate required fields.
        if (identifier.isEmpty() ||
                password == null ||
                password.isEmpty()) {

            request.setAttribute(
                    "error",
                    "Username/email and password are required."
            );

            forwardLogin(request, response);
            return;
        }

        try {

            User user;

            // Allow login using email or username.
            if (identifier.contains("@")) {

                user = userDAO.findByEmail(identifier);

            } else {

                user = userDAO.findByUsername(identifier);
            }

            // Validate credentials.
            if (user == null ||
                    !password.equals(user.getPassword())) {

                request.setAttribute(
                        "error",
                        "Invalid username/email or password."
                );

                forwardLogin(request, response);
                return;
            }

            // Check account status.
            if (!user.isActive()) {

                request.setAttribute(
                        "error",
                        "Your account is disabled."
                );

                forwardLogin(request, response);
                return;
            }

            // Update login time before creating the session.
            userDAO.updateLastLogin(user.getId());

            // Never store the password in the session.
            user.setPassword(null);

            // Invalidate any previous session.
            HttpSession oldSession = request.getSession(false);

            if (oldSession != null) {
                oldSession.invalidate();
            }

            // Create a new authenticated session.
            HttpSession session = request.getSession(true);

            session.setAttribute("loggedInUser", user);

            // Session expires after 30 minutes of inactivity.
            session.setMaxInactiveInterval(30 * 60);

            // Redirect according to role.
            redirectByRole(request, response, user);

        } catch (SQLException e) {

            log("Login database error", e);

            request.setAttribute(
                    "error",
                    "An error occurred. Please try again."
            );

            forwardLogin(request, response);
        }
    }

    /**
     * Register a new customer.
     *
     * The registration form is inside login.jsp.
     */
    private void handleRegister(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        String username = trim(
                request.getParameter("username")
        );

        String email = trim(
                request.getParameter("email")
        );

        String password = request.getParameter("password");

        String confirmPassword =
                request.getParameter("confirmPassword");

        String phone = trim(
                request.getParameter("phone")
        );

        String address = trim(
                request.getParameter("address")
        );

        // Validate required fields.
        if (username.isEmpty() ||
                email.isEmpty() ||
                password == null ||
                password.isEmpty()) {

            registrationError(
                    request,
                    response,
                    "Username, email and password are required."
            );

            return;
        }

        // Validate field lengths.
        if (username.length() > 50 ||
                email.length() > 255 ||
                password.length() > 255 ||
                phone.length() > 20 ||
                address.length() > 500) {

            registrationError(
                    request,
                    response,
                    "One or more fields exceed the allowed length."
            );

            return;
        }

        // Validate username.
        if (username.length() < 3) {

            registrationError(
                    request,
                    response,
                    "Username must be at least 3 characters."
            );

            return;
        }

        // Validate email.
        if (!email.matches(
                "^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$"
        )) {

            registrationError(
                    request,
                    response,
                    "Please enter a valid email address."
            );

            return;
        }

        // Validate password length.
        if (password.length() < 8) {

            registrationError(
                    request,
                    response,
                    "Password must be at least 8 characters."
            );

            return;
        }

        // Validate password confirmation.
        if (!password.equals(confirmPassword)) {

            registrationError(
                    request,
                    response,
                    "Passwords do not match."
            );

            return;
        }

        try {

            // Check username uniqueness.
            if (userDAO.existsByUsername(username)) {

                registrationError(
                        request,
                        response,
                        "Username already exists."
                );

                return;
            }

            // Check email uniqueness.
            if (userDAO.existsByEmail(email)) {

                registrationError(
                        request,
                        response,
                        "Email already exists."
                );

                return;
            }

            // Create customer.
            Customer customer = new Customer();

            customer.setUsername(username);
            customer.setEmail(email);

            // Plain-text password for the local educational project.
            // Password hashing is required before production use.
            customer.setPassword(password);

            // Public registration can only create CUSTOMER accounts.
            customer.setRole(Role.CUSTOMER);
            customer.setActive(true);

            customer.setPhone(phone);
            customer.setAddress(address);
            customer.setLoyaltyPoints(0);

            // Save customer to MySQL.
            boolean saved = userDAO.save(customer);

            if (!saved) {

                registrationError(
                        request,
                        response,
                        "Registration failed. Please try again."
                );

                return;
            }

            // Redirect to login after successful registration.
            response.sendRedirect(
                    request.getContextPath() + "/login?registered=1"
            );

        } catch (SQLException e) {

            log("Registration database error", e);

            registrationError(
                    request,
                    response,
                    "Registration failed. Please check your details."
            );
        }
    }

    /**
     * Log out the currently authenticated user.
     */
    private void handleLogout(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws IOException {

        HttpSession session = request.getSession(false);

        if (session != null) {
            session.invalidate();
        }

        response.sendRedirect(
                request.getContextPath() + "/login"
        );
    }

    /**
     * Redirect authenticated users according to their role.
     */
    private void redirectByRole(
            HttpServletRequest request,
            HttpServletResponse response,
            User user
    ) throws IOException {

        String contextPath = request.getContextPath();

        Role role = user.getRole();

        if (role == Role.MANAGER) {

            response.sendRedirect(
                    contextPath + "/manager/dashboard"
            );

        } else if (role == Role.ADMIN) {

            response.sendRedirect(
                    contextPath + "/admin/dashboard"
            );

        } else if (role == Role.DELIVERY) {

            response.sendRedirect(
                    contextPath + "/delivery/dashboard"
            );

        } else {

            response.sendRedirect(
                    contextPath + "/products"
            );
        }
    }

    /**
     * Forward to the shared login/registration page.
     */
    private void forwardLogin(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.getRequestDispatcher(
                "/views/common/login.jsp"
        ).forward(request, response);
    }

    /**
     * Return a registration error.
     *
     * Keep the registration form visible.
     */
    private void registrationError(
            HttpServletRequest request,
            HttpServletResponse response,
            String message
    ) throws ServletException, IOException {

        request.setAttribute("error", message);

        // Show the registration form instead of login.
        request.setAttribute("showRegister", true);

        // Preserve non-sensitive form values.
        request.setAttribute(
                "username",
                trim(request.getParameter("username"))
        );

        request.setAttribute(
                "email",
                trim(request.getParameter("email"))
        );

        request.setAttribute(
                "phone",
                trim(request.getParameter("phone"))
        );

        request.setAttribute(
                "address",
                trim(request.getParameter("address"))
        );

        forwardLogin(request, response);
    }

    /**
     * Safely trim request parameters.
     */
    private String trim(String value) {

        return value == null ? "" : value.trim();
    }
}