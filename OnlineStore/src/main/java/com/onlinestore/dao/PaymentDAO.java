package com.onlinestore.dao;

import com.onlinestore.model.Payment;
import com.onlinestore.model.enums.PaymentStatus;
import com.onlinestore.util.DatabaseConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * PaymentDAO
 *
 * Handles payment database operations.
 *
 * Maps to the payments table in MySQL.
 *
 * Payment creation is handled by OrderDAO
 * during the checkout transaction.
 */
public class PaymentDAO {

    /**
     * Find a payment by its ID.
     */
    public Payment findById(int paymentId) throws SQLException {

        String sql = """
                SELECT *
                FROM payments
                WHERE id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, paymentId);

            try (ResultSet rs = stmt.executeQuery()) {

                if (rs.next()) {
                    return mapPayment(rs);
                }
            }
        }

        return null;
    }

    /**
     * Find the payment associated with an order.
     *
     * Each order has at most one payment record.
     */
    public Payment findByOrderId(int orderId) throws SQLException {

        String sql = """
                SELECT *
                FROM payments
                WHERE order_id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, orderId);

            try (ResultSet rs = stmt.executeQuery()) {

                if (rs.next()) {
                    return mapPayment(rs);
                }
            }
        }

        return null;
    }

    /**
     * Get all payments.
     *
     * Used by Admin and Manager.
     */
    public List<Payment> findAll() throws SQLException {

        List<Payment> payments = new ArrayList<>();

        String sql = """
                SELECT *
                FROM payments
                ORDER BY id DESC
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                payments.add(mapPayment(rs));
            }
        }

        return payments;
    }

    /**
     * Update payment status.
     *
     * When a payment becomes PAID,
     * paid_at is set to the current timestamp.
     *
     * Business rules and permissions must be
     * validated by the controller.
     */
    public boolean updateStatus(int paymentId, PaymentStatus status)
            throws SQLException {

        if (status == null) {
            throw new IllegalArgumentException(
                    "Payment status is required."
            );
        }

        String sql = """
                UPDATE payments
                SET status = ?,
                    paid_at = CASE
                        WHEN ? = 'PAID'
                        THEN COALESCE(paid_at, CURRENT_TIMESTAMP)
                        ELSE paid_at
                    END
                WHERE id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, status.name());
            stmt.setString(2, status.name());
            stmt.setInt(3, paymentId);

            return stmt.executeUpdate() > 0;
        }
    }

    /**
     * Calculate total successfully paid amount.
     *
     * Cancelled orders are excluded.
     */
    public BigDecimal sumPaidAmount() throws SQLException {

        String sql = """
                SELECT COALESCE(SUM(p.amount), 0)
                FROM payments p
                JOIN orders o ON p.order_id = o.id
                WHERE p.status = 'PAID'
                  AND o.status <> 'CANCELLED'
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            if (rs.next()) {
                return rs.getBigDecimal(1);
            }
        }

        return BigDecimal.ZERO;
    }

    /**
     * Convert a ResultSet row into a Payment object.
     */
    private Payment mapPayment(ResultSet rs) throws SQLException {

        Payment payment = new Payment();

        payment.setId(rs.getInt("id"));
        payment.setOrderId(rs.getInt("order_id"));
        payment.setMethod(rs.getString("method"));
        payment.setAmount(rs.getBigDecimal("amount"));

        payment.setStatus(
                PaymentStatus.valueOf(rs.getString("status"))
        );

        payment.setTransactionId(
                rs.getString("transaction_id")
        );

        Timestamp paidAt = rs.getTimestamp("paid_at");

        if (paidAt != null) {
            payment.setPaidAt(paidAt.toLocalDateTime());
        }

        return payment;
    }
}