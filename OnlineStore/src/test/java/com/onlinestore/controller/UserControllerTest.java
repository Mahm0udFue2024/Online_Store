package com.onlinestore.controller;

import com.onlinestore.dao.UserDAO;

import com.onlinestore.model.User;
import com.onlinestore.model.Customer;
import com.onlinestore.model.Admin;

import com.onlinestore.model.enums.Role;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import org.mockito.MockedConstruction;

import java.util.List;

import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.*;

public class UserControllerTest {

    private HttpServletRequest request;
    private HttpServletResponse response;
    private HttpSession session;
    private RequestDispatcher dispatcher;


    // ==========================================
    // SETUP
    // ==========================================

    @BeforeEach
    void setUp() {

        request = mock(HttpServletRequest.class);

        response = mock(HttpServletResponse.class);

        session = mock(HttpSession.class);

        dispatcher = mock(RequestDispatcher.class);
    }


    // ==========================================
    // TEST 1: USER MANAGEMENT WITHOUT LOGIN
    // ==========================================

    @Test
    void testUserManagementWithoutLogin() throws Exception {

        // Arrange

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(null);

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        UserController controller =
                new UserController();

        // Act

        controller.doGet(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/login"
        );
    }


    // ==========================================
    // TEST 2: CUSTOMER CANNOT ACCESS USER MANAGEMENT
    // ==========================================

    @Test
    void testCustomerCannotAccessUserManagement()
            throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(10))
                                         .thenReturn(customer);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_FORBIDDEN
            );
        }
    }


    // ==========================================
    // TEST 3: ADMIN CANNOT ACCESS MANAGER PAGE
    // ==========================================

    @Test
    void testAdminCannotAccessManagerPage()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/manager/admins");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_FORBIDDEN
            );
        }
    }


    // ==========================================
    // TEST 4: INACTIVE USER CANNOT ACCESS MANAGEMENT
    // ==========================================

    @Test
    void testInactiveUserCannotAccessManagement()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(false);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(session).invalidate();

            verify(response).sendRedirect(
                    "/OnlineStore/login"
            );
        }
    }


    // ==========================================
    // TEST 5: ADMIN CAN VIEW USER MANAGEMENT
    // ==========================================

    @Test
    void testAdminCanViewUserManagement()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setPassword("testPassword");

        User delivery = new User();

        delivery.setId(30);
        delivery.setRole(Role.DELIVERY);
        delivery.setPassword("testPassword");

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getRequestDispatcher(
                "/views/admin/user-management.jsp"
        )).thenReturn(dispatcher);

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);

                                 when(mock.findByRole(Role.CUSTOMER))
                                         .thenReturn(List.of(customer));

                                 when(mock.findByRole(Role.DELIVERY))
                                         .thenReturn(List.of(delivery));
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(request).setAttribute(
                    "customers",
                    List.of(customer)
            );

            verify(request).setAttribute(
                    "deliveryUsers",
                    List.of(delivery)
            );

            verify(request).setAttribute(
                    "currentUser",
                    admin
            );

            verify(dispatcher).forward(
                    request,
                    response
            );

            org.junit.jupiter.api.Assertions.assertNull(
                    customer.getPassword()
            );

            org.junit.jupiter.api.Assertions.assertNull(
                    delivery.getPassword()
            );
        }
    }


    // ==========================================
    // TEST 6: MANAGER CAN VIEW ADMIN MANAGEMENT
    // ==========================================

    @Test
    void testManagerCanViewAdminManagement()
            throws Exception {

        // Arrange

        User manager = new User();

        manager.setId(1);
        manager.setRole(Role.MANAGER);
        manager.setActive(true);

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setPassword("adminPassword");

        when(request.getServletPath())
                .thenReturn("/manager/admins");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(manager);

        when(request.getRequestDispatcher(
                "/views/manager/admin-management.jsp"
        )).thenReturn(dispatcher);

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(1))
                                         .thenReturn(manager);

                                 when(mock.findByRole(Role.ADMIN))
                                         .thenReturn(List.of(admin));
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(request).setAttribute(
                    "admins",
                    List.of(admin)
            );

            verify(dispatcher).forward(
                    request,
                    response
            );

            org.junit.jupiter.api.Assertions.assertNull(
                    admin.getPassword()
            );
        }
    }


    // ==========================================
    // TEST 7: INVALID USER ACTION
    // ==========================================

    @Test
    void testInvalidUserAction() throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("duplicateUser");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/users"
                    + "?message=invalidAction"
            );
        }
    }


    // ==========================================
    // TEST 8: CREATE USER WITH SHORT USERNAME
    // ==========================================

    @Test
    void testCreateUserWithShortUsername()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("username"))
                .thenReturn("ab");

        when(request.getParameter("email"))
                .thenReturn("ahmed@example.com");

        when(request.getParameter("password"))
                .thenReturn("password123");

        when(request.getParameter("role"))
                .thenReturn("CUSTOMER");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/users"
                    + "?createError=invalidInput#createUserPanel"
            );
        }
    }


    // ==========================================
    // TEST 9: CREATE USER WITH INVALID EMAIL
    // ==========================================

    @Test
    void testCreateUserWithInvalidEmail()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("username"))
                .thenReturn("ahmed");

        when(request.getParameter("email"))
                .thenReturn("wrong-email");

        when(request.getParameter("password"))
                .thenReturn("password123");

        when(request.getParameter("role"))
                .thenReturn("CUSTOMER");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/users"
                    + "?createError=invalidEmail#createUserPanel"
            );
        }
    }


    // ==========================================
    // TEST 10: CREATE USER WITH INVALID ROLE
    // ==========================================

    @Test
    void testCreateUserWithInvalidRole()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("username"))
                .thenReturn("ahmed");

        when(request.getParameter("email"))
                .thenReturn("ahmed@example.com");

        when(request.getParameter("password"))
                .thenReturn("password123");

        when(request.getParameter("role"))
                .thenReturn("SUPERADMIN");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/users"
                    + "?createError=invalidRole#createUserPanel"
            );
        }
    }


    // ==========================================
    // TEST 11: ADMIN CANNOT CREATE ANOTHER ADMIN
    // ==========================================

    @Test
    void testAdminCannotCreateAnotherAdmin()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("username"))
                .thenReturn("newadmin");

        when(request.getParameter("email"))
                .thenReturn("newadmin@example.com");

        when(request.getParameter("password"))
                .thenReturn("password123");

        when(request.getParameter("role"))
                .thenReturn("ADMIN");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/users"
                    + "?createError=accessDenied#createUserPanel"
            );
        }
    }


    // ==========================================
    // TEST 12: USERNAME ALREADY EXISTS
    // ==========================================

    @Test
    void testCreateUserWithExistingUsername()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("username"))
                .thenReturn("ahmed");

        when(request.getParameter("email"))
                .thenReturn("ahmed@example.com");

        when(request.getParameter("password"))
                .thenReturn("password123");

        when(request.getParameter("role"))
                .thenReturn("CUSTOMER");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);

                                 when(mock.existsByUsername("ahmed"))
                                         .thenReturn(true);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/users"
                    + "?createError=usernameExists#createUserPanel"
            );
        }
    }


    // ==========================================
    // TEST 13: CREATE CUSTOMER SUCCESSFULLY
    // ==========================================

    @Test
    void testCreateCustomerSuccessfully()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("create");

        when(request.getParameter("username"))
                .thenReturn("ahmed");

        when(request.getParameter("email"))
                .thenReturn("ahmed@example.com");

        when(request.getParameter("password"))
                .thenReturn("password123");

        when(request.getParameter("phone"))
                .thenReturn("01012345678");

        when(request.getParameter("role"))
                .thenReturn("CUSTOMER");

        when(request.getParameter("address"))
                .thenReturn("Cairo");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);

                                 when(mock.save(any(User.class)))
                                         .thenReturn(true);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedUsers.constructed().get(0)
            ).save(argThat(user ->
                    user instanceof Customer
                    && "ahmed".equals(user.getUsername())
                    && "ahmed@example.com".equals(user.getEmail())
                    && user.getRole() == Role.CUSTOMER
                    && user.isActive()
            ));

            verify(response).sendRedirect(
                    "/OnlineStore/admin/users"
                    + "?message=created"
            );
        }
    }


    // ==========================================
    // TEST 14: ADMIN CANNOT DEACTIVATE HIMSELF
    // ==========================================

    @Test
    void testAdminCannotDeactivateHimself()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("toggleActive");

        when(request.getParameter("userId"))
                .thenReturn("20");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/users"
                    + "?message=accessDenied"
            );

            verify(
                    mockedUsers.constructed().get(0),
                    never()
            ).setActive(anyInt(), anyBoolean());
        }
    }


    // ==========================================
    // TEST 15: DEACTIVATE CUSTOMER SUCCESSFULLY
    // ==========================================

    @Test
    void testDeactivateCustomerSuccessfully()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("toggleActive");

        when(request.getParameter("userId"))
                .thenReturn("10");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);

                                 when(mock.findById(10))
                                         .thenReturn(customer);

                                 when(mock.setActive(10, false))
                                         .thenReturn(true);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedUsers.constructed().get(0)
            ).setActive(10, false);

            verify(response).sendRedirect(
                    "/OnlineStore/admin/users"
                    + "?message=updated"
            );
        }
    }


    // ==========================================
    // TEST 16: ADMIN CANNOT DELETE HIMSELF
    // ==========================================

    @Test
    void testAdminCannotDeleteHimself()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("delete");

        when(request.getParameter("userId"))
                .thenReturn("20");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/users"
                    + "?message=accessDenied"
            );

            verify(
                    mockedUsers.constructed().get(0),
                    never()
            ).delete(anyInt());
        }
    }


    // ==========================================
    // TEST 17: DELETE CUSTOMER SUCCESSFULLY
    // ==========================================

    @Test
    void testDeleteCustomerSuccessfully()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("delete");

        when(request.getParameter("userId"))
                .thenReturn("10");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);

                                 when(mock.findById(10))
                                         .thenReturn(customer);

                                 when(mock.delete(10))
                                         .thenReturn(true);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedUsers.constructed().get(0)
            ).delete(10);

            verify(response).sendRedirect(
                    "/OnlineStore/admin/users"
                    + "?message=deleted"
            );
        }
    }


    // ==========================================
    // TEST 18: INVALID ROLE CHANGE
    // ==========================================

    @Test
    void testChangeUserToInvalidRole()
            throws Exception {

        // Arrange

        User manager = new User();

        manager.setId(1);
        manager.setRole(Role.MANAGER);
        manager.setActive(true);

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(manager);

        when(request.getParameter("action"))
                .thenReturn("changeRole");

        when(request.getParameter("userId"))
                .thenReturn("10");

        when(request.getParameter("role"))
                .thenReturn("MANAGER");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(1))
                                         .thenReturn(manager);

                                 when(mock.findById(10))
                                         .thenReturn(customer);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/users"
                    + "?message=invalidRole"
            );
        }
    }


    // ==========================================
    // TEST 19: CHANGE ROLE WITHOUT CHANGES
    // ==========================================

    @Test
    void testChangeRoleWithoutChanges()
            throws Exception {

        // Arrange

        User manager = new User();

        manager.setId(1);
        manager.setRole(Role.MANAGER);
        manager.setActive(true);

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/users");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(manager);

        when(request.getParameter("action"))
                .thenReturn("changeRole");

        when(request.getParameter("userId"))
                .thenReturn("10");

        when(request.getParameter("role"))
                .thenReturn("CUSTOMER");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(1))
                                         .thenReturn(manager);

                                 when(mock.findById(10))
                                         .thenReturn(customer);
                             }
                     )) {

            UserController controller =
                    new UserController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/users"
                    + "?message=noChanges"
            );

            verify(
                    mockedUsers.constructed().get(0),
                    never()
            ).updateRole(anyInt(), any(Role.class));
        }
    }
}