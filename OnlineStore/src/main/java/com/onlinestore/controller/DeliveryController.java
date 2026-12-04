package com.onlinestore.controller;

import com.onlinestore.dao.OrderDAO;
import com.onlinestore.dao.ShipmentDAO;
import com.onlinestore.dao.UserDAO;

import com.onlinestore.model.Order;
import com.onlinestore.model.Shipment;
import com.onlinestore.model.User;

import com.onlinestore.model.enums.DeliveryStatus;
import com.onlinestore.model.enums.Role;

import com.onlinestore.util.DatabaseConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Delivery dashboard controller.
 *
 * Delivery workflow:
 *
 * PREPARING -> IN_TRANSIT -> DELIVERED
 *
 * When delivery starts:
 *   Shipment becomes IN_TRANSIT.
 *   Order becomes SHIPPED.
 *
 * When delivery finishes:
 *   Shipment becomes DELIVERED.
 *   Order becomes DELIVERED.
 *   Cash on Delivery payment becomes PAID.
 *
 * Related changes are performed in one transaction.
 */
@WebServlet("/delivery/dashboard")
public class DeliveryController extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final ShipmentDAO shipmentDAO = new ShipmentDAO();
    private final OrderDAO orderDAO = new OrderDAO();
    private final UserDAO userDAO = new UserDAO();

    private static final String DASHBOARD_JSP =
            "/views/delivery/dashboard.jsp";

    // ==========================================
    // GET: DELIVERY DASHBOARD
    // ==========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        User deliveryUser =
                getAuthorizedDeliveryUser(request, response);

        if (deliveryUser == null) {
            return;
        }

        try {

            int deliveryUserId = deliveryUser.getId();

            List<Shipment> shipments =
                    shipmentDAO.findByDeliveryUser(
                            deliveryUserId
                    );

            Map<Integer, String> shippingAddresses =
                    new HashMap<>();

            int inTransitCount = 0;
            int deliveredCount = 0;

            for (Shipment shipment : shipments) {

                if (shipment.getStatus()
                        == DeliveryStatus.IN_TRANSIT) {

                    inTransitCount++;
                }

                if (shipment.getStatus()
                        == DeliveryStatus.DELIVERED) {

                    deliveredCount++;
                }

                Order order =
                        orderDAO.findById(
                                shipment.getOrderId()
                        );

                if (order != null) {

                    shippingAddresses.put(
                            shipment.getOrderId(),
                            order.getShippingAddress()
                    );
                }
            }

            request.setAttribute(
                    "shipments",
                    shipments
            );

            request.setAttribute(
                    "totalAssignedShipments",
                    shipments.size()
            );

            request.setAttribute(
                    "inTransitCount",
                    inTransitCount
            );

            request.setAttribute(
                    "deliveredCount",
                    deliveredCount
            );

            request.setAttribute(
                    "shippingAddresses",
                    shippingAddresses
            );

            String action =
                    request.getParameter("action");

            if ("view".equals(action)) {

                Integer shipmentId = parsePositiveId(
                        request.getParameter("shipmentId")
                );

                if (shipmentId == null) {

                    redirectWithError(
                            request,
                            response,
                            "Invalid shipment ID."
                    );

                    return;
                }

                Shipment selectedShipment =
                        shipmentDAO.findById(shipmentId);

                if (selectedShipment == null
                        || selectedShipment.getDeliveryUserId() == null
                        || !selectedShipment.getDeliveryUserId()
                                .equals(deliveryUserId)) {

                    redirectWithError(
                            request,
                            response,
                            "Shipment not found or access denied."
                    );

                    return;
                }

                request.setAttribute(
                        "selectedShipment",
                        selectedShipment
                );

                request.setAttribute(
                        "selectedShippingAddress",
                        shippingAddresses.get(
                                selectedShipment.getOrderId()
                        )
                );
            }

            request.getRequestDispatcher(
                    DASHBOARD_JSP
            ).forward(request, response);

        } catch (SQLException e) {

            log("Failed to load delivery dashboard.", e);

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to load delivery information."
            );
        }
    }

    // ==========================================
    // POST: UPDATE DELIVERY STATUS
    // ==========================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        User deliveryUser =
                getAuthorizedDeliveryUser(request, response);

        if (deliveryUser == null) {
            return;
        }

        String action =
                request.getParameter("action");

        if (!"updateStatus".equals(action)) {

            redirectWithError(
                    request,
                    response,
                    "Invalid delivery action."
            );

            return;
        }

        Integer shipmentId = parsePositiveId(
                request.getParameter("shipmentId")
        );

        if (shipmentId == null) {

            redirectWithError(
                    request,
                    response,
                    "Invalid shipment ID."
            );

            return;
        }

        DeliveryStatus requestedStatus;

        try {

            requestedStatus = DeliveryStatus.valueOf(
                    request.getParameter("status")
            );

        } catch (IllegalArgumentException
                 | NullPointerException e) {

            redirectWithError(
                    request,
                    response,
                    "Invalid delivery status."
            );

            return;
        }

        if (requestedStatus != DeliveryStatus.IN_TRANSIT
                && requestedStatus != DeliveryStatus.DELIVERED) {

            redirectWithError(
                    request,
                    response,
                    "This delivery status cannot be selected."
            );

            return;
        }

        try {

            boolean updated = updateShipmentTransaction(
                    shipmentId,
                    deliveryUser.getId(),
                    requestedStatus
            );

            if (!updated) {

                redirectWithError(
                        request,
                        response,
                        "Shipment not found or access denied."
                );

                return;
            }

            String message =
                    requestedStatus == DeliveryStatus.DELIVERED
                            ? "Delivery confirmed successfully."
                            : "Shipment is now in transit.";

            redirectWithMessage(
                    request,
                    response,
                    message
            );

        } catch (SQLException e) {

            log(
                    "Failed to update shipment " + shipmentId,
                    e
            );

            redirectWithError(
                    request,
                    response,
                    "Unable to update shipment. "
                    + "Check its current status."
            );
        }
    }

    // ==========================================
    // DELIVERY TRANSACTION
    // ==========================================

    private boolean updateShipmentTransaction(
            int shipmentId,
            int deliveryUserId,
            DeliveryStatus requestedStatus
    ) throws SQLException {

        // Lock the shipment, order, and payment.
        String selectSql = """
                SELECT
                    s.id,
                    s.order_id,
                    s.status AS shipment_status,
                    o.status AS order_status,
                    p.id AS payment_id,
                    p.method AS payment_method,
                    p.status AS payment_status
                FROM shipments s
                JOIN orders o ON o.id = s.order_id
                JOIN payments p ON p.order_id = o.id
                WHERE s.id = ?
                  AND s.delivery_user_id = ?
                FOR UPDATE
                """;

        // Start shipment delivery.
        String startTransitSql = """
                UPDATE shipments
                SET status = 'IN_TRANSIT',
                    shipped_date = COALESCE(
                        shipped_date,
                        CURRENT_TIMESTAMP
                    )
                WHERE id = ?
                  AND delivery_user_id = ?
                  AND status = 'PREPARING'
                """;

        // NEW: Update order status when delivery starts.
        String shipOrderSql = """
                UPDATE orders
                SET status = 'SHIPPED'
                WHERE id = ?
                  AND status = ?
                """;

        // Mark shipment as delivered.
        String deliverShipmentSql = """
                UPDATE shipments
                SET status = 'DELIVERED'
                WHERE id = ?
                  AND delivery_user_id = ?
                  AND status = 'IN_TRANSIT'
                """;

        // Mark order as delivered.
        String deliverOrderSql = """
                UPDATE orders
                SET status = 'DELIVERED'
                WHERE id = ?
                  AND status = 'SHIPPED'
                """;

        // Record Cash on Delivery payment.
        String payCashOnDeliverySql = """
                UPDATE payments
                SET status = 'PAID',
                    paid_at = CURRENT_TIMESTAMP,
                    transaction_id = COALESCE(
                        transaction_id,
                        CONCAT('COD-', order_id)
                    )
                WHERE id = ?
                  AND method = 'CASH_ON_DELIVERY'
                  AND status = 'PENDING'
                """;

        try (Connection conn =
                     DatabaseConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {

                int orderId;
                int paymentId;

                String shipmentStatus;
                String orderStatus;
                String paymentMethod;
                String paymentStatus;

                // ==========================================
                // STEP 1: READ AND LOCK RECORDS
                // ==========================================

                try (PreparedStatement stmt =
                             conn.prepareStatement(selectSql)) {

                    stmt.setInt(1, shipmentId);
                    stmt.setInt(2, deliveryUserId);

                    try (ResultSet rs = stmt.executeQuery()) {

                        if (!rs.next()) {

                            conn.rollback();
                            return false;
                        }

                        orderId = rs.getInt("order_id");
                        paymentId = rs.getInt("payment_id");

                        shipmentStatus =
                                rs.getString("shipment_status");

                        orderStatus =
                                rs.getString("order_status");

                        paymentMethod =
                                rs.getString("payment_method");

                        paymentStatus =
                                rs.getString("payment_status");
                    }
                }

                // ==========================================
                // STEP 2: VALIDATE PAYMENT METHOD
                // ==========================================

                if ("CARD".equals(paymentMethod)) {

                    if (!"PAID".equals(paymentStatus)) {

                        throw new SQLException(
                                "Card payment has not been completed."
                        );
                    }

                } else if (
                        "CASH_ON_DELIVERY".equals(paymentMethod)
                ) {

                    if (!"PENDING".equals(paymentStatus)) {

                        throw new SQLException(
                                "Cash on Delivery payment is not pending."
                        );
                    }

                } else {

                    throw new SQLException(
                            "Unsupported payment method."
                    );
                }

                // ==========================================
                // STEP 3: START DELIVERY
                // ==========================================

                if (requestedStatus
                        == DeliveryStatus.IN_TRANSIT) {

                    // Shipment must still be preparing.
                    if (!"PREPARING".equals(shipmentStatus)) {

                        throw new SQLException(
                                "Only preparing shipments can enter transit."
                        );
                    }

                    // Determine the expected order status.
                    String expectedOrderStatus;

                    if ("CARD".equals(paymentMethod)) {

                        if (!"PAID".equals(orderStatus)) {

                            throw new SQLException(
                                    "Paid card order is not ready for shipping."
                            );
                        }

                        expectedOrderStatus = "PAID";

                    } else {

                        if (!"PENDING".equals(orderStatus)) {

                            throw new SQLException(
                                    "Cash on Delivery order is not ready for shipping."
                            );
                        }

                        expectedOrderStatus = "PENDING";
                    }

                    // Update shipment.
                    try (PreparedStatement stmt =
                                 conn.prepareStatement(
                                         startTransitSql
                                 )) {

                        stmt.setInt(1, shipmentId);
                        stmt.setInt(2, deliveryUserId);

                        if (stmt.executeUpdate() != 1) {

                            throw new SQLException(
                                    "Failed to start shipment delivery."
                            );
                        }
                    }

                    // NEW: Update order in the same transaction.
                    try (PreparedStatement stmt =
                                 conn.prepareStatement(
                                         shipOrderSql
                                 )) {

                        stmt.setInt(1, orderId);

                        stmt.setString(
                                2,
                                expectedOrderStatus
                        );

                        if (stmt.executeUpdate() != 1) {

                            throw new SQLException(
                                    "Failed to mark order as shipped."
                            );
                        }
                    }

                    // Both updates succeed together.
                    conn.commit();

                    return true;
                }

                // ==========================================
                // STEP 4: CONFIRM DELIVERY
                // ==========================================

                if (requestedStatus
                        == DeliveryStatus.DELIVERED) {

                    if (!"IN_TRANSIT".equals(shipmentStatus)) {

                        throw new SQLException(
                                "Only in-transit shipments can be delivered."
                        );
                    }

                    if (!"SHIPPED".equals(orderStatus)) {

                        throw new SQLException(
                                "Order must be shipped before delivery."
                        );
                    }

                    // Record Cash on Delivery payment.
                    if ("CASH_ON_DELIVERY".equals(paymentMethod)) {

                        try (PreparedStatement stmt =
                                     conn.prepareStatement(
                                             payCashOnDeliverySql
                                     )) {

                            stmt.setInt(1, paymentId);

                            if (stmt.executeUpdate() != 1) {

                                throw new SQLException(
                                        "Failed to record cash payment."
                                );
                            }
                        }
                    }

                    // Update shipment status.
                    try (PreparedStatement stmt =
                                 conn.prepareStatement(
                                         deliverShipmentSql
                                 )) {

                        stmt.setInt(1, shipmentId);
                        stmt.setInt(2, deliveryUserId);

                        if (stmt.executeUpdate() != 1) {

                            throw new SQLException(
                                    "Failed to confirm shipment delivery."
                            );
                        }
                    }

                    // Update order status.
                    try (PreparedStatement stmt =
                                 conn.prepareStatement(
                                         deliverOrderSql
                                 )) {

                        stmt.setInt(1, orderId);

                        if (stmt.executeUpdate() != 1) {

                            throw new SQLException(
                                    "Failed to update order delivery status."
                            );
                        }
                    }

                    // Payment, shipment, and order succeed together.
                    conn.commit();

                    return true;
                }

                conn.rollback();

                return false;

            } catch (SQLException | RuntimeException e) {

                try {

                    conn.rollback();

                } catch (SQLException rollbackError) {

                    e.addSuppressed(rollbackError);
                }

                throw e;
            }
        }
    }

    // ==========================================
    // DELIVERY USER AUTHORIZATION
    // ==========================================

    private User getAuthorizedDeliveryUser(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws IOException {

        HttpSession session =
                request.getSession(false);

        if (session == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return null;
        }

        Object sessionUser =
                session.getAttribute("loggedInUser");

        if (!(sessionUser instanceof User user)) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return null;
        }

        try {

            User currentUser =
                    userDAO.findById(user.getId());

            if (currentUser == null
                    || !currentUser.isActive()
                    || currentUser.getRole() != Role.DELIVERY) {

                response.sendError(
                        HttpServletResponse.SC_FORBIDDEN,
                        "Delivery access required."
                );

                return null;
            }

            return currentUser;

        } catch (SQLException e) {

            log("Failed to verify delivery account.", e);

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to verify account."
            );

            return null;
        }
    }

    // ==========================================
    // PARSE POSITIVE ID
    // ==========================================

    private Integer parsePositiveId(String value) {

        if (value == null || value.isBlank()) {
            return null;
        }

        try {

            int id = Integer.parseInt(value.trim());

            return id > 0 ? id : null;

        } catch (NumberFormatException e) {

            return null;
        }
    }

    // ==========================================
    // SUCCESS REDIRECT
    // ==========================================

    private void redirectWithMessage(
            HttpServletRequest request,
            HttpServletResponse response,
            String message
    ) throws IOException {

        String encodedMessage = URLEncoder.encode(
                message,
                StandardCharsets.UTF_8
        );

        response.sendRedirect(
                request.getContextPath()
                + "/delivery/dashboard?message="
                + encodedMessage
        );
    }

    // ==========================================
    // ERROR REDIRECT
    // ==========================================

    private void redirectWithError(
            HttpServletRequest request,
            HttpServletResponse response,
            String error
    ) throws IOException {

        String encodedError = URLEncoder.encode(
                error,
                StandardCharsets.UTF_8
        );

        response.sendRedirect(
                request.getContextPath()
                + "/delivery/dashboard?error="
                + encodedError
        );
    }
}