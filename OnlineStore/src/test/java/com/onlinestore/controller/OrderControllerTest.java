package com.onlinestore.controller;

import com.onlinestore.dao.CartDAO;
import com.onlinestore.dao.OrderDAO;
import com.onlinestore.dao.PaymentDAO;
import com.onlinestore.dao.ShipmentDAO;
import com.onlinestore.dao.UserDAO;

import com.onlinestore.model.Order;
import com.onlinestore.model.Payment;
import com.onlinestore.model.Shipment;
import com.onlinestore.model.User;

import com.onlinestore.model.enums.OrderStatus;
import com.onlinestore.model.enums.PaymentStatus;
import com.onlinestore.model.enums.Role;
import com.onlinestore.model.enums.DeliveryStatus;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import org.mockito.MockedConstruction;

import java.util.List;

import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.*;

public class OrderControllerTest {

    private HttpServletRequest request;
    private HttpServletResponse response;
    private HttpSession session;

    // ==========================================
    // SETUP
    // ==========================================

    @BeforeEach
    void setUp() {

        request = mock(HttpServletRequest.class);

        response = mock(HttpServletResponse.class);

        session = mock(HttpSession.class);
    }

    // ==========================================
    // TEST 1: CHECKOUT WITHOUT LOGIN
    // ==========================================

    @Test
    void testCheckoutWithoutLogin() throws Exception {

        // Arrange

        OrderController controller =
                new OrderController();

        when(request.getServletPath())
                .thenReturn("/checkout");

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
    // TEST 2: ADMIN CANNOT ACCESS CHECKOUT
    // ==========================================

    @Test
    void testAdminCannotAccessCheckout() throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/checkout");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(10))
                                         .thenReturn(admin);
                             }
                     )) {

            OrderController controller =
                    new OrderController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_FORBIDDEN
            );
        }
    }

    // ==========================================
    // TEST 3: INACTIVE CUSTOMER
    // ==========================================

    @Test
    void testInactiveCustomerCannotCheckout()
            throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(false);

        when(request.getServletPath())
                .thenReturn("/checkout");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(10))
                                         .thenReturn(customer);
                             }
                     )) {

            OrderController controller =
                    new OrderController();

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
    // TEST 4: USER DELETED FROM DATABASE
    // ==========================================

    @Test
    void testDeletedCustomerCannotCheckout()
            throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getServletPath())
                .thenReturn("/checkout");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(10))
                                         .thenReturn(null);
                             }
                     )) {

            OrderController controller =
                    new OrderController();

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
    // TEST 5: CUSTOMER CANNOT ACCESS ADMIN ORDERS
    // ==========================================

    @Test
    void testCustomerCannotAccessAdminOrders()
            throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/orders");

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

            OrderController controller =
                    new OrderController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_FORBIDDEN
            );
        }
    }

    // ==========================================
    // TEST 6: INVALID CHECKOUT ACTION
    // ==========================================

    @Test
    void testInvalidCheckoutAction() throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getServletPath())
                .thenReturn("/checkout");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("cancelOrder");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(10))
                                         .thenReturn(customer);
                             }
                     )) {

            OrderController controller =
                    new OrderController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_BAD_REQUEST
            );
        }
    }

    // ==========================================
    // TEST 7: EMPTY SHIPPING ADDRESS
    // ==========================================

    @Test
    void testPlaceOrderWithEmptyAddress()
            throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getServletPath())
                .thenReturn("/checkout");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("placeOrder");

        when(request.getParameter("shippingAddress"))
                .thenReturn("");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(10))
                                         .thenReturn(customer);
                             }
                     )) {

            OrderController controller =
                    new OrderController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/checkout"
                    + "?error=Enter+a+valid+shipping+address+"
                    + "%28max+500+characters%29."
            );
        }
    }

    // ==========================================
    // TEST 8: INVALID PAYMENT METHOD
    // ==========================================

    @Test
    void testPlaceOrderWithInvalidPaymentMethod()
            throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getServletPath())
                .thenReturn("/checkout");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("placeOrder");

        when(request.getParameter("shippingAddress"))
                .thenReturn("Cairo, Egypt");

        when(request.getParameter("paymentMethod"))
                .thenReturn("CRYPTO");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(10))
                                         .thenReturn(customer);
                             }
                     )) {

            OrderController controller =
                    new OrderController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/checkout"
                    + "?error=Choose+a+valid+payment+method."
            );
        }
    }

    // ==========================================
    // TEST 9: PLACE ORDER SUCCESSFULLY
    // ==========================================

    @Test
    void testPlaceOrderSuccessfully() throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        Order order = mock(Order.class);

        when(order.getId())
                .thenReturn(100);

        when(request.getServletPath())
                .thenReturn("/checkout");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("placeOrder");

        when(request.getParameter("shippingAddress"))
                .thenReturn("Cairo, Egypt");

        when(request.getParameter("paymentMethod"))
                .thenReturn("CARD");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (
            MockedConstruction<UserDAO> mockedUsers =
                    mockConstruction(
                            UserDAO.class,
                            (mock, context) -> {

                                when(mock.findById(10))
                                        .thenReturn(customer);
                            }
                    );

            MockedConstruction<OrderDAO> mockedOrders =
                    mockConstruction(
                            OrderDAO.class,
                            (mock, context) -> {

                                when(mock.createOrder(
                                        eq(10),
                                        eq("Cairo, Egypt"),
                                        eq("CARD"),
                                        eq(PaymentStatus.PENDING)
                                )).thenReturn(order);
                            }
                    )
        ) {

            OrderController controller =
                    new OrderController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedOrders.constructed().get(0)
            ).createOrder(
                    10,
                    "Cairo, Egypt",
                    "CARD",
                    PaymentStatus.PENDING
            );

            verify(response).sendRedirect(
                    "/OnlineStore/payment?orderId=100"
                    + "&message=Order+placed+successfully."
            );
        }
    }

    // ==========================================
    // TEST 10: INVALID PAYMENT ORDER ID
    // ==========================================

    @Test
    void testPaymentWithInvalidOrderId()
            throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getServletPath())
                .thenReturn("/payment");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("orderId"))
                .thenReturn("abc");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(10))
                                         .thenReturn(customer);
                             }
                     )) {

            OrderController controller =
                    new OrderController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "A valid positive ID is required."
            );
        }
    }

    // ==========================================
    // TEST 11: PAYMENT ORDER NOT FOUND
    // ==========================================

    @Test
    void testPaymentOrderNotFound() throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getServletPath())
                .thenReturn("/payment");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("orderId"))
                .thenReturn("9999");

        try (
            MockedConstruction<UserDAO> mockedUsers =
                    mockConstruction(
                            UserDAO.class,
                            (mock, context) -> {

                                when(mock.findById(10))
                                        .thenReturn(customer);
                            }
                    );

            MockedConstruction<OrderDAO> mockedOrders =
                    mockConstruction(
                            OrderDAO.class,
                            (mock, context) -> {

                                when(mock.findById(9999))
                                        .thenReturn(null);
                            }
                    )
        ) {

            OrderController controller =
                    new OrderController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );
        }
    }

    // ==========================================
    // TEST 12: CUSTOMER CANNOT VIEW ANOTHER ORDER
    // ==========================================

    @Test
    void testCustomerCannotViewAnotherOrderPayment()
            throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        Order anotherOrder = mock(Order.class);

        when(anotherOrder.getUserId())
                .thenReturn(99);

        when(request.getServletPath())
                .thenReturn("/payment");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("orderId"))
                .thenReturn("15");

        try (
            MockedConstruction<UserDAO> mockedUsers =
                    mockConstruction(
                            UserDAO.class,
                            (mock, context) -> {

                                when(mock.findById(10))
                                        .thenReturn(customer);
                            }
                    );

            MockedConstruction<OrderDAO> mockedOrders =
                    mockConstruction(
                            OrderDAO.class,
                            (mock, context) -> {

                                when(mock.findById(15))
                                        .thenReturn(anotherOrder);
                            }
                    )
        ) {

            OrderController controller =
                    new OrderController();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );
        }
    }

    // ==========================================
    // TEST 13: INVALID PAYMENT ACTION
    // ==========================================

    @Test
    void testInvalidPaymentAction() throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);

        when(request.getServletPath())
                .thenReturn("/payment");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("refund");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(10))
                                         .thenReturn(customer);
                             }
                     )) {

            OrderController controller =
                    new OrderController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_BAD_REQUEST
            );
        }
    }

    // ==========================================
    // TEST 14: ADMIN INVALID ORDER ACTION
    // ==========================================

    @Test
    void testInvalidAdminOrderAction() throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/orders");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("duplicateOrder");

        try (MockedConstruction<UserDAO> mockedUsers =
                     mockConstruction(
                             UserDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(20))
                                         .thenReturn(admin);
                             }
                     )) {

            OrderController controller =
                    new OrderController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendError(
                    HttpServletResponse.SC_BAD_REQUEST
            );
        }
    }

    // ==========================================
    // TEST 15: INVALID DELIVERY EMPLOYEE ID
    // ==========================================

    @Test
    void testAssignDeliveryWithInvalidEmployeeId()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/orders");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("assignDelivery");

        when(request.getParameter("orderId"))
                .thenReturn("100");

        when(request.getParameter("deliveryUserId"))
                .thenReturn("-5");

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

            OrderController controller =
                    new OrderController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/orders"
                    + "?error=A+valid+positive+ID+is+required."
            );
        }
    }

    // ==========================================
    // TEST 16: ASSIGN DELIVERY TO MISSING ORDER
    // ==========================================

    @Test
    void testAssignDeliveryToMissingOrder()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/orders");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("assignDelivery");

        when(request.getParameter("orderId"))
                .thenReturn("9999");

        when(request.getParameter("deliveryUserId"))
                .thenReturn("30");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (
            MockedConstruction<UserDAO> mockedUsers =
                    mockConstruction(
                            UserDAO.class,
                            (mock, context) -> {

                                when(mock.findById(20))
                                        .thenReturn(admin);
                            }
                    );

            MockedConstruction<OrderDAO> mockedOrders =
                    mockConstruction(
                            OrderDAO.class,
                            (mock, context) -> {

                                when(mock.findById(9999))
                                        .thenReturn(null);
                            }
                    )
        ) {

            OrderController controller =
                    new OrderController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/orders"
                    + "?error=Order+not+found."
            );
        }
    }

    // ==========================================
    // TEST 17: SUCCESSFUL DELIVERY ASSIGNMENT
    // ==========================================

    @Test
    void testAssignDeliverySuccessfully()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        User deliveryUser = new User();

        deliveryUser.setId(30);
        deliveryUser.setRole(Role.DELIVERY);
        deliveryUser.setActive(true);

        Order order = mock(Order.class);

        when(order.getStatus())
                .thenReturn(OrderStatus.PAID);

        Payment payment = mock(Payment.class);

        when(payment.getMethod())
                .thenReturn("CARD");

        when(payment.getStatus())
                .thenReturn(PaymentStatus.PAID);

        when(request.getServletPath())
                .thenReturn("/admin/orders");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("assignDelivery");

        when(request.getParameter("orderId"))
                .thenReturn("100");

        when(request.getParameter("deliveryUserId"))
                .thenReturn("30");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (
            MockedConstruction<UserDAO> mockedUsers =
                    mockConstruction(
                            UserDAO.class,
                            (mock, context) -> {

                                when(mock.findById(20))
                                        .thenReturn(admin);

                                when(mock.findById(30))
                                        .thenReturn(deliveryUser);
                            }
                    );

            MockedConstruction<OrderDAO> mockedOrders =
                    mockConstruction(
                            OrderDAO.class,
                            (mock, context) -> {

                                when(mock.findById(100))
                                        .thenReturn(order);
                            }
                    );

            MockedConstruction<PaymentDAO> mockedPayments =
                    mockConstruction(
                            PaymentDAO.class,
                            (mock, context) -> {

                                when(mock.findByOrderId(100))
                                        .thenReturn(payment);
                            }
                    );

            MockedConstruction<ShipmentDAO> mockedShipments =
                    mockConstruction(
                            ShipmentDAO.class,
                            (mock, context) -> {

                                when(mock.findByOrderId(100))
                                        .thenReturn(null);

                                when(mock.save(any(Shipment.class)))
                                        .thenReturn(true);
                            }
                    )
        ) {

            OrderController controller =
                    new OrderController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedShipments.constructed().get(0)
            ).save(argThat(shipment ->
                    shipment.getOrderId() == 100
                    && Integer.valueOf(30).equals(
                            shipment.getDeliveryUserId()
                    )
                    && shipment.getStatus()
                            == DeliveryStatus.PREPARING
            ));

            verify(response).sendRedirect(
                    "/OnlineStore/admin/orders"
                    + "?message=Order+assigned+to+delivery+employee+successfully."
            );
        }
    }

    // ==========================================
    // TEST 18: INVALID ADMIN ORDER STATUS
    // ==========================================

    @Test
    void testInvalidAdminOrderStatus()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(20);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);

        when(request.getServletPath())
                .thenReturn("/admin/orders");

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("updateStatus");

        when(request.getParameter("orderId"))
                .thenReturn("100");

        when(request.getParameter("status"))
                .thenReturn("UNKNOWN");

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

            OrderController controller =
                    new OrderController();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/orders"
                    + "?error=Invalid+order+status."
            );
        }
    }
}