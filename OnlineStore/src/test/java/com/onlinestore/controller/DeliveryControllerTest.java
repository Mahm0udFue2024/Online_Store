package com.onlinestore.controller;

import com.onlinestore.dao.OrderDAO;
import com.onlinestore.dao.ShipmentDAO;
import com.onlinestore.dao.UserDAO;

import com.onlinestore.model.Shipment;
import com.onlinestore.model.User;

import com.onlinestore.model.enums.DeliveryStatus;
import com.onlinestore.model.enums.Role;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletConfig;
import jakarta.servlet.ServletContext;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import org.mockito.MockedConstruction;

import java.sql.SQLException;
import java.util.List;

import static org.mockito.Mockito.*;

public class DeliveryControllerTest {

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

        DeliveryController controller =
                new DeliveryController();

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
    // TEST 2: SESSION WITHOUT LOGGED-IN USER
    // ==========================================

    @Test
    void testDashboardWithInvalidSession() throws Exception {

        // Arrange

        DeliveryController controller =
                new DeliveryController();

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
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
    // TEST 3: INVALID USER OBJECT
    // ==========================================

    @Test
    void testDashboardWithInvalidUser() throws Exception {

        // Arrange

        DeliveryController controller =
                new DeliveryController();

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn("Mahmoud");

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
    // TEST 4: CUSTOMER CANNOT ACCESS DELIVERY
    // ==========================================

    @Test
    void testCustomerCannotAccessDeliveryDashboard()
            throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setUsername("Mahmoud");
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        try (MockedConstruction<UserDAO> mockedDAO =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(10))
                                         .thenReturn(customer);
                             }
                     )) {

            DeliveryController controller =
                    new DeliveryController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Delivery access required."
            );
        }
    }

    // ==========================================
    // TEST 5: INACTIVE DELIVERY USER
    // ==========================================

    @Test
    void testInactiveDeliveryCannotAccessDashboard()
            throws Exception {

        // Arrange

        User deliveryUser = new User();

        deliveryUser.setId(20);
        deliveryUser.setUsername("Ahmed");
        deliveryUser.setRole(Role.DELIVERY);
        deliveryUser.setActive(false);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(deliveryUser);

        try (MockedConstruction<UserDAO> mockedDAO =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(deliveryUser);
                             }
                     )) {

            DeliveryController controller =
                    new DeliveryController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Delivery access required."
            );
        }
    }

    // ==========================================
    // TEST 6: USER DELETED FROM DATABASE
    // ==========================================

    @Test
    void testDeliveryUserDeletedFromDatabase()
            throws Exception {

        // Arrange

        User deliveryUser = new User();

        deliveryUser.setId(20);
        deliveryUser.setUsername("Ahmed");
        deliveryUser.setRole(Role.DELIVERY);
        deliveryUser.setActive(true);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(deliveryUser);

        try (MockedConstruction<UserDAO> mockedDAO =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(null);
                             }
                     )) {

            DeliveryController controller =
                    new DeliveryController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Delivery access required."
            );
        }
    }

    // ==========================================
    // TEST 7: DATABASE ERROR DURING LOGIN CHECK
    // ==========================================

    @Test
    void testDeliveryUserDatabaseError() throws Exception {

        // Arrange

        User deliveryUser = new User();

        deliveryUser.setId(20);
        deliveryUser.setUsername("Ahmed");
        deliveryUser.setRole(Role.DELIVERY);
        deliveryUser.setActive(true);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(deliveryUser);

        try (MockedConstruction<UserDAO> mockedDAO =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenThrow(
                                                 new SQLException(
                                                         "Database connection failed"
                                                 )
                                         );
                             }
                     )) {

            DeliveryController controller =
                    new DeliveryController();

            ServletConfig config = mock(ServletConfig.class);

            ServletContext servletContext =
                    mock(ServletContext.class);

            when(config.getServletContext())
                    .thenReturn(servletContext);

            controller.init(config);

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to verify account."
            );
        }
    }

    // ==========================================
    // TEST 8: ACTIVE DELIVERY USER
    // ==========================================

    @Test
    void testActiveDeliveryCanAccessDashboard()
            throws Exception {

        // Arrange

        User deliveryUser = new User();

        deliveryUser.setId(20);
        deliveryUser.setUsername("Ahmed");
        deliveryUser.setRole(Role.DELIVERY);
        deliveryUser.setActive(true);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(deliveryUser);

        when(request.getRequestDispatcher(
                "/views/delivery/dashboard.jsp"
        )).thenReturn(dispatcher);

        try (
            MockedConstruction<UserDAO> mockedUsers =
                    mockConstruction(
                            UserDAO.class,
                            (mock, context) -> {

                                when(mock.findById(20))
                                        .thenReturn(deliveryUser);
                            }
                    );

            MockedConstruction<ShipmentDAO> mockedShipments =
                    mockConstruction(
                            ShipmentDAO.class,
                            (mock, context) -> {

                                when(mock.findByDeliveryUser(20))
                                        .thenReturn(List.of());
                            }
                    )
        ) {

            DeliveryController controller =
                    new DeliveryController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(dispatcher).forward(request, response);

            verify(request).setAttribute(
                    "totalAssignedShipments",
                    0
            );

            verify(request).setAttribute(
                    "inTransitCount",
                    0
            );

            verify(request).setAttribute(
                    "deliveredCount",
                    0
            );
        }
    }

    // ==========================================
    // TEST 9: DISPLAY ASSIGNED SHIPMENTS
    // ==========================================

    @Test
    void testDashboardDisplaysAssignedShipments()
            throws Exception {

        // Arrange

        User deliveryUser = new User();

        deliveryUser.setId(20);
        deliveryUser.setUsername("Ahmed");
        deliveryUser.setRole(Role.DELIVERY);
        deliveryUser.setActive(true);

        Shipment shipment1 = mock(Shipment.class);

        Shipment shipment2 = mock(Shipment.class);

        when(shipment1.getOrderId())
                .thenReturn(101);

        when(shipment1.getStatus())
                .thenReturn(DeliveryStatus.PREPARING);

        when(shipment2.getOrderId())
                .thenReturn(102);

        when(shipment2.getStatus())
                .thenReturn(DeliveryStatus.IN_TRANSIT);

        List<Shipment> shipments =
                List.of(shipment1, shipment2);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(deliveryUser);

        when(request.getRequestDispatcher(
                "/views/delivery/dashboard.jsp"
        )).thenReturn(dispatcher);

        try (
            MockedConstruction<UserDAO> mockedUsers =
                    mockConstruction(
                            UserDAO.class,
                            (mock, context) -> {

                                when(mock.findById(20))
                                        .thenReturn(deliveryUser);
                            }
                    );

            MockedConstruction<ShipmentDAO> mockedShipments =
                    mockConstruction(
                            ShipmentDAO.class,
                            (mock, context) -> {

                                when(mock.findByDeliveryUser(20))
                                        .thenReturn(shipments);
                            }
                    );

            MockedConstruction<OrderDAO> mockedOrders =
                    mockConstruction(OrderDAO.class)
        ) {

            DeliveryController controller =
                    new DeliveryController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(request).setAttribute(
                    "totalAssignedShipments",
                    2
            );

            verify(request).setAttribute(
                    "inTransitCount",
                    1
            );

            verify(request).setAttribute(
                    "deliveredCount",
                    0
            );

            verify(request).setAttribute(
                    "shipments",
                    shipments
            );

            verify(dispatcher).forward(request, response);
        }
    }

    // ==========================================
    // TEST 10: INVALID DELIVERY ACTION
    // ==========================================

    @Test
    void testInvalidDeliveryAction() throws Exception {

        // Arrange

        User deliveryUser = new User();

        deliveryUser.setId(20);
        deliveryUser.setRole(Role.DELIVERY);
        deliveryUser.setActive(true);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(deliveryUser);

        when(request.getParameter("action"))
                .thenReturn("deleteOrder");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(deliveryUser);
                             }
                     )) {

            DeliveryController controller =
                    new DeliveryController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/delivery/dashboard"
                    + "?error=Invalid+delivery+action."
            );
        }
    }

    // ==========================================
    // TEST 11: INVALID SHIPMENT ID
    // ==========================================

    @Test
    void testInvalidShipmentId() throws Exception {

        // Arrange

        User deliveryUser = new User();

        deliveryUser.setId(20);
        deliveryUser.setRole(Role.DELIVERY);
        deliveryUser.setActive(true);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(deliveryUser);

        when(request.getParameter("action"))
                .thenReturn("updateStatus");

        when(request.getParameter("shipmentId"))
                .thenReturn("-5");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(deliveryUser);
                             }
                     )) {

            DeliveryController controller =
                    new DeliveryController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/delivery/dashboard"
                    + "?error=Invalid+shipment+ID."
            );
        }
    }

    // ==========================================
    // TEST 12: INVALID DELIVERY STATUS
    // ==========================================

    @Test
    void testInvalidDeliveryStatus() throws Exception {

        // Arrange

        User deliveryUser = new User();

        deliveryUser.setId(20);
        deliveryUser.setRole(Role.DELIVERY);
        deliveryUser.setActive(true);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(deliveryUser);

        when(request.getParameter("action"))
                .thenReturn("updateStatus");

        when(request.getParameter("shipmentId"))
                .thenReturn("15");

        when(request.getParameter("status"))
                .thenReturn("CANCELLED");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(deliveryUser);
                             }
                     )) {

            DeliveryController controller =
                    new DeliveryController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/delivery/dashboard"
                    + "?error=Invalid+delivery+status."
            );
        }
    }
}