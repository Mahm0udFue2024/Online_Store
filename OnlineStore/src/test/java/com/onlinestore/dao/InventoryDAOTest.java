package com.onlinestore.dao;

import com.onlinestore.model.Inventory;
import com.onlinestore.util.DatabaseConnection;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.MockedStatic;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

public class InventoryDAOTest {

    private InventoryDAO inventoryDAO;

    private Connection connection;
    private PreparedStatement statement;
    private ResultSet resultSet;

    @BeforeEach
    void setUp() {

        inventoryDAO = new InventoryDAO();

        connection = mock(Connection.class);
        statement = mock(PreparedStatement.class);
        resultSet = mock(ResultSet.class);
    }

    // Test 1: Find Inventory By Product ID
    @Test
    void testFindByProductId() throws Exception {

        int productId = 10;

        String sql = """
                SELECT *
                FROM inventory
                WHERE product_id = ?
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(true);

        when(resultSet.getInt("id")).thenReturn(5);
        when(resultSet.getInt("product_id")).thenReturn(10);
        when(resultSet.getInt("quantity")).thenReturn(20);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            Inventory actualInventory =
                    inventoryDAO.findByProductId(productId);

            assertNotNull(actualInventory);

            int expectedId = 5;
            int actualId = actualInventory.getId();

            int expectedProductId = 10;
            int actualProductId = actualInventory.getProductId();

            int expectedQuantity = 20;
            int actualQuantity = actualInventory.getQuantity();

            assertEquals(expectedId, actualId);
            assertEquals(expectedProductId, actualProductId);
            assertEquals(expectedQuantity, actualQuantity);

            verify(statement).setInt(1, productId);
            verify(statement).executeQuery();
        }
    }

    // Test 2: Missing Inventory Returns Null
    @Test
    void testFindByProductIdMissing() throws Exception {

        int productId = 99999;

        String sql = """
                SELECT *
                FROM inventory
                WHERE product_id = ?
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            Inventory expected = null;

            Inventory actual =
                    inventoryDAO.findByProductId(productId);

            assertEquals(expected, actual);

            verify(statement).setInt(1, productId);
            verify(statement).executeQuery();
        }
    }

    // Test 3: Find All Inventory Records
    @Test
    void testFindAll() throws Exception {

        String sql = """
                SELECT i.*
                FROM inventory i
                JOIN products p ON i.product_id = p.id
                ORDER BY p.name
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next())
                .thenReturn(true, false);

        when(resultSet.getInt("id")).thenReturn(5);
        when(resultSet.getInt("product_id")).thenReturn(10);
        when(resultSet.getInt("quantity")).thenReturn(20);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            List<Inventory> inventories =
                    inventoryDAO.findAll();

            int expectedSize = 1;
            int actualSize = inventories.size();

            assertEquals(expectedSize, actualSize);

            int expectedProductId = 10;
            int actualProductId =
                    inventories.get(0).getProductId();

            int expectedQuantity = 20;
            int actualQuantity =
                    inventories.get(0).getQuantity();

            assertEquals(expectedProductId, actualProductId);
            assertEquals(expectedQuantity, actualQuantity);

            verify(statement).executeQuery();
        }
    }

    // Test 4: Update Inventory Quantity
    @Test
    void testUpdateQuantity() throws Exception {

        int productId = 10;
        int quantity = 30;

        String sql = """
                UPDATE inventory
                SET quantity = ?,
                    last_updated = CURRENT_TIMESTAMP
                WHERE product_id = ?
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeUpdate())
                .thenReturn(1);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            boolean expected = true;

            boolean actual =
                    inventoryDAO.updateQuantity(productId, quantity);

            assertEquals(expected, actual);

            verify(statement).setInt(1, quantity);
            verify(statement).setInt(2, productId);
            verify(statement).executeUpdate();
        }
    }

    // Test 5: Update Missing Inventory Returns False
    @Test
    void testUpdateQuantityMissing() throws Exception {

        int productId = 99999;
        int quantity = 30;

        String sql = """
                UPDATE inventory
                SET quantity = ?,
                    last_updated = CURRENT_TIMESTAMP
                WHERE product_id = ?
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeUpdate())
                .thenReturn(0);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            boolean expected = false;

            boolean actual =
                    inventoryDAO.updateQuantity(productId, quantity);

            assertEquals(expected, actual);

            verify(statement).setInt(1, quantity);
            verify(statement).setInt(2, productId);
            verify(statement).executeUpdate();
        }
    }

    // Test 6: Negative Inventory Quantity Is Rejected
    @Test
    void testNegativeQuantity() {

        int productId = 10;
        int quantity = -5;

        String expected =
                "Inventory quantity cannot be negative.";

        IllegalArgumentException actualException =
                assertThrows(
                        IllegalArgumentException.class,
                        () -> inventoryDAO.updateQuantity(
                                productId, quantity
                        )
                );

        String actual = actualException.getMessage();

        assertEquals(expected, actual);
    }

    // Test 7: Find Products With Low Stock
    @Test
    void testFindLowStock() throws Exception {

        String sql = """
                SELECT i.*
                FROM inventory i
                JOIN products p ON i.product_id = p.id
                WHERE i.quantity <= 5
                ORDER BY i.quantity ASC, p.name
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next())
                .thenReturn(true, false);

        when(resultSet.getInt("id")).thenReturn(7);
        when(resultSet.getInt("product_id")).thenReturn(15);
        when(resultSet.getInt("quantity")).thenReturn(3);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            List<Inventory> inventories =
                    inventoryDAO.findLowStock();

            int expectedSize = 1;
            int actualSize = inventories.size();

            assertEquals(expectedSize, actualSize);

            int expectedQuantity = 3;
            int actualQuantity =
                    inventories.get(0).getQuantity();

            assertEquals(expectedQuantity, actualQuantity);

            verify(statement).executeQuery();
        }
    }
}