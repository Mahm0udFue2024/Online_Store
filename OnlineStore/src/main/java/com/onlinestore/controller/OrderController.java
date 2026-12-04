package com.onlinestore.controller;

import com.onlinestore.dao.CartDAO;
import com.onlinestore.dao.OrderDAO;
import com.onlinestore.dao.PaymentDAO;
import com.onlinestore.dao.ShipmentDAO;
import com.onlinestore.dao.UserDAO;

import com.onlinestore.model.Cart;
import com.onlinestore.model.CartItem;
import com.onlinestore.model.Order;
import com.onlinestore.model.Payment;
import com.onlinestore.model.Shipment;
import com.onlinestore.model.User;

import com.onlinestore.model.enums.DeliveryStatus;
import com.onlinestore.model.enums.OrderStatus;
import com.onlinestore.model.enums.PaymentStatus;
import com.onlinestore.model.enums.Role;

import com.onlinestore.util.DemoCardValidator;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet(urlPatterns = {
        "/checkout",
        "/payment",
        "/orders",
        "/admin/orders"
})
public class OrderController extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final PaymentDAO paymentDAO = new PaymentDAO();
    private final ShipmentDAO shipmentDAO = new ShipmentDAO();
    private final CartDAO cartDAO = new CartDAO();
    private final UserDAO userDAO = new UserDAO();

    // ==========================================
    // GET REQUESTS
    // ==========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        String path = request.getServletPath();

        User user = authorizedUser(request, response, path);

        if (user == null) {
            return;
        }

        try {
            switch (path) {

                case "/checkout" ->
                        showCheckout(request, response, user);

                case "/payment" ->
                        showPayment(request, response, user);

                case "/orders" ->
                        showCustomerOrders(request, response, user);

                case "/admin/orders" ->
                        showAdminOrders(request, response);

                default ->
                        response.sendError(
                                HttpServletResponse.SC_NOT_FOUND
                        );
            }

        } catch (IllegalArgumentException ex) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    ex.getMessage()
            );

        } catch (SQLException ex) {

            throw new ServletException(
                    "Unable to load order information.",
                    ex
            );
        }
    }

    // ==========================================
    // POST REQUESTS
    // ==========================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        String path = request.getServletPath();

        User user = authorizedUser(request, response, path);

        if (user == null) {
            return;
        }

        String action = request.getParameter("action");

        try {

            switch (path) {

                case "/checkout" -> {

                    if (!"placeOrder".equals(action)) {

                        response.sendError(
                                HttpServletResponse.SC_BAD_REQUEST
                        );

                        return;
                    }

                    placeOrder(request, response, user);
                }

                case "/payment" -> {

                    if (!"pay".equals(action)) {

                        response.sendError(
                                HttpServletResponse.SC_BAD_REQUEST
                        );

                        return;
                    }

                    confirmPayment(request, response, user);
                }

                case "/admin/orders" -> {

                    if ("updateStatus".equals(action)) {

                        updateAdminOrderStatus(
                                request,
                                response
                        );

                    } else if ("assignDelivery".equals(action)) {

                        assignDeliveryPerson(
                                request,
                                response
                        );

                    } else {

                        response.sendError(
                                HttpServletResponse.SC_BAD_REQUEST
                        );
                    }
                }

                default ->
                        response.sendError(
                                HttpServletResponse.SC_METHOD_NOT_ALLOWED
                        );
            }

        } catch (IllegalArgumentException ex) {

            redirect(
                    request,
                    response,
                    errorRedirectPath(request, path),
                    "error",
                    ex.getMessage()
            );

        } catch (SQLException ex) {

            getServletContext().log(
                    "Order operation failed",
                    ex
            );

            redirect(
                    request,
                    response,
                    errorRedirectPath(request, path),
                    "error",
                    "The operation could not be completed. "
                    + "Check the order status and try again."
            );
        }
    }

    // ==========================================
    // ERROR REDIRECT
    // ==========================================

    private String errorRedirectPath(
            HttpServletRequest request,
            String path
    ) {

        if ("/admin/orders".equals(path)) {
            return "/admin/orders";
        }

        if ("/checkout".equals(path)) {
            return "/checkout";
        }

        if ("/payment".equals(path)) {

            String rawId = request.getParameter("orderId");

            if (rawId != null && rawId.matches("[0-9]+")) {

                try {

                    int id = Integer.parseInt(rawId);

                    if (id > 0) {
                        return "/payment?orderId=" + id;
                    }

                } catch (NumberFormatException ignored) {
                    // Invalid ID.
                }
            }
        }

        return "/orders";
    }

    // ==========================================
    // AUTHORIZATION
    // ==========================================

    private User authorizedUser(
            HttpServletRequest request,
            HttpServletResponse response,
            String path
    ) throws IOException, ServletException {

        HttpSession session = request.getSession(false);

        Object sessionValue = session == null
                ? null
                : session.getAttribute("loggedInUser");

        if (!(sessionValue instanceof User sessionUser)) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return null;
        }

        try {

            User current = userDAO.findById(
                    sessionUser.getId()
            );

            if (current == null || !current.isActive()) {

                session.invalidate();

                response.sendRedirect(
                        request.getContextPath() + "/login"
                );

                return null;
            }

            Role role = current.getRole();

            boolean adminPath =
                    "/admin/orders".equals(path);

            boolean permitted = adminPath
                    ? role == Role.ADMIN || role == Role.MANAGER
                    : role == Role.CUSTOMER;

            if (!permitted) {

                response.sendError(
                        HttpServletResponse.SC_FORBIDDEN
                );

                return null;
            }

            return current;

        } catch (SQLException ex) {

            throw new ServletException(
                    "Unable to validate user access.",
                    ex
            );
        }
    }

    // ==========================================
    // CHECKOUT
    // ==========================================

    private void showCheckout(
            HttpServletRequest request,
            HttpServletResponse response,
            User user
    ) throws SQLException, ServletException, IOException {

        Cart cart = cartDAO.getOrCreateCart(user.getId());

        List<CartItem> items =
                cartDAO.getItems(cart.getId());

        Map<Integer, String> names = new HashMap<>();
        Map<Integer, BigDecimal> prices = new HashMap<>();

        BigDecimal total = BigDecimal.ZERO;

        for (CartItem item : items) {

            names.put(
                    item.getProductId(),
                    item.getProductName()
            );

            prices.put(
                    item.getProductId(),
                    item.getPrice()
            );

            total = total.add(item.calculateSubtotal());
        }

        request.setAttribute("cartItems", items);
        request.setAttribute("productNames", names);
        request.setAttribute("productPrices", prices);
        request.setAttribute("cartTotal", total);

        request.getRequestDispatcher(
                "/views/customer/checkout.jsp"
        ).forward(request, response);
    }

    private void placeOrder(
            HttpServletRequest request,
            HttpServletResponse response,
            User user
    ) throws SQLException, IOException {

        String address =
                request.getParameter("shippingAddress");

        String method =
                request.getParameter("paymentMethod");

        if (address == null
                || address.isBlank()
                || address.trim().length() > 500) {

            throw new IllegalArgumentException(
                    "Enter a valid shipping address "
                    + "(max 500 characters)."
            );
        }

        if (!"CARD".equals(method)
                && !"CASH_ON_DELIVERY".equals(method)) {

            throw new IllegalArgumentException(
                    "Choose a valid payment method."
            );
        }

        Order order = orderDAO.createOrder(
                user.getId(),
                address.trim(),
                method,
                PaymentStatus.PENDING
        );

        redirect(
                request,
                response,
                "/payment?orderId=" + order.getId(),
                "message",
                "Order placed successfully."
        );
    }

    // ==========================================
    // PAYMENT
    // ==========================================

    private void showPayment(
            HttpServletRequest request,
            HttpServletResponse response,
            User user
    ) throws SQLException, ServletException, IOException {

        int orderId = positiveId(
                request.getParameter("orderId")
        );

        Order order = orderDAO.findById(orderId);

        if (order == null
                || order.getUserId() != user.getId()) {

            response.sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );

            return;
        }

        Payment payment =
                paymentDAO.findByOrderId(orderId);

        request.setAttribute("order", order);
        request.setAttribute("payment", payment);

        request.getRequestDispatcher(
                "/views/customer/payment.jsp"
        ).forward(request, response);
    }

    private void confirmPayment(
            HttpServletRequest request,
            HttpServletResponse response,
            User user
    ) throws SQLException, IOException {

        int orderId = positiveId(
                request.getParameter("orderId")
        );

        Order order = orderDAO.findById(orderId);

        if (order == null
                || order.getUserId() != user.getId()) {

            response.sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );

            return;
        }

        Payment payment =
                paymentDAO.findByOrderId(orderId);

        if (payment == null) {

            throw new IllegalArgumentException(
                    "Payment information is unavailable."
            );
        }

        if (!"CARD".equals(payment.getMethod())) {

            throw new IllegalArgumentException(
                    "This order does not use card payment."
            );
        }

        if (order.getStatus() != OrderStatus.PENDING
                || payment.getStatus() != PaymentStatus.PENDING) {

            throw new IllegalArgumentException(
                    "This order is not awaiting payment."
            );
        }

        String cardHolder =
                request.getParameter("cardHolder");

        String cardNumber =
                request.getParameter("cardNumber");

        String expiryMonth =
                request.getParameter("expiryMonth");

        String expiryYear =
                request.getParameter("expiryYear");

        String cvv =
                request.getParameter("cvv");

        if (cardNumber != null) {

            cardNumber = cardNumber.replaceAll(
                    "[ -]",
                    ""
            );
        }

        // Demo validation only.
        // No real card verification or money transfer.
        DemoCardValidator.validate(
                cardHolder,
                cardNumber,
                expiryMonth,
                expiryYear,
                cvv
        );

        boolean paid = orderDAO.confirmDemoPayment(
                orderId,
                user.getId()
        );

        if (!paid) {

            response.sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );

            return;
        }

        redirect(
                request,
                response,
                "/payment?orderId=" + orderId,
                "message",
                "Demo payment completed successfully."
        );
    }

    // ==========================================
    // CUSTOMER ORDERS
    // ==========================================

    private void showCustomerOrders(
            HttpServletRequest request,
            HttpServletResponse response,
            User user
    ) throws SQLException, ServletException, IOException {

        List<Order> orders =
                orderDAO.findByUser(user.getId());

        request.setAttribute("orders", orders);
        request.setAttribute("totalOrders", orders.size());

        request.setAttribute(
                "pendingOrders",
                countStatus(orders, OrderStatus.PENDING)
        );

        request.setAttribute(
                "deliveredOrders",
                countStatus(orders, OrderStatus.DELIVERED)
        );

        populateStatusMaps(request, orders);

        if ("view".equals(request.getParameter("action"))) {

            int orderId;

            try {

                orderId = positiveId(
                        request.getParameter("id")
                );

            } catch (IllegalArgumentException ex) {

                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST
                );

                return;
            }

            Order selected = orderDAO.findById(orderId);

            if (selected == null
                    || selected.getUserId() != user.getId()) {

                response.sendError(
                        HttpServletResponse.SC_NOT_FOUND
                );

                return;
            }

            request.setAttribute("selectedOrder", selected);

            request.setAttribute(
                    "selectedOrderItems",
                    selected.getItems()
            );
        }

        request.getRequestDispatcher(
                "/views/customer/order-history.jsp"
        ).forward(request, response);
    }

    // ==========================================
    // ADMIN ORDER MANAGEMENT
    // ==========================================

    private void showAdminOrders(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws SQLException, ServletException, IOException {

        List<Order> allOrders = orderDAO.findAll();
        List<Order> filtered = new ArrayList<>();

        String search = request.getParameter("search");
        String statusText = request.getParameter("status");

        Integer searchId = null;
        OrderStatus statusFilter = null;

        try {

            if (search != null && !search.isBlank()) {
                searchId = positiveId(search);
            }

            if (statusText != null && !statusText.isBlank()) {
                statusFilter = OrderStatus.valueOf(statusText);
            }

        } catch (IllegalArgumentException ex) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid order filter."
            );

            return;
        }

        for (Order order : allOrders) {

            if (searchId != null && order.getId() != searchId) {
                continue;
            }

            if (statusFilter != null
                    && order.getStatus() != statusFilter) {
                continue;
            }

            filtered.add(order);
        }

        request.setAttribute("orders", filtered);
        request.setAttribute("totalOrders", allOrders.size());

        request.setAttribute(
                "pendingOrders",
                countStatus(allOrders, OrderStatus.PENDING)
        );

        request.setAttribute(
                "deliveredOrders",
                countStatus(allOrders, OrderStatus.DELIVERED)
        );

        populateStatusMaps(request, filtered);

        // NEW: Get all active delivery employees.
        List<User> deliveryPeople = new ArrayList<>();

        for (User employee : userDAO.findByRole(Role.DELIVERY)) {

            if (employee.isActive()) {
                deliveryPeople.add(employee);
            }
        }

        request.setAttribute(
                "deliveryPeople",
                deliveryPeople
        );

        // NEW: Shipment information for each order.
        Map<Integer, Shipment> orderShipments =
                new HashMap<>();

        for (Order order : filtered) {

            Shipment shipment =
                    shipmentDAO.findByOrderId(order.getId());

            if (shipment != null) {

                orderShipments.put(
                        order.getId(),
                        shipment
                );
            }
        }

        request.setAttribute(
                "orderShipments",
                orderShipments
        );

        Map<Integer, String> customerNames =
                new HashMap<>();

        for (Order order : filtered) {

            if (!customerNames.containsKey(order.getUserId())) {

                User customer =
                        userDAO.findById(order.getUserId());

                customerNames.put(
                        order.getUserId(),
                        customer == null
                                ? "Unknown Customer"
                                : customer.getUsername()
                );
            }
        }

        if ("view".equals(request.getParameter("action"))) {

            int orderId;

            try {

                orderId = positiveId(
                        request.getParameter("id")
                );

            } catch (IllegalArgumentException ex) {

                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST
                );

                return;
            }

            Order selected = orderDAO.findById(orderId);

            if (selected == null) {

                response.sendError(
                        HttpServletResponse.SC_NOT_FOUND
                );

                return;
            }

            request.setAttribute("selectedOrder", selected);

            request.setAttribute(
                    "selectedOrderItems",
                    selected.getItems()
            );

            if (!customerNames.containsKey(selected.getUserId())) {

                User customer =
                        userDAO.findById(selected.getUserId());

                customerNames.put(
                        selected.getUserId(),
                        customer == null
                                ? "Unknown Customer"
                                : customer.getUsername()
                );
            }

            // Include shipment for selected order.
            Shipment selectedShipment =
                    shipmentDAO.findByOrderId(orderId);

            request.setAttribute(
                    "selectedShipment",
                    selectedShipment
            );
        }

        request.setAttribute(
                "customerNames",
                customerNames
        );

        request.getRequestDispatcher(
                "/views/admin/order-management.jsp"
        ).forward(request, response);
    }

    // ==========================================
    // NEW: ASSIGN DELIVERY PERSON
    // ==========================================

    /**
     * Assign an eligible order to an active delivery employee.
     *
     * CARD:
     *     Order must be PAID.
     *
     * CASH_ON_DELIVERY:
     *     Order may be PENDING with a PENDING payment.
     *
     * Shipment:
     *     Must be new or still PREPARING.
     */
    private void assignDeliveryPerson(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws SQLException, IOException {

        int orderId = positiveId(
                request.getParameter("orderId")
        );

        int deliveryUserId = positiveId(
                request.getParameter("deliveryUserId")
        );

        // 1. Validate order.
        Order order = orderDAO.findById(orderId);

        if (order == null) {

            throw new IllegalArgumentException(
                    "Order not found."
            );
        }

        // 2. Validate delivery employee.
        User deliveryUser =
                userDAO.findById(deliveryUserId);

        if (deliveryUser == null
                || !deliveryUser.isActive()
                || deliveryUser.getRole() != Role.DELIVERY) {

            throw new IllegalArgumentException(
                    "Select an active delivery employee."
            );
        }

        // 3. Validate payment.
        Payment payment =
                paymentDAO.findByOrderId(orderId);

        if (payment == null) {

            throw new IllegalArgumentException(
                    "Payment record is missing."
            );
        }

        boolean paidCardOrder =
                "CARD".equals(payment.getMethod())
                && payment.getStatus() == PaymentStatus.PAID
                && order.getStatus() == OrderStatus.PAID;

        boolean pendingCashOrder =
                "CASH_ON_DELIVERY".equals(payment.getMethod())
                && payment.getStatus() == PaymentStatus.PENDING
                && order.getStatus() == OrderStatus.PENDING;

        if (!paidCardOrder && !pendingCashOrder) {

            throw new IllegalArgumentException(
                    "This order is not ready for delivery assignment."
            );
        }

        // 4. Check existing shipment.
        Shipment shipment =
                shipmentDAO.findByOrderId(orderId);

        if (shipment == null) {

            // 5. Create a new shipment.
            Shipment newShipment = new Shipment();

            newShipment.setOrderId(orderId);

            newShipment.setDeliveryUserId(
                    deliveryUserId
            );

            newShipment.setCarrier(
                    "OnlineStore Delivery"
            );

            newShipment.setTrackingNumber(
                    "OS-" + orderId
            );

            newShipment.setStatus(
                    DeliveryStatus.PREPARING
            );

            boolean created =
                    shipmentDAO.save(newShipment);

            if (!created) {

                throw new SQLException(
                        "Unable to create shipment."
                );
            }

        } else {

            // 6. Reassignment is allowed only while preparing.
            if (shipment.getStatus() != DeliveryStatus.PREPARING) {

                throw new IllegalArgumentException(
                        "Only preparing shipments can be reassigned."
                );
            }

            boolean assigned =
                    shipmentDAO.assignDeliveryPerson(
                            shipment.getId(),
                            deliveryUserId
                    );

            if (!assigned) {

                throw new SQLException(
                        "Unable to assign delivery employee."
                );
            }
        }

        // 7. Return to admin orders.
        redirect(
                request,
                response,
                "/admin/orders",
                "message",
                "Order assigned to delivery employee successfully."
        );
    }

    // ==========================================
    // UPDATE ADMIN ORDER STATUS
    // ==========================================

    private void updateAdminOrderStatus(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws SQLException, IOException {

        int orderId = positiveId(
                request.getParameter("orderId")
        );

        String statusText =
                request.getParameter("status");

        OrderStatus requested;

        try {

            requested = OrderStatus.valueOf(
                    statusText == null ? "" : statusText
            );

        } catch (IllegalArgumentException ex) {

            throw new IllegalArgumentException(
                    "Invalid order status."
            );
        }

        Order current = orderDAO.findById(orderId);

        if (current == null) {

            response.sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );

            return;
        }

        if (requested == current.getStatus()) {

            redirect(
                    request,
                    response,
                    "/admin/orders",
                    "message",
                    "Order status is unchanged."
            );

            return;
        }

        if (requested == OrderStatus.PAID
                || requested == OrderStatus.DELIVERED
                || requested == OrderStatus.PENDING) {

            throw new IllegalArgumentException(
                    "This status cannot be set manually. "
                    + "Use payment or delivery confirmation."
            );
        }

        if (requested == OrderStatus.SHIPPED) {

            Shipment shipment =
                    shipmentDAO.findByOrderId(orderId);

            if (shipment == null
                    || shipment.getStatus() == null
                    || shipment.getStatus() != DeliveryStatus.IN_TRANSIT) {

                throw new IllegalArgumentException(
                    "A shipment must be in transit before "
                    + "the order can be marked shipped."
                );
            }
        }

        boolean updated = orderDAO.updateStatus(
                orderId,
                requested
        );

        if (!updated) {

            throw new IllegalArgumentException(
                    "Order was not found or could not be updated."
            );
        }

        redirect(
                request,
                response,
                "/admin/orders",
                "message",
                "Order status updated."
        );
    }

    // ==========================================
    // STATUS MAPS
    // ==========================================

    private void populateStatusMaps(
            HttpServletRequest request,
            List<Order> orders
    ) throws SQLException {

        Map<Integer, String> paymentStatuses =
                new HashMap<>();

        Map<Integer, String> paymentMethods =
                new HashMap<>();

        Map<Integer, String> shipmentStatuses =
                new HashMap<>();

        for (Order order : orders) {

            Payment payment =
                    paymentDAO.findByOrderId(order.getId());

            Shipment shipment =
                    shipmentDAO.findByOrderId(order.getId());

            if (payment != null) {

                paymentStatuses.put(
                        order.getId(),
                        payment.getStatus().name()
                );

                paymentMethods.put(
                        order.getId(),
                        payment.getMethod()
                );
            }

            if (shipment != null
                    && shipment.getStatus() != null) {

                shipmentStatuses.put(
                        order.getId(),
                        shipment.getStatus().name()
                );
            }
        }

        request.setAttribute(
                "paymentStatuses",
                paymentStatuses
        );

        request.setAttribute(
                "paymentMethods",
                paymentMethods
        );

        request.setAttribute(
                "shipmentStatuses",
                shipmentStatuses
        );
    }

    // ==========================================
    // COUNT ORDERS BY STATUS
    // ==========================================

    private int countStatus(
            List<Order> orders,
            OrderStatus status
    ) {

        int count = 0;

        for (Order order : orders) {

            if (order.getStatus() == status) {
                count++;
            }
        }

        return count;
    }

    // ==========================================
    // VALIDATE POSITIVE ID
    // ==========================================

    private int positiveId(String raw) {

        if (raw == null
                || !raw.matches("[0-9]+")) {

            throw new IllegalArgumentException(
                    "A valid positive ID is required."
            );
        }

        try {

            int value = Integer.parseInt(raw);

            if (value > 0) {
                return value;
            }

        } catch (NumberFormatException ignored) {
            // Reject invalid IDs.
        }

        throw new IllegalArgumentException(
                "A valid positive ID is required."
        );
    }

    // ==========================================
    // REDIRECT WITH MESSAGE
    // ==========================================

    private void redirect(
            HttpServletRequest request,
            HttpServletResponse response,
            String path,
            String type,
            String message
    ) throws IOException {

        String separator =
                path.contains("?") ? "&" : "?";

        String encoded = URLEncoder.encode(
                message,
                StandardCharsets.UTF_8
        );

        response.sendRedirect(
                request.getContextPath()
                + path
                + separator
                + type
                + "="
                + encoded
        );
    }
}