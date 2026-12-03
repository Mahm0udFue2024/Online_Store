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
import com.onlinestore.model.enums.OrderStatus;
import com.onlinestore.model.enums.PaymentStatus;
import com.onlinestore.model.enums.Role;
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

/**
 * Coordinates customer checkout, demo card payment, order history,
 * and administrative order management.
 *
 * All monetary changes and stock reservation happen in OrderDAO.
 * The controller never trusts a client-supplied price or user ID.
 */
@WebServlet(urlPatterns = {"/checkout", "/payment", "/orders", "/admin/orders"})
public class OrderController extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final PaymentDAO paymentDAO = new PaymentDAO();
    private final ShipmentDAO shipmentDAO = new ShipmentDAO();
    private final CartDAO cartDAO = new CartDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        User user = authorizedUser(request, response, path);
        if (user == null) return;

        try {
            switch (path) {
                case "/checkout" -> showCheckout(request, response, user);
                case "/payment" -> showPayment(request, response, user);
                case "/orders" -> showCustomerOrders(request, response, user);
                case "/admin/orders" -> showAdminOrders(request, response);
                default -> response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (IllegalArgumentException ex) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, ex.getMessage());
        } catch (SQLException ex) {
            throw new ServletException("Unable to load order information.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        User user = authorizedUser(request, response, path);
        if (user == null) return;

        String action = request.getParameter("action");
        try {
            switch (path) {
                case "/checkout" -> {
                    if (!"placeOrder".equals(action)) {
                        response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                        return;
                    }
                    placeOrder(request, response, user);
                }
                case "/payment" -> {
                    if (!"pay".equals(action)) {
                        response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                        return;
                    }
                    confirmPayment(request, response, user);
                }
                case "/admin/orders" -> {
                    if (!"updateStatus".equals(action)) {
                        response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                        return;
                    }
                    updateAdminOrderStatus(request, response);
                }
                default -> response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
            }
        } catch (IllegalArgumentException ex) {
            String redirect = path.equals("/admin/orders") ? "/admin/orders"
                    : path.equals("/payment") ? "/orders" : "/checkout";
            redirect(request, response, redirect, "error", ex.getMessage());
        } catch (SQLException ex) {
            // Database exception messages can contain internal details. Do not display them.
            getServletContext().log("Order operation failed", ex);
            String redirect = path.equals("/admin/orders") ? "/admin/orders"
                    : path.equals("/payment") ? "/orders" : "/checkout";
            redirect(request, response, redirect, "error",
                    "The operation could not be completed. Check the order status and try again.");
        }
    }

    /**
     * A session role is checked for navigation; the database record is
     * also checked so an account deactivated after login loses access.
     */
    private User authorizedUser(HttpServletRequest request, HttpServletResponse response,
                                String path) throws IOException, ServletException {
        HttpSession session = request.getSession(false);
        Object sessionValue = session == null ? null : session.getAttribute("loggedInUser");
        if (!(sessionValue instanceof User sessionUser)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return null;
        }
        try {
            User current = userDAO.findById(sessionUser.getId());
            if (current == null || !current.isActive()) {
                session.invalidate();
                response.sendRedirect(request.getContextPath() + "/login");
                return null;
            }
            Role role = current.getRole();
            boolean adminPath = "/admin/orders".equals(path);
            boolean permitted = adminPath
                    ? (role == Role.ADMIN || role == Role.MANAGER)
                    : role == Role.CUSTOMER;
            if (!permitted) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return null;
            }
            return current;
        } catch (SQLException ex) {
            throw new ServletException("Unable to validate user access.", ex);
        }
    }

    /** Rebuild the checkout summary from the current user's cart. */
    private void showCheckout(HttpServletRequest request, HttpServletResponse response,
                              User user) throws SQLException, ServletException, IOException {
        Cart cart = cartDAO.getOrCreateCart(user.getId());
        List<CartItem> items = cartDAO.getItems(cart.getId());
        Map<Integer, String> names = new HashMap<>();
        Map<Integer, BigDecimal> prices = new HashMap<>();
        BigDecimal total = BigDecimal.ZERO;
        for (CartItem item : items) {
            names.put(item.getProductId(), item.getProductName());
            prices.put(item.getProductId(), item.getPrice());
            total = total.add(item.calculateSubtotal());
        }
        request.setAttribute("cartItems", items);
        request.setAttribute("productNames", names);
        request.setAttribute("productPrices", prices);
        request.setAttribute("cartTotal", total);
        request.getRequestDispatcher("/views/customer/checkout.jsp").forward(request, response);
    }

    /** Create order with server-side stock checks inside OrderDAO's transaction. */
    private void placeOrder(HttpServletRequest request, HttpServletResponse response,
                            User user) throws SQLException, IOException {
        String address = request.getParameter("shippingAddress");
        String method = request.getParameter("paymentMethod");
        if (address == null || address.isBlank() || address.trim().length() > 500) {
            throw new IllegalArgumentException("Enter a valid shipping address (max 500 characters).");
        }
        if (!"CARD".equals(method) && !"CASH_ON_DELIVERY".equals(method)) {
            throw new IllegalArgumentException("Choose a valid payment method.");
        }
        Order order = orderDAO.createOrder(user.getId(), address.trim(), method,
                PaymentStatus.PENDING);
        redirect(request, response, "/payment?orderId=" + order.getId(),
                "message", "Order placed successfully.");
    }

    /** Only the order's owner may see the related payment. */
    private void showPayment(HttpServletRequest request, HttpServletResponse response,
                             User user) throws SQLException, ServletException, IOException {
        int orderId = positiveId(request.getParameter("orderId"));
        Order order = orderDAO.findById(orderId);
        if (order == null || order.getUserId() != user.getId()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        request.setAttribute("order", order);
        request.setAttribute("payment", paymentDAO.findByOrderId(orderId));
        request.getRequestDispatcher("/views/customer/payment.jsp").forward(request, response);
    }

    /** Confirm a simulated card payment atomically through OrderDAO. */
    private void confirmPayment(HttpServletRequest request, HttpServletResponse response,
                                User user) throws SQLException, IOException {
        int orderId = positiveId(request.getParameter("orderId"));
        if (!orderDAO.confirmDemoPayment(orderId, user.getId())) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        redirect(request, response, "/payment?orderId=" + orderId,
                "message", "Demo payment completed successfully.");
    }

    /** Show only the logged-in customer's orders and related statuses. */
    private void showCustomerOrders(HttpServletRequest request, HttpServletResponse response,
                                    User user) throws SQLException, ServletException, IOException {
        List<Order> orders = orderDAO.findByUser(user.getId());
        request.setAttribute("orders", orders);
        request.setAttribute("totalOrders", orders.size());
        request.setAttribute("pendingOrders", countStatus(orders, OrderStatus.PENDING));
        request.setAttribute("deliveredOrders", countStatus(orders, OrderStatus.DELIVERED));
        populateStatusMaps(request, orders);

        if ("view".equals(request.getParameter("action"))) {
            int orderId;
            try {
                orderId = positiveId(request.getParameter("id"));
            } catch (IllegalArgumentException ex) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
            Order selected = orderDAO.findById(orderId);
            if (selected == null || selected.getUserId() != user.getId()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            request.setAttribute("selectedOrder", selected);
            request.setAttribute("selectedOrderItems", selected.getItems());
        }
        request.getRequestDispatcher("/views/customer/order-history.jsp")
                .forward(request, response);
    }

    /** Admin/Manager order list, optional ID and status filters, and details. */
    private void showAdminOrders(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        List<Order> allOrders = orderDAO.findAll();
        List<Order> filtered = new ArrayList<>();
        String search = request.getParameter("search");
        String statusText = request.getParameter("status");
        Integer searchId = null;
        OrderStatus statusFilter = null;
        try {
            if (search != null && !search.isBlank()) searchId = positiveId(search);
            if (statusText != null && !statusText.isBlank()) {
                statusFilter = OrderStatus.valueOf(statusText);
            }
        } catch (IllegalArgumentException ex) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid order filter.");
            return;
        }
        for (Order order : allOrders) {
            if (searchId != null && order.getId() != searchId) continue;
            if (statusFilter != null && order.getStatus() != statusFilter) continue;
            filtered.add(order);
        }

        request.setAttribute("orders", filtered);
        request.setAttribute("totalOrders", allOrders.size());
        request.setAttribute("pendingOrders", countStatus(allOrders, OrderStatus.PENDING));
        request.setAttribute("deliveredOrders", countStatus(allOrders, OrderStatus.DELIVERED));
        populateStatusMaps(request, filtered);

        Map<Integer, String> customerNames = new HashMap<>();
        for (Order order : filtered) {
            if (!customerNames.containsKey(order.getUserId())) {
                User customer = userDAO.findById(order.getUserId());
                customerNames.put(order.getUserId(),
                        customer == null ? "Unknown Customer" : customer.getUsername());
            }
        }
        if ("view".equals(request.getParameter("action"))) {
            int orderId;
            try {
                orderId = positiveId(request.getParameter("id"));
            } catch (IllegalArgumentException ex) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
            Order selected = orderDAO.findById(orderId);
            if (selected == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            request.setAttribute("selectedOrder", selected);
            request.setAttribute("selectedOrderItems", selected.getItems());
            if (!customerNames.containsKey(selected.getUserId())) {
                User customer = userDAO.findById(selected.getUserId());
                customerNames.put(selected.getUserId(),
                        customer == null ? "Unknown Customer" : customer.getUsername());
            }
        }
        request.setAttribute("customerNames", customerNames);
        request.getRequestDispatcher("/views/admin/order-management.jsp")
                .forward(request, response);
    }

    /**
     * Prevent admin updates that would bypass payment confirmation or the
     * dedicated delivery workflow. Shipment completion is DeliveryController's job.
     */
    private void updateAdminOrderStatus(HttpServletRequest request,
                                        HttpServletResponse response)
            throws SQLException, IOException {
        int orderId = positiveId(request.getParameter("orderId"));
        String statusText = request.getParameter("status");
        OrderStatus requested;
        try {
            requested = OrderStatus.valueOf(statusText == null ? "" : statusText);
        } catch (IllegalArgumentException ex) {
            throw new IllegalArgumentException("Invalid order status.");
        }
        Order current = orderDAO.findById(orderId);
        if (current == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        if (requested == current.getStatus()) {
            redirect(request, response, "/admin/orders", "message", "Order status is unchanged.");
            return;
        }
        if (requested == OrderStatus.PAID || requested == OrderStatus.DELIVERED
                || requested == OrderStatus.PENDING) {
            throw new IllegalArgumentException(
                    "This status cannot be set manually. Use payment or delivery confirmation.");
        }
        if (requested == OrderStatus.SHIPPED) {
            Shipment shipment = shipmentDAO.findByOrderId(orderId);
            if (shipment == null || shipment.getStatus() == null
                    || !"IN_TRANSIT".equals(shipment.getStatus().name())) {
                throw new IllegalArgumentException(
                        "A shipment must be in transit before the order can be marked shipped.");
            }
        }
        boolean updated = orderDAO.updateStatus(orderId, requested);
        if (!updated) {
            throw new IllegalArgumentException("Order was not found or could not be updated.");
        }
        redirect(request, response, "/admin/orders", "message", "Order status updated.");
    }

    /** Prepare all maps expected by the customer and admin JSP pages. */
    private void populateStatusMaps(HttpServletRequest request, List<Order> orders)
            throws SQLException {
        Map<Integer, String> paymentStatuses = new HashMap<>();
        Map<Integer, String> paymentMethods = new HashMap<>();
        Map<Integer, String> shipmentStatuses = new HashMap<>();
        for (Order order : orders) {
            Payment payment = paymentDAO.findByOrderId(order.getId());
            Shipment shipment = shipmentDAO.findByOrderId(order.getId());
            if (payment != null) {
                paymentStatuses.put(order.getId(), payment.getStatus().name());
                paymentMethods.put(order.getId(), payment.getMethod());
            }
            if (shipment != null && shipment.getStatus() != null) {
                shipmentStatuses.put(order.getId(), shipment.getStatus().name());
            }
        }
        request.setAttribute("paymentStatuses", paymentStatuses);
        request.setAttribute("paymentMethods", paymentMethods);
        request.setAttribute("shipmentStatuses", shipmentStatuses);
    }

    private int countStatus(List<Order> orders, OrderStatus status) {
        int count = 0;
        for (Order order : orders) {
            if (order.getStatus() == status) count++;
        }
        return count;
    }

    private int positiveId(String raw) {
        if (raw == null || !raw.matches("[0-9]+")) {
            throw new IllegalArgumentException("A valid positive ID is required.");
        }
        try {
            int value = Integer.parseInt(raw);
            if (value > 0) return value;
        } catch (NumberFormatException ignored) {
            // Reject numbers that exceed the supported int range.
        }
        throw new IllegalArgumentException("A valid positive ID is required.");
    }

    /** Preserve existing query parameters when appending a feedback message. */
    private void redirect(HttpServletRequest request, HttpServletResponse response,
                          String path, String type, String message) throws IOException {
        String separator = path.contains("?") ? "&" : "?";
        String encoded = URLEncoder.encode(message, StandardCharsets.UTF_8);
        response.sendRedirect(request.getContextPath() + path + separator + type + "=" + encoded);
    }
}
