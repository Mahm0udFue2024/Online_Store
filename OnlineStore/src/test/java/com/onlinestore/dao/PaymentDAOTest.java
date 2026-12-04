package com.onlinestore.dao;

import com.onlinestore.model.Payment;
import com.onlinestore.model.enums.PaymentStatus;
import com.onlinestore.util.DatabaseConnection;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.MockedStatic;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

public class PaymentDAOTest {

    private PaymentDAO paymentDAO;

    private Connection connection;
    private PreparedStatement statement;
    private ResultSet resultSet;

    @BeforeEach
    void setUp() {

        paymentDAO = new PaymentDAO();

        connection = mock(Connection.class);
        statement = mock(PreparedStatement.class);
        resultSet = mock(ResultSet.class);
    }

    // Helper Method: Mock Database Connection
    private MockedStatic<DatabaseConnection> mockDatabase() {

        MockedStatic<DatabaseConnection> database =
                mockStatic(DatabaseConnection.class);

        database.when(DatabaseConnection::getConnection)
                .thenReturn(connection);

        return database;
    }

    // Helper Method: Prepare Payment ResultSet
    private void preparePaymentResult() throws SQLException {

        when(resultSet.next()).thenReturn(true);

        when(resultSet.getInt("id")).thenReturn(10);
        when(resultSet.getInt("order_id")).thenReturn(20);

        when(resultSet.getString("method"))
                .thenReturn("CARD");

        when(resultSet.getBigDecimal("amount"))
                .thenReturn(new BigDecimal("500.00"));

        when(resultSet.getString("status"))
                .thenReturn("PAID");

        when(resultSet.getString("transaction_id"))
                .thenReturn("TXN-123");

        when(resultSet.getTimestamp("paid_at"))
                .thenReturn(
                        Timestamp.valueOf(
                                LocalDateTime.of(
                                        2026, 1, 10, 12, 0
                                )
                        )
                );
    }

    // Test 1: Find Payment By ID
    @Test
    void testFindById() throws Exception {

        int paymentId = 10;

        String sql = """
                SELECT *
                FROM payments
                WHERE id = ?
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        preparePaymentResult();

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            Payment actualPayment =
                    paymentDAO.findById(paymentId);

            assertNotNull(actualPayment);

            int expectedId = 10;
            int actualId = actualPayment.getId();

            int expectedOrderId = 20;
            int actualOrderId = actualPayment.getOrderId();

            String expectedMethod = "CARD";
            String actualMethod = actualPayment.getMethod();

            PaymentStatus expectedStatus = PaymentStatus.PAID;
            PaymentStatus actualStatus =
                    actualPayment.getStatus();

            assertEquals(expectedId, actualId);
            assertEquals(expectedOrderId, actualOrderId);
            assertEquals(expectedMethod, actualMethod);
            assertEquals(expectedStatus, actualStatus);

            verify(statement).setInt(1, paymentId);
            verify(statement).executeQuery();
        }
    }

    // Test 2: Missing Payment Returns Null
    @Test
    void testFindByIdMissing() throws Exception {

        int paymentId = 99999;

        String sql = """
                SELECT *
                FROM payments
                WHERE id = ?
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            Payment expected = null;
            Payment actual = paymentDAO.findById(paymentId);

            assertEquals(expected, actual);

            verify(statement).setInt(1, paymentId);
        }
    }

    // Test 3: Find Payment By Order ID
    @Test
    void testFindByOrderId() throws Exception {

        int orderId = 20;

        String sql = """
                SELECT *
                FROM payments
                WHERE order_id = ?
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        preparePaymentResult();

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            Payment actualPayment =
                    paymentDAO.findByOrderId(orderId);

            assertNotNull(actualPayment);

            int expectedOrderId = 20;
            int actualOrderId = actualPayment.getOrderId();

            String expectedTransactionId = "TXN-123";
            String actualTransactionId =
                    actualPayment.getTransactionId();

            assertEquals(expectedOrderId, actualOrderId);
            assertEquals(
                    expectedTransactionId,
                    actualTransactionId
            );

            verify(statement).setInt(1, orderId);
        }
    }

    // Test 4: Find All Payments
    @Test
    void testFindAll() throws Exception {

        String sql = """
                SELECT *
                FROM payments
                ORDER BY id DESC
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next())
                .thenReturn(true, false);

        when(resultSet.getInt("id")).thenReturn(10);
        when(resultSet.getInt("order_id")).thenReturn(20);

        when(resultSet.getString("method"))
                .thenReturn("CARD");

        when(resultSet.getBigDecimal("amount"))
                .thenReturn(new BigDecimal("500.00"));

        when(resultSet.getString("status"))
                .thenReturn("PAID");

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            List<Payment> payments = paymentDAO.findAll();

            int expectedSize = 1;
            int actualSize = payments.size();

            int expectedId = 10;
            int actualId = payments.get(0).getId();

            PaymentStatus expectedStatus = PaymentStatus.PAID;
            PaymentStatus actualStatus =
                    payments.get(0).getStatus();

            assertEquals(expectedSize, actualSize);
            assertEquals(expectedId, actualId);
            assertEquals(expectedStatus, actualStatus);

            verify(statement).executeQuery();
        }
    }

    // Test 5: Update Payment Status Successfully
    @Test
    void testUpdateStatus() throws Exception {

        int paymentId = 10;
        PaymentStatus status = PaymentStatus.PAID;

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

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeUpdate())
                .thenReturn(1);

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            boolean expected = true;

            boolean actual =
                    paymentDAO.updateStatus(paymentId, status);

            assertEquals(expected, actual);

            verify(statement).setString(1, "PAID");
            verify(statement).setString(2, "PAID");
            verify(statement).setInt(3, paymentId);
            verify(statement).executeUpdate();
        }
    }

    // Test 6: Updating Missing Payment Returns False
    @Test
    void testUpdateStatusMissingPayment() throws Exception {

        int paymentId = 99999;
        PaymentStatus status = PaymentStatus.FAILED;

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

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeUpdate())
                .thenReturn(0);

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            boolean expected = false;

            boolean actual =
                    paymentDAO.updateStatus(paymentId, status);

            assertEquals(expected, actual);

            verify(statement).setString(1, "FAILED");
            verify(statement).setString(2, "FAILED");
            verify(statement).setInt(3, paymentId);
            verify(statement).executeUpdate();
        }
    }

    // Test 7: Null Payment Status Is Rejected
    @Test
    void testUpdateStatusNull() {

        int paymentId = 10;

        String expected = "Payment status is required.";

        IllegalArgumentException actualException =
                assertThrows(
                        IllegalArgumentException.class,
                        () -> paymentDAO.updateStatus(
                                paymentId, null
                        )
                );

        String actual = actualException.getMessage();

        assertEquals(expected, actual);
    }

    // Test 8: Calculate Total Paid Amount
    @Test
    void testSumPaidAmount() throws Exception {

        String sql = """
                SELECT COALESCE(SUM(p.amount), 0)
                FROM payments p
                JOIN orders o ON p.order_id = o.id
                WHERE p.status = 'PAID'
                  AND o.status <> 'CANCELLED'
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(true);

        when(resultSet.getBigDecimal(1))
                .thenReturn(new BigDecimal("1500.00"));

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            BigDecimal expected = new BigDecimal("1500.00");

            BigDecimal actual = paymentDAO.sumPaidAmount();

            int expectedComparison = 0;
            int actualComparison = expected.compareTo(actual);

            assertEquals(
                    expectedComparison,
                    actualComparison
            );

            verify(statement).executeQuery();
        }
    }

    // Test 9: No Paid Payments Returns Zero
    @Test
    void testSumPaidAmountZero() throws Exception {

        String sql = """
                SELECT COALESCE(SUM(p.amount), 0)
                FROM payments p
                JOIN orders o ON p.order_id = o.id
                WHERE p.status = 'PAID'
                  AND o.status <> 'CANCELLED'
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(true);

        when(resultSet.getBigDecimal(1))
                .thenReturn(BigDecimal.ZERO);

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            BigDecimal expected = BigDecimal.ZERO;
            BigDecimal actual = paymentDAO.sumPaidAmount();

            int expectedComparison = 0;
            int actualComparison = expected.compareTo(actual);

            assertEquals(expectedComparison, actualComparison);

            verify(statement).executeQuery();
        }
    }
}