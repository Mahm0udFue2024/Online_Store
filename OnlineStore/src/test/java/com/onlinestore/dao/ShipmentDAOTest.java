package com.onlinestore.dao;

import com.onlinestore.model.Shipment;
import com.onlinestore.model.enums.DeliveryStatus;
import com.onlinestore.util.DatabaseConnection;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.MockedStatic;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

public class ShipmentDAOTest {

    private ShipmentDAO shipmentDAO;

    private Connection connection;
    private PreparedStatement statement;
    private ResultSet resultSet;

    @BeforeEach
    void setUp() {

        shipmentDAO = new ShipmentDAO();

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

    // Helper Method: Prepare Shipment ResultSet
    private void prepareShipmentResult() throws SQLException {

        when(resultSet.getInt("id")).thenReturn(10);
        when(resultSet.getInt("order_id")).thenReturn(20);

        when(resultSet.getInt("delivery_user_id"))
                .thenReturn(30);

        when(resultSet.getString("carrier"))
                .thenReturn("DHL");

        when(resultSet.getString("tracking_number"))
                .thenReturn("TRACK-123");

        when(resultSet.getString("status"))
                .thenReturn("PREPARING");
    }

    // Test 1: Save Shipment Successfully
    @Test
    void testSaveShipment() throws Exception {

        Shipment shipment = new Shipment();

        shipment.setOrderId(20);
        shipment.setDeliveryUserId(null);
        shipment.setCarrier("DHL");
        shipment.setTrackingNumber("TRACK-123");
        shipment.setStatus(DeliveryStatus.PREPARING);

        String sql = """
                INSERT INTO shipments
                (order_id, delivery_user_id, carrier,
                 tracking_number, status, shipped_date,
                 estimated_delivery)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                """;

        when(connection.prepareStatement(
                sql,
                Statement.RETURN_GENERATED_KEYS
        )).thenReturn(statement);

        when(statement.executeUpdate()).thenReturn(1);

        when(statement.getGeneratedKeys())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(true);
        when(resultSet.getInt(1)).thenReturn(10);

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            boolean expectedSaved = true;
            boolean actualSaved = shipmentDAO.save(shipment);

            int expectedId = 10;
            int actualId = shipment.getId();

            assertEquals(expectedSaved, actualSaved);
            assertEquals(expectedId, actualId);

            verify(statement).setInt(1, 20);
            verify(statement).setNull(2, Types.INTEGER);
            verify(statement).setString(3, "DHL");
            verify(statement).setString(4, "TRACK-123");
            verify(statement).setString(5, "PREPARING");
            verify(statement).setNull(6, Types.TIMESTAMP);
            verify(statement).setNull(7, Types.TIMESTAMP);

            verify(statement).executeUpdate();
        }
    }

    // Test 2: Find Shipment By ID
    @Test
    void testFindById() throws Exception {

        int shipmentId = 10;

        String sql = """
                SELECT *
                FROM shipments
                WHERE id = ?
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(true);

        prepareShipmentResult();

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            Shipment actualShipment =
                    shipmentDAO.findById(shipmentId);

            assertNotNull(actualShipment);

            int expectedId = 10;
            int actualId = actualShipment.getId();

            int expectedOrderId = 20;
            int actualOrderId = actualShipment.getOrderId();

            String expectedCarrier = "DHL";
            String actualCarrier = actualShipment.getCarrier();

            DeliveryStatus expectedStatus =
                    DeliveryStatus.PREPARING;

            DeliveryStatus actualStatus =
                    actualShipment.getStatus();

            assertEquals(expectedId, actualId);
            assertEquals(expectedOrderId, actualOrderId);
            assertEquals(expectedCarrier, actualCarrier);
            assertEquals(expectedStatus, actualStatus);

            verify(statement).setInt(1, shipmentId);
            verify(statement).executeQuery();
        }
    }

    // Test 3: Missing Shipment Returns Null
    @Test
    void testFindByIdMissing() throws Exception {

        int shipmentId = 99999;

        String sql = """
                SELECT *
                FROM shipments
                WHERE id = ?
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            Shipment expected = null;

            Shipment actual =
                    shipmentDAO.findById(shipmentId);

            assertEquals(expected, actual);

            verify(statement).setInt(1, shipmentId);
        }
    }

    // Test 4: Find Shipment By Order ID
    @Test
    void testFindByOrderId() throws Exception {

        int orderId = 20;

        String sql = """
                SELECT *
                FROM shipments
                WHERE order_id = ?
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(true);

        prepareShipmentResult();

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            Shipment actualShipment =
                    shipmentDAO.findByOrderId(orderId);

            assertNotNull(actualShipment);

            int expected = 20;
            int actual = actualShipment.getOrderId();

            assertEquals(expected, actual);

            verify(statement).setInt(1, orderId);
        }
    }

    // Test 5: Find Shipments By Delivery Person
    @Test
    void testFindByDeliveryUser() throws Exception {

        int deliveryUserId = 30;

        String sql = """
                SELECT *
                FROM shipments
                WHERE delivery_user_id = ?
                ORDER BY id DESC
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next())
                .thenReturn(true, false);

        prepareShipmentResult();

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            List<Shipment> shipments =
                    shipmentDAO.findByDeliveryUser(deliveryUserId);

            int expectedSize = 1;
            int actualSize = shipments.size();

            Integer expectedUserId = 30;
            Integer actualUserId =
                    shipments.get(0).getDeliveryUserId();

            assertEquals(expectedSize, actualSize);
            assertEquals(expectedUserId, actualUserId);

            verify(statement).setInt(1, deliveryUserId);
        }
    }

    // Test 6: Find All Shipments
    @Test
    void testFindAll() throws Exception {

        String sql = """
                SELECT *
                FROM shipments
                ORDER BY id DESC
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next())
                .thenReturn(true, false);

        prepareShipmentResult();

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            List<Shipment> shipments =
                    shipmentDAO.findAll();

            int expectedSize = 1;
            int actualSize = shipments.size();

            int expectedId = 10;
            int actualId = shipments.get(0).getId();

            assertEquals(expectedSize, actualSize);
            assertEquals(expectedId, actualId);

            verify(statement).executeQuery();
        }
    }

    // Test 7: Assign Delivery Person Successfully
    @Test
    void testAssignDeliveryPerson() throws Exception {

        int shipmentId = 10;
        int deliveryUserId = 30;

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

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeUpdate()).thenReturn(1);

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            boolean expected = true;

            boolean actual =
                    shipmentDAO.assignDeliveryPerson(
                            shipmentId,
                            deliveryUserId
                    );

            assertEquals(expected, actual);

            verify(statement).setInt(1, deliveryUserId);
            verify(statement).setInt(2, shipmentId);
            verify(statement).setInt(3, deliveryUserId);

            verify(statement).executeUpdate();
        }
    }

    // Test 8: Assign Delivery Person Returns False
    @Test
    void testAssignDeliveryPersonFailed() throws Exception {

        int shipmentId = 10;
        int deliveryUserId = 99999;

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

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeUpdate()).thenReturn(0);

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            boolean expected = false;

            boolean actual =
                    shipmentDAO.assignDeliveryPerson(
                            shipmentId,
                            deliveryUserId
                    );

            assertEquals(expected, actual);

            verify(statement).setInt(1, deliveryUserId);
            verify(statement).setInt(2, shipmentId);
            verify(statement).setInt(3, deliveryUserId);
            verify(statement).executeUpdate();
        }
    }

    // Test 9: Update Shipment Status
    @Test
    void testUpdateStatus() throws Exception {

        int shipmentId = 10;

        DeliveryStatus status =
                DeliveryStatus.IN_TRANSIT;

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

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeUpdate()).thenReturn(1);

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            boolean expected = true;

            boolean actual =
                    shipmentDAO.updateStatus(
                            shipmentId,
                            status
                    );

            assertEquals(expected, actual);

            verify(statement).setString(1, "IN_TRANSIT");
            verify(statement).setString(2, "IN_TRANSIT");
            verify(statement).setInt(3, shipmentId);

            verify(statement).executeUpdate();
        }
    }

    // Test 10: Direct DELIVERED Status Is Rejected
    @Test
    void testUpdateStatusDeliveredRejected() {

        int shipmentId = 10;

        String expected =
                "Use markDelivered() to confirm delivery.";

        IllegalArgumentException actualException =
                assertThrows(
                        IllegalArgumentException.class,
                        () -> shipmentDAO.updateStatus(
                                shipmentId,
                                DeliveryStatus.DELIVERED
                        )
                );

        String actual = actualException.getMessage();

        assertEquals(expected, actual);
    }

    // Test 11: Mark Shipment As Delivered Successfully
    @Test
    void testMarkDelivered() throws Exception {

        int shipmentId = 10;
        int deliveryUserId = 30;
        int orderId = 20;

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

        PreparedStatement findStatement =
                mock(PreparedStatement.class);

        PreparedStatement shipmentStatement =
                mock(PreparedStatement.class);

        PreparedStatement orderStatement =
                mock(PreparedStatement.class);

        ResultSet deliveryResult = mock(ResultSet.class);

        when(connection.prepareStatement(findSql))
                .thenReturn(findStatement);

        when(connection.prepareStatement(shipmentSql))
                .thenReturn(shipmentStatement);

        when(connection.prepareStatement(orderSql))
                .thenReturn(orderStatement);

        when(findStatement.executeQuery())
                .thenReturn(deliveryResult);

        when(deliveryResult.next()).thenReturn(true);

        when(deliveryResult.getString("status"))
                .thenReturn("IN_TRANSIT");

        when(deliveryResult.getString("order_status"))
                .thenReturn("SHIPPED");

        when(deliveryResult.getInt("order_id"))
                .thenReturn(orderId);

        when(shipmentStatement.executeUpdate())
                .thenReturn(1);

        when(orderStatement.executeUpdate())
                .thenReturn(1);

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            boolean expected = true;

            boolean actual =
                    shipmentDAO.markDelivered(
                            shipmentId,
                            deliveryUserId
                    );

            assertEquals(expected, actual);

            verify(connection).setAutoCommit(false);

            verify(findStatement).setInt(1, shipmentId);
            verify(findStatement).setInt(2, deliveryUserId);

            verify(shipmentStatement).setInt(1, shipmentId);
            verify(shipmentStatement).executeUpdate();

            verify(orderStatement).setInt(1, orderId);
            verify(orderStatement).executeUpdate();

            verify(connection).commit();
            verify(connection, never()).rollback();
        }
    }

    // Test 12: Missing Shipment Returns False
    @Test
    void testMarkDeliveredMissingShipment() throws Exception {

        int shipmentId = 99999;
        int deliveryUserId = 30;

        String sql = """
                SELECT s.order_id, s.status, o.status AS order_status
                FROM shipments s
                JOIN orders o ON s.order_id = o.id
                WHERE s.id = ?
                  AND s.delivery_user_id = ?
                FOR UPDATE
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            boolean expected = false;

            boolean actual =
                    shipmentDAO.markDelivered(
                            shipmentId,
                            deliveryUserId
                    );

            assertEquals(expected, actual);

            verify(statement).setInt(1, shipmentId);
            verify(statement).setInt(2, deliveryUserId);

            verify(connection).rollback();
            verify(connection, never()).commit();
        }
    }

    // Test 13: Invalid Delivery Status Rolls Back
    @Test
    void testMarkDeliveredInvalidStatus() throws Exception {

        int shipmentId = 10;
        int deliveryUserId = 30;

        String sql = """
                SELECT s.order_id, s.status, o.status AS order_status
                FROM shipments s
                JOIN orders o ON s.order_id = o.id
                WHERE s.id = ?
                  AND s.delivery_user_id = ?
                FOR UPDATE
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(true);

        when(resultSet.getString("status"))
                .thenReturn("PREPARING");

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            String expected =
                    "Shipment is not in transit.";

            SQLException actualException = assertThrows(
                    SQLException.class,
                    () -> shipmentDAO.markDelivered(
                            shipmentId,
                            deliveryUserId
                    )
            );

            String actual = actualException.getMessage();

            assertEquals(expected, actual);

            verify(connection).rollback();
            verify(connection, never()).commit();
        }
    }
}