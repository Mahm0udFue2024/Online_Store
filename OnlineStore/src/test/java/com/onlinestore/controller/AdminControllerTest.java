package com.onlinestore.controller;

import com.onlinestore.dao.UserDAO;
import com.onlinestore.dao.ProductDAO;
import com.onlinestore.dao.OrderDAO;

import com.onlinestore.model.User;
import com.onlinestore.model.Product;
import com.onlinestore.model.Order;

import com.onlinestore.model.enums.Role;
import com.onlinestore.model.enums.OrderStatus;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import org.mockito.MockedConstruction;

import java.math.BigDecimal;
import java.util.List;

import static org.mockito.Mockito.*;


public class AdminControllerTest {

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
    // TEST 1: DASHBOARD WITHOUT LOGIN
    // ==========================================

    @Test
    void testDashboardWithoutLogin() throws Exception {

        // Arrange

        AdminController controller =
                new AdminController();

        when(request.getSession(false))
                .thenReturn(null);

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doGet(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/login"
        );
    }


    // ==========================================
    // TEST 2: CUSTOMER CANNOT ACCESS ADMIN DASHBOARD
    // ==========================================

    @Test
    void testCustomerCannotAccessAdminDashboard()
            throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/dashboard");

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

            AdminController controller =
                    new AdminController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_FORBIDDEN
            );
        }
    }


    // ==========================================
    // TEST 3: DELIVERY CANNOT ACCESS ADMIN DASHBOARD
    // ==========================================

    @Test
    void testDeliveryCannotAccessAdminDashboard()
            throws Exception {

        // Arrange

        User delivery = new User();

        delivery.setId(30);
        delivery.setRole(Role.DELIVERY);
        delivery.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/dashboard");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(delivery);

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(30))
                                         .thenReturn(delivery);
                             }
                     )) {

            AdminController controller =
                    new AdminController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_FORBIDDEN
            );
        }
    }


    // ==========================================
    // TEST 4: ADMIN CANNOT ACCESS MANAGER DASHBOARD
    // ==========================================

    @Test
    void testAdminCannotAccessManagerDashboard()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/manager/dashboard");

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

            AdminController controller =
                    new AdminController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_FORBIDDEN
            );
        }
    }


    // ==========================================
    // TEST 5: INACTIVE ADMIN CANNOT ACCESS DASHBOARD
    // ==========================================

    @Test
    void testInactiveAdminCannotAccessDashboard()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(false);

        when(request.getServletPath())
                .thenReturn("/admin/dashboard");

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

            AdminController controller =
                    new AdminController();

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
    // TEST 6: DELETED ADMIN CANNOT ACCESS DASHBOARD
    // ==========================================

    @Test
    void testDeletedAdminCannotAccessDashboard()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/dashboard");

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
                                         .thenReturn(null);
                             }
                     )) {

            AdminController controller =
                    new AdminController();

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
    // TEST 7: INVALID DASHBOARD PATH
    // ==========================================

    @Test
    void testInvalidDashboardPath() throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/unknown");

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

            AdminController controller =
                    new AdminController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );
        }
    }


    // ==========================================
    // TEST 8: ADMIN CAN VIEW EMPTY DASHBOARD
    // ==========================================

    @Test
    void testAdminCanViewEmptyDashboard()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/dashboard");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getRequestDispatcher(
                "/views/admin/dashboard.jsp"
        )).thenReturn(dispatcher);

        try (
            MockedConstruction<UserDAO> mockedUsers =
                    mockConstruction(
                            UserDAO.class,
                            (mock, context) -> {

                                when(mock.findById(20))
                                        .thenReturn(admin);

                                when(mock.findAll())
                                        .thenReturn(List.of());

                                when(mock.findByRole(any(Role.class)))
                                        .thenReturn(List.of());
                            }
                    );

            MockedConstruction<ProductDAO> mockedProducts =
                    mockConstruction(
                            ProductDAO.class,
                            (mock, context) -> {

                                when(mock.findAllIncludingInactive())
                                        .thenReturn(List.of());

                                when(mock.findAll())
                                        .thenReturn(List.of());
                            }
                    );

            MockedConstruction<OrderDAO> mockedOrders =
                    mockConstruction(
                            OrderDAO.class,
                            (mock, context) -> {

                                when(mock.findAll())
                                        .thenReturn(List.of());

                                when(mock.sumTotalSales())
                                        .thenReturn(BigDecimal.ZERO);
                            }
                    )
        ) {

            AdminController controller =
                    new AdminController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(request).setAttribute(
                    "totalUsers",
                    0
            );

            verify(request).setAttribute(
                    "totalProducts",
                    0
            );

            verify(request).setAttribute(
                    "totalOrders",
                    0
            );

            verify(request).setAttribute(
                    "totalSales",
                    BigDecimal.ZERO
            );

            verify(dispatcher).forward(
                    request,
                    response
            );
        }
    }


    // ==========================================
    // TEST 9: MANAGER CAN VIEW MANAGER DASHBOARD
    // ==========================================

    @Test
    void testManagerCanViewManagerDashboard()
            throws Exception {

        // Arrange

        User manager = new User();

        manager.setId(1);
        manager.setRole(Role.MANAGER);
        manager.setActive(true);

        when(request.getServletPath())
                .thenReturn("/manager/dashboard");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(manager);

        when(request.getRequestDispatcher(
                "/views/manager/dashboard.jsp"
        )).thenReturn(dispatcher);

        try (
            MockedConstruction<UserDAO> mockedUsers =
                    mockConstruction(
                            UserDAO.class,
                            (mock, context) -> {

                                when(mock.findById(1))
                                        .thenReturn(manager);

                                when(mock.findAll())
                                        .thenReturn(List.of(manager));

                                when(mock.findByRole(any(Role.class)))
                                        .thenReturn(List.of());
                            }
                    );

            MockedConstruction<ProductDAO> mockedProducts =
                    mockConstruction(
                            ProductDAO.class,
                            (mock, context) -> {

                                when(mock.findAllIncludingInactive())
                                        .thenReturn(List.of());

                                when(mock.findAll())
                                        .thenReturn(List.of());
                            }
                    );

            MockedConstruction<OrderDAO> mockedOrders =
                    mockConstruction(
                            OrderDAO.class,
                            (mock, context) -> {

                                when(mock.findAll())
                                        .thenReturn(List.of());

                                when(mock.sumTotalSales())
                                        .thenReturn(BigDecimal.ZERO);
                            }
                    )
        ) {

            AdminController controller =
                    new AdminController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(request).setAttribute(
                    "currentUser",
                    manager
            );

            verify(request).setAttribute(
                    "totalUsers",
                    1
            );

            verify(dispatcher).forward(
                    request,
                    response
            );
        }
    }


    // ==========================================
    // TEST 10: DASHBOARD DISPLAYS CORRECT STATISTICS
    // ==========================================

    @Test
    void testDashboardDisplaysCorrectStatistics()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        User customer1 = new User();

        customer1.setId(10);
        customer1.setRole(Role.CUSTOMER);

        User customer2 = new User();

        customer2.setId(11);
        customer2.setRole(Role.CUSTOMER);

        User delivery = new User();

        delivery.setId(30);
        delivery.setRole(Role.DELIVERY);

        Product product1 = new Product();

        product1.setId(101);
        product1.setActive(true);

        Product product2 = new Product();

        product2.setId(102);
        product2.setActive(false);

        Order order1 = mock(Order.class);

        Order order2 = mock(Order.class);

        when(request.getServletPath())
                .thenReturn("/admin/dashboard");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getRequestDispatcher(
                "/views/admin/dashboard.jsp"
        )).thenReturn(dispatcher);

        try (
            MockedConstruction<UserDAO> mockedUsers =
                    mockConstruction(
                            UserDAO.class,
                            (mock, context) -> {

                                when(mock.findById(20))
                                        .thenReturn(admin);

                                when(mock.findAll())
                                        .thenReturn(
                                                List.of(
                                                        admin,
                                                        customer1,
                                                        customer2,
                                                        delivery
                                                )
                                        );

                                when(mock.findByRole(Role.CUSTOMER))
                                        .thenReturn(
                                                List.of(
                                                        customer1,
                                                        customer2
                                                )
                                        );

                                when(mock.findByRole(Role.ADMIN))
                                        .thenReturn(
                                                List.of(admin)
                                        );

                                when(mock.findByRole(Role.DELIVERY))
                                        .thenReturn(
                                                List.of(delivery)
                                        );
                            }
                    );

            MockedConstruction<ProductDAO> mockedProducts =
                    mockConstruction(
                            ProductDAO.class,
                            (mock, context) -> {

                                when(mock.findAllIncludingInactive())
                                        .thenReturn(
                                                List.of(
                                                        product1,
                                                        product2
                                                )
                                        );

                                when(mock.findAll())
                                        .thenReturn(
                                                List.of(product1)
                                        );
                            }
                    );

            MockedConstruction<OrderDAO> mockedOrders =
                    mockConstruction(
                            OrderDAO.class,
                            (mock, context) -> {

                                when(mock.findAll())
                                        .thenReturn(
                                                List.of(
                                                        order1,
                                                        order2
                                                )
                                        );

                                when(mock.countByStatus(
                                        OrderStatus.PENDING
                                )).thenReturn(1);

                                when(mock.countByStatus(
                                        OrderStatus.PAID
                                )).thenReturn(1);

                                when(mock.sumTotalSales())
                                        .thenReturn(
                                                new BigDecimal("1500.00")
                                        );
                            }
                    )
        ) {

            AdminController controller =
                    new AdminController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(request).setAttribute(
                    "totalUsers",
                    4
            );

            verify(request).setAttribute(
                    "totalCustomers",
                    2
            );

            verify(request).setAttribute(
                    "totalAdmins",
                    1
            );

            verify(request).setAttribute(
                    "totalDelivery",
                    1
            );

            verify(request).setAttribute(
                    "totalProducts",
                    2
            );

            verify(request).setAttribute(
                    "activeProducts",
                    1
            );

            verify(request).setAttribute(
                    "totalOrders",
                    2
            );

            verify(request).setAttribute(
                    "pendingOrders",
                    1
            );

            verify(request).setAttribute(
                    "paidOrders",
                    1
            );

            verify(request).setAttribute(
                    "totalSales",
                    new BigDecimal("1500.00")
            );

            verify(dispatcher).forward(
                    request,
                    response
            );
        }
    }


    // ==========================================
    // TEST 11: PASSWORD REMOVED BEFORE DASHBOARD
    // ==========================================

    @Test
    void testPasswordRemovedBeforeDashboard()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        admin.setPassword("adminPassword123");

        when(request.getServletPath())
                .thenReturn("/admin/dashboard");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getRequestDispatcher(
                "/views/admin/dashboard.jsp"
        )).thenReturn(dispatcher);

        try (
            MockedConstruction<UserDAO> mockedUsers =
                    mockConstruction(
                            UserDAO.class,
                            (mock, context) -> {

                                when(mock.findById(20))
                                        .thenReturn(admin);

                                when(mock.findAll())
                                        .thenReturn(List.of(admin));

                                when(mock.findByRole(any(Role.class)))
                                        .thenReturn(List.of());
                            }
                    );

            MockedConstruction<ProductDAO> mockedProducts =
                    mockConstruction(
                            ProductDAO.class,
                            (mock, context) -> {

                                when(mock.findAllIncludingInactive())
                                        .thenReturn(List.of());

                                when(mock.findAll())
                                        .thenReturn(List.of());
                            }
                    );

            MockedConstruction<OrderDAO> mockedOrders =
                    mockConstruction(
                            OrderDAO.class,
                            (mock, context) -> {

                                when(mock.findAll())
                                        .thenReturn(List.of());

                                when(mock.sumTotalSales())
                                        .thenReturn(BigDecimal.ZERO);
                            }
                    )
        ) {

            AdminController controller =
                    new AdminController();

            // Act

            controller.doGet(request, response);

            // Assert

            org.junit.jupiter.api.Assertions.assertNull(
                    admin.getPassword()
            );

            verify(session).setAttribute(
                    "loggedInUser",
                    admin
            );

            verify(request).setAttribute(
                    "currentUser",
                    admin
            );

            verify(dispatcher).forward(
                    request,
                    response
            );
        }
    }

}