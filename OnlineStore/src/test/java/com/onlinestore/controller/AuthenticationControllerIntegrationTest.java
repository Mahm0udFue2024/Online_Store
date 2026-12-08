package com.onlinestore.controller;

import com.onlinestore.dao.UserDAO;
import com.onlinestore.model.Customer;
import com.onlinestore.model.User;
import com.onlinestore.model.enums.Role;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

import java.sql.SQLException;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.mockito.Mockito.*;

public class AuthenticationControllerIntegrationTest {

    private final UserDAO userDAO = new UserDAO();

    private HttpServletRequest request;
    private HttpServletResponse response;
    private HttpSession session;
    private Customer user;
    private String newUsername;

    @BeforeEach
    void setUp() throws SQLException {

        request = mock(HttpServletRequest.class);
        response = mock(HttpServletResponse.class);
        session = mock(HttpSession.class);

        when(request.getContextPath()).thenReturn("/OnlineStore");
        when(request.getRequestDispatcher("/views/common/login.jsp"))
                .thenReturn(mock(RequestDispatcher.class));
        when(request.getSession(true)).thenReturn(session);

        // Unique names so we never touch real users
        long number = System.currentTimeMillis();
        newUsername = "new_" + number;

        // Save a real test user in the database
        user = new Customer();
        user.setUsername("it_" + number);
        user.setEmail("it_" + number + "@test.com");
        user.setPassword("12345678");
        user.setRole(Role.CUSTOMER);
        user.setActive(true);

        userDAO.save(user);
    }

    @AfterEach
    void tearDown() throws SQLException {

        // Delete only the users created by this test
        deleteUser(user.getUsername());
        deleteUser(newUsername);
    }

    // Helper method: Delete user if it exists
    private void deleteUser(String username) throws SQLException {

        User found = userDAO.findByUsername(username);

        if (found != null) {
            userDAO.delete(found.getId());
        }
    }

    // Helper method: Prepare login credentials
    private void fillLogin(String identifier, String password) {

        when(request.getServletPath()).thenReturn("/login");
        when(request.getParameter("identifier")).thenReturn(identifier);
        when(request.getParameter("password")).thenReturn(password);
    }

    // Helper method: Prepare registration data
    private void fillRegister(String username, String email) {

        when(request.getServletPath()).thenReturn("/register");
        when(request.getParameter("username")).thenReturn(username);
        when(request.getParameter("email")).thenReturn(email);
        when(request.getParameter("password")).thenReturn("12345678");
        when(request.getParameter("confirmPassword")).thenReturn("12345678");
    }

    // Test 1: Successful Login
    @Test
    void testSuccessfulLogin() throws Exception {

        fillLogin(user.getUsername(), "12345678");

        new AuthenticationController().doPost(request, response);

        ArgumentCaptor<Object> captor = ArgumentCaptor.forClass(Object.class);
        verify(session).setAttribute(eq("loggedInUser"), captor.capture());

        String expected = user.getUsername();
        String actual = ((User) captor.getValue()).getUsername();

        assertEquals(expected, actual);
        verify(response).sendRedirect("/OnlineStore/products");
    }

    // Test 2: Wrong Password
    @Test
    void testWrongPassword() throws Exception {

        fillLogin(user.getUsername(), "wrongpass");

        new AuthenticationController().doPost(request, response);

        verify(request).setAttribute(
                "error", "Invalid username/email or password.");
        verify(request, never()).getSession(true);
    }

    // Test 3: Disabled Account
    @Test
    void testDisabledAccount() throws Exception {

        userDAO.setActive(user.getId(), false);
        fillLogin(user.getUsername(), "12345678");

        new AuthenticationController().doPost(request, response);

        verify(request).setAttribute("error", "Your account is disabled.");
        verify(request, never()).getSession(true);
    }

    // Test 4: Registration Saves User In Database
    @Test
    void testRegisterSavesUser() throws Exception {

        fillRegister(newUsername, newUsername + "@test.com");

        new AuthenticationController().doPost(request, response);

        User saved = userDAO.findByUsername(newUsername);
        assertNotNull(saved);

        Role expected = Role.CUSTOMER;
        Role actual = saved.getRole();

        assertEquals(expected, actual);
        verify(response).sendRedirect("/OnlineStore/login?registered=1");
    }

    // Test 5: Duplicate Username
    @Test
    void testDuplicateUsername() throws Exception {

        fillRegister(user.getUsername(), newUsername + "@test.com");

        new AuthenticationController().doPost(request, response);

        verify(request).setAttribute("error", "Username already exists.");
    }
}
