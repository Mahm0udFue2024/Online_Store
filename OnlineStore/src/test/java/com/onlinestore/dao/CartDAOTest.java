package com.onlinestore.dao;

import com.onlinestore.model.Cart;
import com.onlinestore.model.CartItem;
import com.onlinestore.util.DatabaseConnection;
import java.sql.SQLException;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.MockedStatic;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

public class CartDAOTest {

    private CartDAO cartDAO;

    private Connection connection;
    private PreparedStatement statement;
    private ResultSet resultSet;

    @BeforeEach
    void setUp() {

        cartDAO = new CartDAO();

        connection = mock(Connection.class);
        statement = mock(PreparedStatement.class);
        resultSet = mock(ResultSet.class);
    }

    // Helper Method: Mock An Existing Cart
    private void prepareExistingCart(int cartId) throws Exception {

        String lockSql = """
                SELECT id
                FROM carts
                WHERE id = ?
                FOR UPDATE
                """;

        when(connection.prepareStatement(lockSql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(true);
        when(resultSet.getInt("id")).thenReturn(cartId);
    }

    // Test 1: Create Or Get Existing Cart
    @Test
    void testGetOrCreateCart() throws Exception {

        int userId = 10;
        int cartId = 5;

        String insertSql = """
                INSERT INTO carts (user_id, total_amount)
                VALUES (?, 0)
                ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id)
                """;

        String selectSql = """
                SELECT *
                FROM carts
                WHERE id = ?
                """;

        String itemsSql = """
                SELECT
                    ci.id,
                    ci.cart_id,
                    ci.product_id,
                    ci.quantity,
                    p.name AS product_name,
                    p.price
                FROM cart_items ci
                JOIN products p
                    ON ci.product_id = p.id
                WHERE ci.cart_id = ?
                ORDER BY ci.id
                """;

        PreparedStatement insertStatement =
                mock(PreparedStatement.class);

        PreparedStatement selectStatement =
                mock(PreparedStatement.class);

        PreparedStatement itemsStatement =
                mock(PreparedStatement.class);

        Statement idStatement = mock(Statement.class);

        ResultSet idResult = mock(ResultSet.class);
        ResultSet cartResult = mock(ResultSet.class);
        ResultSet itemsResult = mock(ResultSet.class);

        when(connection.prepareStatement(insertSql))
                .thenReturn(insertStatement);

        when(connection.prepareStatement(selectSql))
                .thenReturn(selectStatement);

        when(connection.prepareStatement(itemsSql))
                .thenReturn(itemsStatement);

        when(connection.createStatement())
                .thenReturn(idStatement);

        when(idStatement.executeQuery("SELECT LAST_INSERT_ID()"))
                .thenReturn(idResult);

        when(idResult.next()).thenReturn(true);
        when(idResult.getInt(1)).thenReturn(cartId);

        when(selectStatement.executeQuery())
                .thenReturn(cartResult);

        when(cartResult.next()).thenReturn(true);
        when(cartResult.getInt("id")).thenReturn(cartId);
        when(cartResult.getInt("user_id")).thenReturn(userId);

        when(cartResult.getBigDecimal("total_amount"))
                .thenReturn(BigDecimal.ZERO);

        when(itemsStatement.executeQuery())
                .thenReturn(itemsResult);

        when(itemsResult.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            Cart actualCart = cartDAO.getOrCreateCart(userId);

            assertNotNull(actualCart);

            int expectedCartId = cartId;
            int actualCartId = actualCart.getId();

            int expectedUserId = userId;
            int actualUserId = actualCart.getUserId();

            int expectedItems = 0;
            int actualItems = actualCart.getItems().size();

            assertEquals(expectedCartId, actualCartId);
            assertEquals(expectedUserId, actualUserId);
            assertEquals(expectedItems, actualItems);

            verify(insertStatement).setInt(1, userId);
            verify(insertStatement).executeUpdate();

            verify(selectStatement).setInt(1, cartId);
            verify(itemsStatement).setInt(1, cartId);
        }
    }

    // Test 2: Invalid User ID Is Rejected
    @Test
    void testInvalidUserId() {

        int userId = -1;

        String expected = "Invalid user ID.";

        IllegalArgumentException actualException =
                assertThrows(
                        IllegalArgumentException.class,
                        () -> cartDAO.getOrCreateCart(userId)
                );

        String actual = actualException.getMessage();

        assertEquals(expected, actual);
    }

    // Test 3: Get Cart Items
    @Test
    void testGetItems() throws Exception {

        int cartId = 5;

        String sql = """
                SELECT
                    ci.id,
                    ci.cart_id,
                    ci.product_id,
                    ci.quantity,
                    p.name AS product_name,
                    p.price
                FROM cart_items ci
                JOIN products p
                    ON ci.product_id = p.id
                WHERE ci.cart_id = ?
                ORDER BY ci.id
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(true, false);

        when(resultSet.getInt("id")).thenReturn(7);
        when(resultSet.getInt("cart_id")).thenReturn(cartId);
        when(resultSet.getInt("product_id")).thenReturn(10);
        when(resultSet.getInt("quantity")).thenReturn(2);

        when(resultSet.getString("product_name"))
                .thenReturn("Laptop");

        when(resultSet.getBigDecimal("price"))
                .thenReturn(new BigDecimal("15000.00"));

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            List<CartItem> items = cartDAO.getItems(cartId);

            int expectedSize = 1;
            int actualSize = items.size();

            int expectedProductId = 10;
            int actualProductId = items.get(0).getProductId();

            int expectedQuantity = 2;
            int actualQuantity = items.get(0).getQuantity();

            String expectedName = "Laptop";
            String actualName = items.get(0).getProductName();

            assertEquals(expectedSize, actualSize);
            assertEquals(expectedProductId, actualProductId);
            assertEquals(expectedQuantity, actualQuantity);
            assertEquals(expectedName, actualName);

            verify(statement).setInt(1, cartId);
        }
    }

    // Test 4: Add Product To Cart
    @Test
    void testAddItem() throws Exception {

        int cartId = 5;
        int productId = 10;
        int quantity = 2;

        prepareExistingCart(cartId);

        String checkProductSql = """
                SELECT is_active
                FROM products
                WHERE id = ?
                """;

        String insertSql = """
                INSERT INTO cart_items
                    (cart_id, product_id, quantity)
                VALUES (?, ?, ?)
                ON DUPLICATE KEY UPDATE
                    quantity = quantity + ?
                """;

        String updateTotalSql = """
                UPDATE carts
                SET total_amount = (
                    SELECT COALESCE(
                        SUM(p.price * ci.quantity), 0
                    )
                    FROM cart_items ci
                    JOIN products p
                        ON ci.product_id = p.id
                    WHERE ci.cart_id = ?
                ),
                updated_at = CURRENT_TIMESTAMP
                WHERE id = ?
                """;

        PreparedStatement productStatement =
                mock(PreparedStatement.class);

        PreparedStatement insertStatement =
                mock(PreparedStatement.class);

        PreparedStatement totalStatement =
                mock(PreparedStatement.class);

        ResultSet productResult = mock(ResultSet.class);

        when(connection.prepareStatement(checkProductSql))
                .thenReturn(productStatement);

        when(connection.prepareStatement(insertSql))
                .thenReturn(insertStatement);

        when(connection.prepareStatement(updateTotalSql))
                .thenReturn(totalStatement);

        when(productStatement.executeQuery())
                .thenReturn(productResult);

        when(productResult.next()).thenReturn(true);

        when(productResult.getBoolean("is_active"))
                .thenReturn(true);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            boolean expected = true;

            boolean actual =
                    cartDAO.addItem(cartId, productId, quantity);

            assertEquals(expected, actual);

            verify(productStatement).setInt(1, productId);

            verify(insertStatement).setInt(1, cartId);
            verify(insertStatement).setInt(2, productId);
            verify(insertStatement).setInt(3, quantity);
            verify(insertStatement).setInt(4, quantity);

            verify(insertStatement).executeUpdate();

            verify(totalStatement).setInt(1, cartId);
            verify(totalStatement).setInt(2, cartId);
            verify(totalStatement).executeUpdate();

            verify(connection).commit();
            verify(connection, never()).rollback();
        }
    }

    // Test 5: Zero Quantity Is Rejected
    @Test
    void testAddItemWithZeroQuantity() {

        int cartId = 5;
        int productId = 10;
        int quantity = 0;

        String expected = "Quantity must be greater than zero.";

        IllegalArgumentException actualException =
                assertThrows(
                        IllegalArgumentException.class,
                        () -> cartDAO.addItem(
                                cartId, productId, quantity
                        )
                );

        String actual = actualException.getMessage();

        assertEquals(expected, actual);
    }

    // Test 6: Inactive Product Is Rejected
    @Test
    void testAddInactiveProduct() throws Exception {

        int cartId = 5;
        int productId = 10;

        prepareExistingCart(cartId);

        String checkProductSql = """
                SELECT is_active
                FROM products
                WHERE id = ?
                """;

        PreparedStatement productStatement =
                mock(PreparedStatement.class);

        ResultSet productResult = mock(ResultSet.class);

        when(connection.prepareStatement(checkProductSql))
                .thenReturn(productStatement);

        when(productStatement.executeQuery())
                .thenReturn(productResult);

        when(productResult.next()).thenReturn(true);

        when(productResult.getBoolean("is_active"))
                .thenReturn(false);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            String expected =
                    "Inactive products cannot be added.";

            SQLException actualException = assertThrows(
                    SQLException.class,
                    () -> cartDAO.addItem(cartId, productId, 2)
            );

            String actual = actualException.getMessage();

            assertEquals(expected, actual);

            verify(connection).rollback();
            verify(connection, never()).commit();
        }
    }

    // Test 7: Update Cart Item Quantity
    @Test
    void testUpdateQuantity() throws Exception {

        int cartId = 5;
        int productId = 10;
        int quantity = 4;

        prepareExistingCart(cartId);

        String updateSql = """
                UPDATE cart_items
                SET quantity = ?
                WHERE cart_id = ?
                  AND product_id = ?
                """;

        String updateTotalSql = """
                UPDATE carts
                SET total_amount = (
                    SELECT COALESCE(
                        SUM(p.price * ci.quantity), 0
                    )
                    FROM cart_items ci
                    JOIN products p
                        ON ci.product_id = p.id
                    WHERE ci.cart_id = ?
                ),
                updated_at = CURRENT_TIMESTAMP
                WHERE id = ?
                """;

        PreparedStatement updateStatement =
                mock(PreparedStatement.class);

        PreparedStatement totalStatement =
                mock(PreparedStatement.class);

        when(connection.prepareStatement(updateSql))
                .thenReturn(updateStatement);

        when(connection.prepareStatement(updateTotalSql))
                .thenReturn(totalStatement);

        when(updateStatement.executeUpdate())
                .thenReturn(1);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            boolean expected = true;

            boolean actual =
                    cartDAO.updateQuantity(
                            cartId, productId, quantity
                    );

            assertEquals(expected, actual);

            verify(updateStatement).setInt(1, quantity);
            verify(updateStatement).setInt(2, cartId);
            verify(updateStatement).setInt(3, productId);
            verify(updateStatement).executeUpdate();

            verify(totalStatement).executeUpdate();

            verify(connection).commit();
        }
    }

    // Test 8: Remove Product From Cart
    @Test
    void testRemoveItem() throws Exception {

        int cartId = 5;
        int productId = 10;

        prepareExistingCart(cartId);

        String deleteSql = """
                DELETE FROM cart_items
                WHERE cart_id = ?
                  AND product_id = ?
                """;

        String updateTotalSql = """
                UPDATE carts
                SET total_amount = (
                    SELECT COALESCE(
                        SUM(p.price * ci.quantity), 0
                    )
                    FROM cart_items ci
                    JOIN products p
                        ON ci.product_id = p.id
                    WHERE ci.cart_id = ?
                ),
                updated_at = CURRENT_TIMESTAMP
                WHERE id = ?
                """;

        PreparedStatement deleteStatement =
                mock(PreparedStatement.class);

        PreparedStatement totalStatement =
                mock(PreparedStatement.class);

        when(connection.prepareStatement(deleteSql))
                .thenReturn(deleteStatement);

        when(connection.prepareStatement(updateTotalSql))
                .thenReturn(totalStatement);

        when(deleteStatement.executeUpdate())
                .thenReturn(1);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            boolean expected = true;
            boolean actual =
                    cartDAO.removeItem(cartId, productId);

            assertEquals(expected, actual);

            verify(deleteStatement).setInt(1, cartId);
            verify(deleteStatement).setInt(2, productId);
            verify(deleteStatement).executeUpdate();

            verify(totalStatement).executeUpdate();

            verify(connection).commit();
        }
    }

    // Test 9: Clear Cart
    @Test
    void testClearCart() throws Exception {

        int cartId = 5;

        prepareExistingCart(cartId);

        String clearSql = """
                DELETE FROM cart_items
                WHERE cart_id = ?
                """;

        String updateTotalSql = """
                UPDATE carts
                SET total_amount = (
                    SELECT COALESCE(
                        SUM(p.price * ci.quantity), 0
                    )
                    FROM cart_items ci
                    JOIN products p
                        ON ci.product_id = p.id
                    WHERE ci.cart_id = ?
                ),
                updated_at = CURRENT_TIMESTAMP
                WHERE id = ?
                """;

        PreparedStatement clearStatement =
                mock(PreparedStatement.class);

        PreparedStatement totalStatement =
                mock(PreparedStatement.class);

        when(connection.prepareStatement(clearSql))
                .thenReturn(clearStatement);

        when(connection.prepareStatement(updateTotalSql))
                .thenReturn(totalStatement);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            boolean expected = true;
            boolean actual = cartDAO.clear(cartId);

            assertEquals(expected, actual);

            verify(clearStatement).setInt(1, cartId);
            verify(clearStatement).executeUpdate();

            verify(totalStatement).executeUpdate();

            verify(connection).commit();
        }
    }

    // Test 10: Adding To Missing Cart Rolls Back
    @Test
    void testAddItemToMissingCart() throws Exception {

        int cartId = 99999;
        int productId = 10;
        int quantity = 2;

        String lockSql = """
                SELECT id
                FROM carts
                WHERE id = ?
                FOR UPDATE
                """;

        when(connection.prepareStatement(lockSql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            String expected = "Cart not found.";

            SQLException actualException = assertThrows(
                    SQLException.class,
                    () -> cartDAO.addItem(
                            cartId, productId, quantity
                    )
            );

            String actual = actualException.getMessage();

            assertEquals(expected, actual);

            verify(statement).setInt(1, cartId);

            verify(connection).rollback();
            verify(connection, never()).commit();
        }
    }
}