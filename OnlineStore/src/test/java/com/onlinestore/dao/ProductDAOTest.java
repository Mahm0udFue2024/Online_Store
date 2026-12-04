package com.onlinestore.dao;

import com.onlinestore.model.Product;
import com.onlinestore.util.DatabaseConnection;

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
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

public class ProductDAOTest {

    private ProductDAO productDAO;

    private Connection connection;
    private PreparedStatement statement;
    private ResultSet resultSet;

    @BeforeEach
    void setUp() {

        productDAO = new ProductDAO();

        connection = mock(Connection.class);
        statement = mock(PreparedStatement.class);
        resultSet = mock(ResultSet.class);
    }

    // Test 1: Find Product By ID
    @Test
    void testFindById() throws Exception {

        int productId = 10;

        when(connection.prepareStatement(anyString()))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(true);

        when(resultSet.getInt("id")).thenReturn(10);
        when(resultSet.getString("name")).thenReturn("Laptop");
        when(resultSet.getString("description"))
                .thenReturn("Gaming Laptop");

        when(resultSet.getBigDecimal("price"))
                .thenReturn(new BigDecimal("15000.00"));

        when(resultSet.getBoolean("is_active"))
                .thenReturn(true);

        when(resultSet.getInt("category_id"))
                .thenReturn(1);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            Product actualProduct =
                    productDAO.findById(productId);

            assertNotNull(actualProduct);

            int expectedId = 10;
            int actualId = actualProduct.getId();

            String expectedName = "Laptop";
            String actualName = actualProduct.getName();

            assertEquals(expectedId, actualId);
            assertEquals(expectedName, actualName);

            verify(statement).setInt(1, productId);
        }
    }

    // Test 2: Missing Product Returns Null
    @Test
    void testFindByIdMissing() throws Exception {

        int productId = 99999;

        when(connection.prepareStatement(anyString()))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            Product expected = null;
            Product actual = productDAO.findById(productId);

            assertEquals(expected, actual);

            verify(statement).setInt(1, productId);
        }
    }

    // Test 3: Find All Active Products
    @Test
    void testFindAll() throws Exception {

        when(connection.prepareStatement(anyString()))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next())
                .thenReturn(true, false);

        when(resultSet.getInt("id"))
                .thenReturn(10);

        when(resultSet.getString("name"))
                .thenReturn("Laptop");

        when(resultSet.getBigDecimal("price"))
                .thenReturn(new BigDecimal("15000.00"));

        when(resultSet.getBoolean("is_active"))
                .thenReturn(true);

        when(resultSet.getInt("category_id"))
                .thenReturn(1);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            List<Product> products = productDAO.findAll();

            int expectedSize = 1;
            int actualSize = products.size();

            boolean expectedActive = true;
            boolean actualActive = products.get(0).isActive();

            assertEquals(expectedSize, actualSize);
            assertEquals(expectedActive, actualActive);
        }
    }

    // Test 4: Find Products By Category
    @Test
    void testFindByCategory() throws Exception {

        int categoryId = 5;

        when(connection.prepareStatement(anyString()))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next())
                .thenReturn(false);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            List<Product> products =
                    productDAO.findByCategory(categoryId);

            int expected = 0;
            int actual = products.size();

            assertEquals(expected, actual);

            verify(statement).setInt(1, categoryId);
        }
    }

    // Test 5: Search Products By Name
    @Test
    void testSearch() throws Exception {

        String keyword = "Laptop";

        when(connection.prepareStatement(anyString()))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next())
                .thenReturn(false);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            List<Product> products =
                    productDAO.search(keyword);

            int expected = 0;
            int actual = products.size();

            assertEquals(expected, actual);

            verify(statement).setString(
                    1, "%Laptop%"
            );
        }
    }

    // Test 6: Save Product And Create Inventory
    @Test
    void testSaveProduct() throws Exception {

        Product product = new Product();

        product.setName("Laptop");
        product.setDescription("Gaming Laptop");
        product.setPrice(new BigDecimal("15000.00"));
        product.setImageUrl("laptop.jpg");
        product.setActive(true);
        product.setCategoryId(1);

        PreparedStatement productStatement =
                mock(PreparedStatement.class);

        PreparedStatement inventoryStatement =
                mock(PreparedStatement.class);

        ResultSet generatedKeys =
                mock(ResultSet.class);

        when(connection.prepareStatement(
                anyString(),
                eq(Statement.RETURN_GENERATED_KEYS)
        )).thenReturn(productStatement);

        when(connection.prepareStatement(
                contains("INSERT INTO inventory")
        )).thenReturn(inventoryStatement);

        when(productStatement.executeUpdate())
                .thenReturn(1);

        when(productStatement.getGeneratedKeys())
                .thenReturn(generatedKeys);

        when(generatedKeys.next())
                .thenReturn(true);

        when(generatedKeys.getInt(1))
                .thenReturn(20);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            boolean expectedSaved = true;
            boolean actualSaved = productDAO.save(product);

            int expectedId = 20;
            int actualId = product.getId();

            assertEquals(expectedSaved, actualSaved);
            assertEquals(expectedId, actualId);

            verify(productStatement).setString(
                    1, "Laptop"
            );

            verify(inventoryStatement).setInt(
                    1, 20
            );

            verify(inventoryStatement).executeUpdate();

            verify(connection).commit();
        }
    }

    // Test 7: Update Product
    @Test
    void testUpdateProduct() throws Exception {

        Product product = new Product();

        product.setId(10);
        product.setName("Updated Laptop");
        product.setDescription("Updated Description");
        product.setPrice(new BigDecimal("18000.00"));
        product.setImageUrl("updated.jpg");
        product.setActive(true);
        product.setCategoryId(1);

        when(connection.prepareStatement(anyString()))
                .thenReturn(statement);

        when(statement.executeUpdate())
                .thenReturn(1);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            boolean expected = true;
            boolean actual = productDAO.update(product);

            assertEquals(expected, actual);

            verify(statement).setString(
                    1, "Updated Laptop"
            );

            verify(statement).setInt(
                    7, 10
            );

            verify(statement).executeUpdate();
        }
    }

    // Test 8: Deactivate Product
    @Test
    void testSetActive() throws Exception {

        int productId = 10;
        boolean active = false;

        when(connection.prepareStatement(anyString()))
                .thenReturn(statement);

        when(statement.executeUpdate())
                .thenReturn(1);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            boolean expected = true;

            boolean actual =
                    productDAO.setActive(productId, active);

            assertEquals(expected, actual);

            verify(statement).setBoolean(1, false);
            verify(statement).setInt(2, productId);
            verify(statement).executeUpdate();
        }
    }

    // Test 9: Delete Missing Product
    @Test
    void testDeleteMissingProduct() throws Exception {

        int productId = 99999;

        when(connection.prepareStatement(anyString()))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next())
                .thenReturn(false);

        try (MockedStatic<DatabaseConnection> database =
                     mockStatic(DatabaseConnection.class)) {

            database.when(DatabaseConnection::getConnection)
                    .thenReturn(connection);

            boolean expected = false;
            boolean actual = productDAO.delete(productId);

            assertEquals(expected, actual);

            verify(statement).setInt(1, productId);

            verify(connection).rollback();

            verify(connection, never()).commit();
        }
    }
}
