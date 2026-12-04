package com.onlinestore.dao;

import com.onlinestore.model.Order;
import com.onlinestore.model.OrderItem;
import com.onlinestore.model.enums.OrderStatus;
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
import java.sql.Statement;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

public class OrderDAOTest {

    private OrderDAO orderDAO;
    private Connection connection;

    private Map<String, PreparedStatement> statements;
    private Map<String, PreparedStatement> generatedKeyStatements;

    @BeforeEach
    void setUp() throws Exception {

        orderDAO = new OrderDAO();
        connection = mock(Connection.class);

        statements = new LinkedHashMap<>();
        generatedKeyStatements = new LinkedHashMap<>();

        when(connection.prepareStatement(anyString()))
                .thenAnswer(invocation -> {

                    String sql = invocation.getArgument(0);

                    return findStatement(statements, sql);
                });

        when(connection.prepareStatement(
                anyString(),
                eq(Statement.RETURN_GENERATED_KEYS)
        )).thenAnswer(invocation -> {

            String sql = invocation.getArgument(0);

            return findStatement(generatedKeyStatements, sql);
        });
    }

    // Helper Method: Find The Prepared Statement For A SQL Query
    private PreparedStatement findStatement(
            Map<String, PreparedStatement> registered,
            String sql
    ) throws SQLException {

        for (Map.Entry<String, PreparedStatement> entry
                : registered.entrySet()) {

            if (sql.contains(entry.getKey())) {
                return entry.getValue();
            }
        }

        throw new SQLException(
                "Unexpected SQL in unit test: " + sql
        );
    }

    // Helper Method: Prepare A Query Result
    private PreparedStatement prepareQuery(
            String sqlFragment,
            ResultSet resultSet
    ) throws SQLException {

        PreparedStatement statement =
                mock(PreparedStatement.class);

        statements.put(sqlFragment, statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        return statement;
    }

    // Helper Method: Prepare An Update Result
    private PreparedStatement prepareUpdate(
            String sqlFragment,
            int affectedRows
    ) throws SQLException {

        PreparedStatement statement =
                mock(PreparedStatement.class);

        statements.put(sqlFragment, statement);

        when(statement.executeUpdate())
                .thenReturn(affectedRows);

        return statement;
    }

    // Helper Method: Prepare An Insert With Generated Keys
    private PreparedStatement prepareInsert(
            String sqlFragment,
            int generatedId
    ) throws SQLException {

        PreparedStatement statement =
                mock(PreparedStatement.class);

        ResultSet keys = mock(ResultSet.class);

        generatedKeyStatements.put(sqlFragment, statement);

        when(statement.executeUpdate()).thenReturn(1);
        when(statement.getGeneratedKeys()).thenReturn(keys);

        when(keys.next()).thenReturn(true);
        when(keys.getInt(1)).thenReturn(generatedId);

        return statement;
    }

    // Helper Method: Mock Database Connection
    private MockedStatic<DatabaseConnection> mockDatabase() {

        MockedStatic<DatabaseConnection> database =
                mockStatic(DatabaseConnection.class);

        database.when(DatabaseConnection::getConnection)
                .thenReturn(connection);

        return database;
    }

    // Helper Method: Prepare An Order ResultSet
    private ResultSet orderResult(
            int orderId,
            int userId,
            OrderStatus status
    ) throws SQLException {

        ResultSet resultSet = mock(ResultSet.class);

        when(resultSet.next()).thenReturn(true, false);

        when(resultSet.getInt("id")).thenReturn(orderId);
        when(resultSet.getInt("user_id")).thenReturn(userId);

        when(resultSet.getBigDecimal("total_amount"))
                .thenReturn(new BigDecimal("200.00"));

        when(resultSet.getString("status"))
                .thenReturn(status.name());

        when(resultSet.getString("shipping_address"))
                .thenReturn("Test Address");

        return resultSet;
    }

    // Helper Method: Prepare Checkout Data
    private void prepareCheckout(int availableStock)
            throws SQLException {

        ResultSet userResult = mock(ResultSet.class);

        when(userResult.next()).thenReturn(true);
        when(userResult.getBoolean("is_active"))
                .thenReturn(true);
        when(userResult.getString("role"))
                .thenReturn("CUSTOMER");

        prepareQuery(
                "SELECT role, is_active",
                userResult
        );

        ResultSet cartResult = mock(ResultSet.class);

        when(cartResult.next()).thenReturn(true);
        when(cartResult.getInt("id")).thenReturn(5);

        prepareQuery(
                "FROM carts",
                cartResult
        );

        ResultSet cartItemsResult = mock(ResultSet.class);

        when(cartItemsResult.next())
                .thenReturn(true, false);

        when(cartItemsResult.getInt("product_id"))
                .thenReturn(10);

        when(cartItemsResult.getInt("quantity"))
                .thenReturn(2);

        prepareQuery(
                "SELECT product_id, quantity",
                cartItemsResult
        );

        ResultSet productResult = mock(ResultSet.class);

        when(productResult.next()).thenReturn(true);

        when(productResult.getBoolean("is_active"))
                .thenReturn(true);

        when(productResult.getInt("stock"))
                .thenReturn(availableStock);

        when(productResult.getString("name"))
                .thenReturn("Laptop");

        when(productResult.getBigDecimal("price"))
                .thenReturn(new BigDecimal("100.00"));

        prepareQuery(
                "i.quantity AS stock",
                productResult
        );
    }

    // Test 1: Find Orders By User
    @Test
    void testFindByUser() throws Exception {

        int userId = 10;

        ResultSet resultSet =
                orderResult(20, userId, OrderStatus.PENDING);

        PreparedStatement statement = prepareQuery(
                "FROM orders",
                resultSet
        );

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            List<Order> orders = orderDAO.findByUser(userId);

            int expectedSize = 1;
            int actualSize = orders.size();

            int expectedUserId = userId;
            int actualUserId = orders.get(0).getUserId();

            assertEquals(expectedSize, actualSize);
            assertEquals(expectedUserId, actualUserId);

            verify(statement).setInt(1, userId);
        }
    }

    // Test 2: Find Order By ID With Its Items
    @Test
    void testFindById() throws Exception {

        int orderId = 20;

        ResultSet orderRows =
                orderResult(orderId, 10, OrderStatus.PENDING);

        ResultSet itemRows = mock(ResultSet.class);

        when(itemRows.next()).thenReturn(true, false);

        when(itemRows.getInt("id")).thenReturn(30);
        when(itemRows.getInt("order_id")).thenReturn(orderId);
        when(itemRows.getInt("product_id")).thenReturn(40);
        when(itemRows.getInt("quantity")).thenReturn(2);

        when(itemRows.getString("product_name"))
                .thenReturn("Laptop");

        when(itemRows.getBigDecimal("price"))
                .thenReturn(new BigDecimal("100.00"));

        prepareQuery("SELECT *\n", orderRows);
        prepareQuery("FROM order_items", itemRows);

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            Order actualOrder = orderDAO.findById(orderId);

            assertNotNull(actualOrder);

            int expectedId = orderId;
            int actualId = actualOrder.getId();

            int expectedItems = 1;
            int actualItems = actualOrder.getItems().size();

            int expectedProductId = 40;
            int actualProductId =
                    actualOrder.getItems().get(0).getProductId();

            assertEquals(expectedId, actualId);
            assertEquals(expectedItems, actualItems);
            assertEquals(expectedProductId, actualProductId);
        }
    }

    // Test 3: Missing Order Returns Null
    @Test
    void testFindByIdMissing() throws Exception {

        int orderId = 99999;

        ResultSet resultSet = mock(ResultSet.class);

        when(resultSet.next()).thenReturn(false);

        PreparedStatement statement = prepareQuery(
                "FROM orders",
                resultSet
        );

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            Order expected = null;
            Order actual = orderDAO.findById(orderId);

            assertEquals(expected, actual);

            verify(statement).setInt(1, orderId);
        }
    }

    // Test 4: Find All Orders
    @Test
    void testFindAll() throws Exception {

        ResultSet resultSet =
                orderResult(20, 10, OrderStatus.PENDING);

        prepareQuery(
                "FROM orders",
                resultSet
        );

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            List<Order> orders = orderDAO.findAll();

            int expectedSize = 1;
            int actualSize = orders.size();

            int expectedId = 20;
            int actualId = orders.get(0).getId();

            assertEquals(expectedSize, actualSize);
            assertEquals(expectedId, actualId);
        }
    }

    // Test 5: Get Order Items
    @Test
    void testGetItems() throws Exception {

        int orderId = 20;

        ResultSet resultSet = mock(ResultSet.class);

        when(resultSet.next()).thenReturn(true, false);

        when(resultSet.getInt("id")).thenReturn(30);
        when(resultSet.getInt("order_id")).thenReturn(orderId);
        when(resultSet.getInt("product_id")).thenReturn(40);
        when(resultSet.getInt("quantity")).thenReturn(2);

        when(resultSet.getString("product_name"))
                .thenReturn("Laptop");

        when(resultSet.getBigDecimal("price"))
                .thenReturn(new BigDecimal("100.00"));

        PreparedStatement statement = prepareQuery(
                "FROM order_items",
                resultSet
        );

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            List<OrderItem> items =
                    orderDAO.getItems(orderId);

            int expectedSize = 1;
            int actualSize = items.size();

            String expectedName = "Laptop";
            String actualName = items.get(0).getProductName();

            int expectedQuantity = 2;
            int actualQuantity = items.get(0).getQuantity();

            assertEquals(expectedSize, actualSize);
            assertEquals(expectedName, actualName);
            assertEquals(expectedQuantity, actualQuantity);

            verify(statement).setInt(1, orderId);
        }
    }

    // Test 6: Create Order Successfully
    @Test
    void testCreateOrder() throws Exception {

        int userId = 10;
        int expectedOrderId = 50;

        prepareCheckout(10);

        PreparedStatement orderInsert =
                prepareInsert("INSERT INTO orders", expectedOrderId);

        PreparedStatement itemInsert =
                prepareInsert("INSERT INTO order_items", 60);

        PreparedStatement paymentInsert =
                prepareUpdate("INSERT INTO payments", 1);

        PreparedStatement inventoryUpdate =
                prepareUpdate("UPDATE inventory", 1);

        PreparedStatement clearCart =
                prepareUpdate("DELETE FROM cart_items", 1);

        PreparedStatement resetCart =
                prepareUpdate("UPDATE carts", 1);

        ResultSet createdOrderRows =
                orderResult(
                        expectedOrderId,
                        userId,
                        OrderStatus.PENDING
                );

        prepareQuery(
                "SELECT *",
                createdOrderRows
        );

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            Order actualOrder = orderDAO.createOrder(
                    userId,
                    "Test Address",
                    "CASH_ON_DELIVERY",
                    PaymentStatus.PENDING
            );

            assertNotNull(actualOrder);

            int actualOrderId = actualOrder.getId();

            int expectedItems = 1;
            int actualItems = actualOrder.getItems().size();

            BigDecimal expectedTotal =
                    new BigDecimal("200.00");

            BigDecimal actualTotal =
                    actualOrder.getTotalAmount();

            assertEquals(expectedOrderId, actualOrderId);
            assertEquals(expectedItems, actualItems);

            int expectedComparison = 0;
            int actualComparison =
                    expectedTotal.compareTo(actualTotal);

            assertEquals(expectedComparison, actualComparison);

            verify(orderInsert).executeUpdate();
            verify(itemInsert).executeUpdate();
            verify(paymentInsert).executeUpdate();

            verify(inventoryUpdate).setInt(1, 2);
            verify(inventoryUpdate).setInt(2, 10);
            verify(inventoryUpdate).setInt(3, 2);

            verify(clearCart).setInt(1, 5);
            verify(resetCart).setInt(1, 5);

            verify(connection).commit();
            verify(connection, never()).rollback();
        }
    }

    // Test 7: Invalid User ID Is Rejected
    @Test
    void testCreateOrderInvalidUser() {

        int userId = -1;

        String expected = "Invalid user.";

        IllegalArgumentException actualException =
                assertThrows(
                        IllegalArgumentException.class,
                        () -> orderDAO.createOrder(
                                userId,
                                "Test Address",
                                "CARD",
                                PaymentStatus.PENDING
                        )
                );

        String actual = actualException.getMessage();

        assertEquals(expected, actual);
    }

    // Test 8: Blank Shipping Address Is Rejected
    @Test
    void testCreateOrderBlankAddress() {

        String expected =
                "Shipping address is required.";

        IllegalArgumentException actualException =
                assertThrows(
                        IllegalArgumentException.class,
                        () -> orderDAO.createOrder(
                                10,
                                "   ",
                                "CARD",
                                PaymentStatus.PENDING
                        )
                );

        String actual = actualException.getMessage();

        assertEquals(expected, actual);
    }

    // Test 9: Invalid Payment Method Is Rejected
    @Test
    void testCreateOrderInvalidPaymentMethod() {

        String expected = "Invalid payment method.";

        IllegalArgumentException actualException =
                assertThrows(
                        IllegalArgumentException.class,
                        () -> orderDAO.createOrder(
                                10,
                                "Test Address",
                                "BITCOIN",
                                PaymentStatus.PENDING
                        )
                );

        String actual = actualException.getMessage();

        assertEquals(expected, actual);
    }

    // Test 10: Empty Shopping Cart Rolls Back
    @Test
    void testCreateOrderEmptyCart() throws Exception {

        ResultSet userRows = mock(ResultSet.class);

        when(userRows.next()).thenReturn(true);
        when(userRows.getBoolean("is_active"))
                .thenReturn(true);
        when(userRows.getString("role"))
                .thenReturn("CUSTOMER");

        prepareQuery("SELECT role, is_active", userRows);

        ResultSet cartRows = mock(ResultSet.class);

        when(cartRows.next()).thenReturn(true);
        when(cartRows.getInt("id")).thenReturn(5);

        prepareQuery("FROM carts", cartRows);

        ResultSet itemRows = mock(ResultSet.class);

        when(itemRows.next()).thenReturn(false);

        prepareQuery("SELECT product_id, quantity", itemRows);

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            String expected = "Shopping cart is empty.";

            SQLException actualException = assertThrows(
                    SQLException.class,
                    () -> orderDAO.createOrder(
                            10,
                            "Test Address",
                            "CARD",
                            PaymentStatus.PENDING
                    )
            );

            String actual = actualException.getMessage();

            assertEquals(expected, actual);

            verify(connection).rollback();
            verify(connection, never()).commit();
        }
    }

    // Test 11: Insufficient Stock Rolls Back
    @Test
    void testCreateOrderInsufficientStock() throws Exception {

        prepareCheckout(1);

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            String expected = "Insufficient stock for: Laptop";

            SQLException actualException = assertThrows(
                    SQLException.class,
                    () -> orderDAO.createOrder(
                            10,
                            "Test Address",
                            "CARD",
                            PaymentStatus.PENDING
                    )
            );

            String actual = actualException.getMessage();

            assertEquals(expected, actual);

            verify(connection).rollback();
            verify(connection, never()).commit();
        }
    }

    // Test 12: Invalid Order Status Is Rejected
    @Test
    void testUpdateStatusInvalid() {

        String expected =
                "Valid order and status are required.";

        IllegalArgumentException actualException =
                assertThrows(
                        IllegalArgumentException.class,
                        () -> orderDAO.updateStatus(
                                10,
                                null
                        )
                );

        String actual = actualException.getMessage();

        assertEquals(expected, actual);
    }

    // Test 13: Update Status Of Missing Order Returns False
    @Test
    void testUpdateStatusMissingOrder() throws Exception {

        int orderId = 99999;

        ResultSet resultSet = mock(ResultSet.class);

        when(resultSet.next()).thenReturn(false);

        PreparedStatement statement = prepareQuery(
                "SELECT status FROM orders",
                resultSet
        );

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            boolean expected = false;

            boolean actual = orderDAO.updateStatus(
                    orderId,
                    OrderStatus.SHIPPED
            );

            assertEquals(expected, actual);

            verify(statement).setInt(1, orderId);

            verify(connection).rollback();
            verify(connection, never()).commit();
        }
    }

    // Test 14: Confirm Payment With Another User Returns False
    @Test
    void testConfirmDemoPaymentWrongUser() throws Exception {

        int orderId = 20;
        int wrongUserId = 99;

        ResultSet resultSet = mock(ResultSet.class);

        when(resultSet.next()).thenReturn(false);

        PreparedStatement statement = prepareQuery(
                "SELECT status FROM orders",
                resultSet
        );

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            boolean expected = false;

            boolean actual = orderDAO.confirmDemoPayment(
                    orderId,
                    wrongUserId
            );

            assertEquals(expected, actual);

            verify(statement).setInt(1, orderId);
            verify(statement).setInt(2, wrongUserId);

            verify(connection).rollback();
            verify(connection, never()).commit();
        }
    }

    // Test 15: Cancel Missing Order Returns False
    @Test
    void testCancelPendingOrderMissing() throws Exception {

        int orderId = 99999;

        ResultSet resultSet = mock(ResultSet.class);

        when(resultSet.next()).thenReturn(false);

        PreparedStatement statement = prepareQuery(
                "SELECT status FROM orders",
                resultSet
        );

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            boolean expected = false;

            boolean actual =
                    orderDAO.cancelPendingOrder(orderId);

            assertEquals(expected, actual);

            verify(statement).setInt(1, orderId);

            verify(connection).rollback();
            verify(connection, never()).commit();
        }
    }

    // Test 16: Count Orders By Status
    @Test
    void testCountByStatus() throws Exception {

        OrderStatus status = OrderStatus.PENDING;

        ResultSet resultSet = mock(ResultSet.class);

        when(resultSet.next()).thenReturn(true);
        when(resultSet.getInt(1)).thenReturn(5);

        PreparedStatement statement = prepareQuery(
                "SELECT COUNT(*)",
                resultSet
        );

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            int expected = 5;
            int actual = orderDAO.countByStatus(status);

            assertEquals(expected, actual);

            verify(statement).setString(1, "PENDING");
        }
    }

    // Test 17: Calculate Total Sales
    @Test
    void testSumTotalSales() throws Exception {

        ResultSet resultSet = mock(ResultSet.class);

        when(resultSet.next()).thenReturn(true);

        when(resultSet.getBigDecimal(1))
                .thenReturn(new BigDecimal("1500.00"));

        PreparedStatement statement = prepareQuery(
                "SELECT COALESCE(SUM(o.total_amount), 0)",
                resultSet
        );

        try (MockedStatic<DatabaseConnection> database =
                     mockDatabase()) {

            BigDecimal expected = new BigDecimal("1500.00");
            BigDecimal actual = orderDAO.sumTotalSales();

            int expectedComparison = 0;
            int actualComparison = expected.compareTo(actual);

            assertEquals(expectedComparison, actualComparison);

            verify(statement).executeQuery();
        }
    }
}