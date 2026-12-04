package com.onlinestore.controller;

import com.onlinestore.dao.UserDAO;
import com.onlinestore.model.Customer;
import com.onlinestore.model.enums.Role;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.MockedConstruction;

//import java.sql.SQLException;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

public class AuthenticationControllerTest {

    private HttpServletRequest request;
    private HttpServletResponse response;
    private RequestDispatcher dispatcher;
    private HttpSession session;
    private Customer user;

    @BeforeEach
    void setUp() {

        request = mock(HttpServletRequest.class);
        response = mock(HttpServletResponse.class);
        dispatcher = mock(RequestDispatcher.class);
        session = mock(HttpSession.class);

        when(request.getContextPath()).thenReturn("/OnlineStore");

        when(request.getRequestDispatcher("/views/common/login.jsp"))
                .thenReturn(dispatcher);

        user = new Customer();
        user.setUsername("mahmoud");
        user.setPassword("12345678");
        user.setRole(Role.CUSTOMER);
        user.setActive(true);
    }

    // Helper method: Prepare login credentials
    private void fillLogin(String identifier, String password) {

        when(request.getServletPath()).thenReturn("/login");
        when(request.getParameter("identifier")).thenReturn(identifier);
        when(request.getParameter("password")).thenReturn(password);
    }

    // Helper method: Prepare registration data
    private void fillRegister(String username, String email,
                              String password, String confirmPassword) {

        when(request.getServletPath()).thenReturn("/register");
        when(request.getParameter("username")).thenReturn(username);
        when(request.getParameter("email")).thenReturn(email);
        when(request.getParameter("password")).thenReturn(password);
        when(request.getParameter("confirmPassword")).thenReturn(confirmPassword);
    }

    // Helper method: Fake UserDAO that returns our user
    private MockedConstruction<UserDAO> fakeDaoWithUser() {

        return mockConstruction(UserDAO.class,
                (dao, context) ->
                        when(dao.findByUsername("mahmoud")).thenReturn(user));
    }

    // Test 1: Empty Password
    @Test
    void testEmptyPassword() throws Exception {

        fillLogin("mahmoud", "");

        new AuthenticationController().doPost(request, response);

        verify(request).setAttribute(
                "error",
                "Username/email and password are required."
        );

        verify(dispatcher).forward(request, response);
    }

    // Test 2: User Not Found
    @Test
    void testUserNotFound() throws Exception {

        fillLogin("nobody", "12345678");

        try (MockedConstruction<UserDAO> fake =
                     mockConstruction(UserDAO.class)) {

            new AuthenticationController().doPost(request, response);

            verify(request).setAttribute(
                    "error",
                    "Invalid username/email or password."
            );
        }
    }

    // Test 3: Wrong Password
    @Test
    void testWrongPassword() throws Exception {

        fillLogin("mahmoud", "wrongpass");

        try (MockedConstruction<UserDAO> fake = fakeDaoWithUser()) {

            new AuthenticationController().doPost(request, response);

            verify(request).setAttribute(
                    "error",
                    "Invalid username/email or password."
            );

            // Make sure no session was created
            verify(request, never()).getSession(true);
        }
    }

    // Test 4: Disabled Account
    @Test
    void testDisabledAccount() throws Exception {

        fillLogin("mahmoud", "12345678");

        user.setActive(false);

        try (MockedConstruction<UserDAO> fake = fakeDaoWithUser()) {

            new AuthenticationController().doPost(request, response);

            verify(request).setAttribute(
                    "error",
                    "Your account is disabled."
            );

            // Make sure no session was created
            verify(request, never()).getSession(true);
        }
    }

    // Test 5: Successful Login
    @Test
    void testSuccessfulLogin() throws Exception {

        fillLogin("mahmoud", "12345678");

        when(request.getSession(true)).thenReturn(session);

        try (MockedConstruction<UserDAO> fake = fakeDaoWithUser()) {

            new AuthenticationController().doPost(request, response);

            verify(session).setAttribute("loggedInUser", user);

            verify(response).sendRedirect("/OnlineStore/products");
        }
    }

    // Test 6: Register With Short Username
    @Test
    void testShortUsername() throws Exception {

        fillRegister("ab", "a@test.com", "12345678", "12345678");

        new AuthenticationController().doPost(request, response);

        verify(request).setAttribute(
                "error",
                "Username must be at least 3 characters."
        );
    }

    // Test 7: Passwords Do Not Match
    @Test
    void testPasswordsDoNotMatch() throws Exception {

        fillRegister("mahmoud", "a@test.com", "12345678", "87654321");

        new AuthenticationController().doPost(request, response);

        verify(request).setAttribute(
                "error",
                "Passwords do not match."
        );
    }

    // Test 8: Logout Ends The Session
    @Test
    void testLogout() throws Exception {

        when(request.getServletPath()).thenReturn("/logout");

        when(request.getSession(false)).thenReturn(session);

        new AuthenticationController().doPost(request, response);

        verify(session).invalidate();

        verify(response).sendRedirect("/OnlineStore/login");
    }

    // Test 9: Duplicate Email
    @Test
    void testDuplicateEmail() throws Exception {

        fillRegister("mahmoud", "mahmoud@test.com", "12345678", "12345678");

        try (MockedConstruction<UserDAO> fake =
                     mockConstruction(UserDAO.class,
                             (dao, context) ->
                                     when(dao.existsByEmail("mahmoud@test.com"))
                                             .thenReturn(true))) {

            new AuthenticationController().doPost(request, response);

            verify(request).setAttribute(
                    "error",
                    "Email already exists."
            );
        }
    }

    // Test 10: Successful Registration
    @Test
    void testSuccessfulRegister() throws Exception {

        fillRegister("mahmoud", "mahmoud@test.com", "12345678", "12345678");

        try (MockedConstruction<UserDAO> fake =
                     mockConstruction(UserDAO.class,
                             (dao, context) ->
                                     when(dao.save(any(Customer.class)))
                                             .thenReturn(true))) {

            new AuthenticationController().doPost(request, response);

            verify(response).sendRedirect(
                    "/OnlineStore/login?registered=1"
            );
        }
    }

    // Test 11: Login Using Email
    @Test
    void testLoginWithEmail() throws Exception {

        fillLogin("mahmoud@test.com", "12345678");

        user.setEmail("mahmoud@test.com");

        when(request.getSession(true)).thenReturn(session);

        try (MockedConstruction<UserDAO> fake =
                     mockConstruction(UserDAO.class,
                             (dao, context) ->
                                     when(dao.findByEmail("mahmoud@test.com"))
                                             .thenReturn(user))) {

            new AuthenticationController().doPost(request, response);

            verify(session).setAttribute("loggedInUser", user);

            verify(response).sendRedirect("/OnlineStore/products");
        }
    }

    // Test 12: Duplicate Username
    @Test
    void testDuplicateUsername() throws Exception {

        fillRegister("mahmoud", "newuser@test.com", "12345678", "12345678");

        try (MockedConstruction<UserDAO> fake =
                     mockConstruction(UserDAO.class,
                             (dao, context) ->
                                     when(dao.existsByUsername("mahmoud"))
                                             .thenReturn(true))) {

            new AuthenticationController().doPost(request, response);

            verify(request).setAttribute(
                    "error",
                    "Username already exists."
            );
        }
    }

    // Test 13: Invalid Email Format
    @Test
    void testInvalidEmailFormat() throws Exception {

        fillRegister("mahmoud", "invalidemail", "12345678", "12345678");

        new AuthenticationController().doPost(request, response);

        verify(request).setAttribute(
                "error",
                "Please enter a valid email address."
        );
    }

    // Test 14: Short Password
    @Test
    void testShortPassword() throws Exception {

        fillRegister("mahmoud", "mahmoud@test.com", "123", "123");

        new AuthenticationController().doPost(request, response);

        verify(request).setAttribute(
                "error",
                "Password must be at least 8 characters."
        );
    }

    // Test 15: Login With Empty Username
    @Test
    void testLoginWithEmptyUsername() throws Exception {

        fillLogin("", "12345678");

        new AuthenticationController().doPost(request, response);

        verify(request).setAttribute(
                "error",
                "Username/email and password are required."
        );

        verify(dispatcher).forward(request, response);
    }

    // Test 16: Logout Without Session
    @Test
    void testLogoutWithoutSession() throws Exception {

        when(request.getServletPath()).thenReturn("/logout");

        when(request.getSession(false)).thenReturn(null);

        new AuthenticationController().doPost(request, response);

        verify(response).sendRedirect("/OnlineStore/login");
    }
}