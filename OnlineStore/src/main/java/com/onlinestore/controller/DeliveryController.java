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
 * DeliveryController
 *
 * Handles delivery dashboard operations.
 *
 * Responsibilities:
 * 1. Display shipments assigned to the logged-in delivery person.
 * 2. Display shipment statistics.
 * 3. Display shipment details and shipping addresses.
 * 4. Update shipment status with authorization checks.
 * 5. Confirm delivery and record Cash on Delivery payments atomically.
 *
 * All shipment modifications are performed inside transactions.
 */
@WebServlet("/delivery/dashboard")
public class DeliveryController extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final ShipmentDAO shipmentDAO = new ShipmentDAO();
    private final OrderDAO orderDAO = new OrderDAO();
    private final UserDAO userDAO = new UserDAO();

    private static final String DASHBOARD_JSP =
            "/views/delivery/dashboard.jsp";

    /**
     * Display the delivery dashboard or a selected shipment.
     */
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        User deliveryUser = getAuthorizedDeliveryUser(request, response);

        if (deliveryUser == null) {
            return;
        }

        try {

            int deliveryUserId = deliveryUser.getId();

            // Retrieve only shipments assigned to this delivery person.
            List<Shipment> shipments =
                    shipmentDAO.findByDeliveryUser(deliveryUserId);

            Map<Integer, String> shippingAddresses = new HashMap<>();

            int inTransitCount = 0;
            int deliveredCount = 0;

            // Prepare dashboard statistics and shipping addresses.
            for (Shipment shipment : shipments) {

                if (shipment.getStatus() == DeliveryStatus.IN_TRANSIT) {
                    inTransitCount++;
                }

                if (shipment.getStatus() == DeliveryStatus.DELIVERED) {
                    deliveredCount++;
                }

                Order order = orderDAO.findById(shipment.getOrderId());

                if (order != null) {
                    shippingAddresses.put(
                            shipment.getOrderId(),
                            order.getShippingAddress()
                    );
                }
            }

            request.setAttribute("shipments", shipments);

            request.setAttribute(
                    "totalAssignedShipments",
                    shipments.size()
            );

            request.setAttribute("inTransitCount", inTransitCount);

            request.setAttribute("deliveredCount", deliveredCount);

            request.setAttribute(
                    "shippingAddresses",
                    shippingAddresses
            );

            // Display details of one selected shipment.
            String action = request.getParameter("action");

            if ("view".equals(action)) {

                Integer shipmentId =
                        parsePositiveId(request.getParameter("shipmentId"));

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

                // Prevent access to another delivery person's shipment.
                if (selectedShipment == null
                        || selectedShipment.getDeliveryUserId() == null
                        || !selectedShipment.getDeliveryUserId().equals(
                                deliveryUserId
                        )) {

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

            request.getRequestDispatcher(DASHBOARD_JSP)
                    .forward(request, response);

        } catch (SQLException e) {

            log("Failed to load delivery dashboard.", e);

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to load delivery information."
            );
        }
    }

    /**
     * Process shipment status updates.
     */
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        User deliveryUser = getAuthorizedDeliveryUser(request, response);

        if (deliveryUser == null) {
            return;
        }

        String action = request.getParameter("action");

        if (!"updateStatus".equals(action)) {

            redirectWithError(
                    request,
                    response,
                    "Invalid delivery action."
            );

            return;
        }

        Integer shipmentId =
                parsePositiveId(request.getParameter("shipmentId"));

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

        } catch (IllegalArgumentException | NullPointerException e) {

            redirectWithError(
                    request,
                    response,
                    "Invalid delivery status."
            );

            return;
        }

        // The dashboard supports starting delivery and confirming delivery.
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

            log("Failed to update shipment " + shipmentId, e);

            redirectWithError(
                    request,
                    response,
                    "Unable to update shipment. Check its current status."
            );
        }
    }

    /**
     * Update shipment, order, and payment information atomically.
     *
     * Rules:
     * - Only the assigned delivery person may update the shipment.
     * - PREPARING can become IN_TRANSIT.
     * - IN_TRANSIT can become DELIVERED.
     * - The related order must already be SHIPPED.
     * - CARD payments must already be PAID.
     * - CASH_ON_DELIVERY payments are recorded as PAID on delivery.
     * - Completed deliveries cannot be modified again.
     */
    private boolean updateShipmentTransaction(
            int shipmentId,
            int deliveryUserId,
            DeliveryStatus requestedStatus
    ) throws SQLException {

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

        String deliverShipmentSql = """
                UPDATE shipments
                SET status = 'DELIVERED'
                WHERE id = ?
                  AND delivery_user_id = ?
                  AND status = 'IN_TRANSIT'
                """;

        String deliverOrderSql = """
                UPDATE orders
                SET status = 'DELIVERED'
                WHERE id = ?
                  AND status = 'SHIPPED'
                """;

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

        try (Connection conn = DatabaseConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {

                int orderId;
                int paymentId;

                String shipmentStatus;
                String orderStatus;
                String paymentMethod;
                String paymentStatus;

                // Lock and read the shipment, order, and payment.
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

                // Delivery operations require a shipped order.
                if (!"SHIPPED".equals(orderStatus)) {

                    throw new SQLException(
                            "The order is not ready for delivery."
                    );
                }

                // Validate the payment method and payment state.
                if ("CARD".equals(paymentMethod)) {

                    if (!"PAID".equals(paymentStatus)) {

                        throw new SQLException(
                                "Card payment has not been completed."
                        );
                    }

                } else if ("CASH_ON_DELIVERY".equals(paymentMethod)) {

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

                if (requestedStatus == DeliveryStatus.IN_TRANSIT) {

                    // Only PREPARING shipments may start delivery.
                    if (!"PREPARING".equals(shipmentStatus)) {

                        throw new SQLException(
                                "Only preparing shipments can enter transit."
                        );
                    }

                    try (PreparedStatement stmt =
                                 conn.prepareStatement(startTransitSql)) {

                        stmt.setInt(1, shipmentId);
                        stmt.setInt(2, deliveryUserId);

                        if (stmt.executeUpdate() != 1) {

                            throw new SQLException(
                                    "Failed to start shipment delivery."
                            );
                        }
                    }

                    conn.commit();
                    return true;
                }

                if (requestedStatus == DeliveryStatus.DELIVERED) {

                    // Delivery must already be in progress.
                    if (!"IN_TRANSIT".equals(shipmentStatus)) {

                        throw new SQLException(
                                "Only in-transit shipments can be delivered."
                        );
                    }

                    // Record collection of Cash on Delivery payments.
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

                    // Mark the shipment as delivered.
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

                    // Mark the related order as delivered.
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

    /**
     * Validate the session and the current account permissions.
     */
    private User getAuthorizedDeliveryUser(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return null;
        }

        Object sessionUser = session.getAttribute("loggedInUser");

        if (!(sessionUser instanceof User user)) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return null;
        }

        try {

            // Reload the user to prevent access after deactivation.
            User currentUser = userDAO.findById(user.getId());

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

    /**
     * Parse a positive integer ID safely.
     */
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

    /**
     * Redirect with a success message.
     */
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

    /**
     * Redirect with an error message.
     */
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