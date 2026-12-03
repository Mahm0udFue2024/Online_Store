package com.onlinestore.dao;

import com.onlinestore.model.Shipment;
import com.onlinestore.model.enums.DeliveryStatus;
import com.onlinestore.util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * ShipmentDAO
 *
 * Handles shipment and delivery database operations.
 *
 * Maps to the shipments table in MySQL.
 */
public class ShipmentDAO {

    /**
     * Find a shipment by ID.
     */
    public Shipment findById(int shipmentId) throws SQLException {

        String sql = """
                SELECT *
                FROM shipments
                WHERE id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, shipmentId);

            try (ResultSet rs = stmt.executeQuery()) {

                if (rs.next()) {
                    return mapShipment(rs);
                }
            }
        }

        return null;
    }

    /**
     * Find the shipment associated with an order.
     */
    public Shipment findByOrderId(int orderId) throws SQLException {

        String sql = """
                SELECT *
                FROM shipments
                WHERE order_id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, orderId);

            try (ResultSet rs = stmt.executeQuery()) {

                if (rs.next()) {
                    return mapShipment(rs);
                }
            }
        }

        return null;
    }

    /**
     * Get shipments assigned to a delivery person.
     */
    public List<Shipment> findByDeliveryUser(int deliveryUserId)
            throws SQLException {

        List<Shipment> shipments = new ArrayList<>();

        String sql = """
                SELECT *
                FROM shipments
                WHERE delivery_user_id = ?
                ORDER BY id DESC
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, deliveryUserId);

            try (ResultSet rs = stmt.executeQuery()) {

                while (rs.next()) {
                    shipments.add(mapShipment(rs));
                }
            }
        }

        return shipments;
    }

    /**
     * Get all shipments for Admin and Manager.
     */
    public List<Shipment> findAll() throws SQLException {

        List<Shipment> shipments = new ArrayList<>();

        String sql = """
                SELECT *
                FROM shipments
                ORDER BY id DESC
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                shipments.add(mapShipment(rs));
            }
        }

        return shipments;
    }

    /**
     * Create a new shipment for an order.
     *
     * Each order can have at most one shipment.
     */
    public boolean save(Shipment shipment) throws SQLException {

        String sql = """
                INSERT INTO shipments
                (order_id, delivery_user_id, carrier,
                 tracking_number, status, shipped_date,
                 estimated_delivery)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                     sql, Statement.RETURN_GENERATED_KEYS)) {

            stmt.setInt(1, shipment.getOrderId());

            if (shipment.getDeliveryUserId() != null) {
                stmt.setInt(2, shipment.getDeliveryUserId());
            } else {
                stmt.setNull(2, Types.INTEGER);
            }

            stmt.setString(3, shipment.getCarrier());
            stmt.setString(4, shipment.getTrackingNumber());

            DeliveryStatus status = shipment.getStatus();

            if (status == null) {
                status = DeliveryStatus.PREPARING;
            }

            stmt.setString(5, status.name());

            if (shipment.getShippedDate() != null) {
                stmt.setTimestamp(
                        6,
                        Timestamp.valueOf(shipment.getShippedDate())
                );
            } else {
                stmt.setNull(6, Types.TIMESTAMP);
            }

            if (shipment.getEstimatedDelivery() != null) {
                stmt.setTimestamp(
                        7,
                        Timestamp.valueOf(shipment.getEstimatedDelivery())
                );
            } else {
                stmt.setNull(7, Types.TIMESTAMP);
            }

            int rows = stmt.executeUpdate();

            if (rows > 0) {

                try (ResultSet keys = stmt.getGeneratedKeys()) {

                    if (keys.next()) {
                        shipment.setId(keys.getInt(1));
                    }
                }

                return true;
            }
        }

        return false;
    }

    /**
     * Assign a shipment to an active delivery person.
     */
    public boolean assignDeliveryPerson(
            int shipmentId, int deliveryUserId
    ) throws SQLException {

        String sql = """
                UPDATE shipments
                SET delivery_user_id = ?
                WHERE id = ?
                  AND status = 'PREPARING'
                  AND EXISTS (
                      SELECT 1
                      FROM users
                      WHERE id = ?
                        AND role = 'DELIVERY'
                        AND is_active = TRUE
                  )
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, deliveryUserId);
            stmt.setInt(2, shipmentId);
            stmt.setInt(3, deliveryUserId);

            return stmt.executeUpdate() > 0;
        }
    }

    /**
     * Update shipment status.
     *
     * Does not mark a shipment as delivered.
     * Use markDelivered() for the delivery confirmation.
     */
    public boolean updateStatus(
            int shipmentId, DeliveryStatus status
    ) throws SQLException {

        if (status == null) {
            throw new IllegalArgumentException(
                    "Delivery status is required."
            );
        }

        if (status == DeliveryStatus.DELIVERED) {
            throw new IllegalArgumentException(
                    "Use markDelivered() to confirm delivery."
            );
        }

        String sql = """
                UPDATE shipments
                SET status = ?,
                    shipped_date = CASE
                        WHEN ? = 'IN_TRANSIT'
                        THEN COALESCE(
                            shipped_date, CURRENT_TIMESTAMP
                        )
                        ELSE shipped_date
                    END
                WHERE id = ?
                  AND status <> 'DELIVERED'
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, status.name());
            stmt.setString(2, status.name());
            stmt.setInt(3, shipmentId);

            return stmt.executeUpdate() > 0;
        }
    }

    /**
     * Confirm delivery and update the order.
     *
     * Both changes happen inside one transaction.
     *
     * The shipment must:
     * - Be assigned to this delivery person
     * - Have IN_TRANSIT status
     *
     * The related order must:
     * - Have SHIPPED status
     */
    public boolean markDelivered(
            int shipmentId, int deliveryUserId
    ) throws SQLException {

        String findSql = """
                SELECT s.order_id, s.status, o.status AS order_status
                FROM shipments s
                JOIN orders o ON s.order_id = o.id
                WHERE s.id = ?
                  AND s.delivery_user_id = ?
                FOR UPDATE
                """;

        String shipmentSql = """
                UPDATE shipments
                SET status = 'DELIVERED'
                WHERE id = ?
                  AND status = 'IN_TRANSIT'
                """;

        String orderSql = """
                UPDATE orders
                SET status = 'DELIVERED'
                WHERE id = ?
                  AND status = 'SHIPPED'
                """;

        try (Connection conn = DatabaseConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {

                int orderId;

                // Lock and validate the shipment and its order.
                try (PreparedStatement stmt =
                             conn.prepareStatement(findSql)) {

                    stmt.setInt(1, shipmentId);
                    stmt.setInt(2, deliveryUserId);

                    try (ResultSet rs = stmt.executeQuery()) {

                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }

                        if (!"IN_TRANSIT".equals(
                                rs.getString("status"))) {

                            throw new SQLException(
                                    "Shipment is not in transit."
                            );
                        }

                        if (!"SHIPPED".equals(
                                rs.getString("order_status"))) {

                            throw new SQLException(
                                    "Order is not in SHIPPED status."
                            );
                        }

                        orderId = rs.getInt("order_id");
                    }
                }

                // Mark shipment as delivered.
                try (PreparedStatement stmt =
                             conn.prepareStatement(shipmentSql)) {

                    stmt.setInt(1, shipmentId);

                    if (stmt.executeUpdate() != 1) {
                        throw new SQLException(
                                "Failed to update shipment."
                        );
                    }
                }

                // Mark order as delivered.
                try (PreparedStatement stmt =
                             conn.prepareStatement(orderSql)) {

                    stmt.setInt(1, orderId);

                    if (stmt.executeUpdate() != 1) {
                        throw new SQLException(
                                "Failed to update order."
                        );
                    }
                }

                conn.commit();

                return true;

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
     * Convert a ResultSet row into a Shipment object.
     */
    private Shipment mapShipment(ResultSet rs) throws SQLException {

        Shipment shipment = new Shipment();

        shipment.setId(rs.getInt("id"));
        shipment.setOrderId(rs.getInt("order_id"));

        int deliveryUserId = rs.getInt("delivery_user_id");

        if (rs.wasNull()) {
            shipment.setDeliveryUserId(null);
        } else {
            shipment.setDeliveryUserId(deliveryUserId);
        }

        shipment.setCarrier(rs.getString("carrier"));
        shipment.setTrackingNumber(rs.getString("tracking_number"));

        shipment.setStatus(
                DeliveryStatus.valueOf(rs.getString("status"))
        );

        Timestamp shippedDate = rs.getTimestamp("shipped_date");

        if (shippedDate != null) {
            shipment.setShippedDate(
                    shippedDate.toLocalDateTime()
            );
        }

        Timestamp estimatedDelivery =
                rs.getTimestamp("estimated_delivery");

        if (estimatedDelivery != null) {
            shipment.setEstimatedDelivery(
                    estimatedDelivery.toLocalDateTime()
            );
        }

        return shipment;
    }
}