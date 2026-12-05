package com.onlinestore.dao;

import com.onlinestore.model.Category;
import com.onlinestore.util.DatabaseConnection;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.MockedStatic;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

public class CategoryDAOTest {

    private CategoryDAO categoryDAO;

    private Connection connection;
    private PreparedStatement statement;
    private ResultSet resultSet;

    @BeforeEach
    void setUp() {

        categoryDAO = new CategoryDAO();

        connection = mock(Connection.class);
        statement = mock(PreparedStatement.class);
        resultSet = mock(ResultSet.class);
    }

    // ==========================================
    // HELPER: MOCK DATABASE CONNECTION
    // ==========================================

    private MockedStatic<DatabaseConnection> mockDatabase() {

        MockedStatic<DatabaseConnection> database =
                mockStatic(DatabaseConnection.class);

        database.when(DatabaseConnection::getConnection)
                .thenReturn(connection);

        return database;
    }

    // ==========================================
    // HELPER: PREPARE CATEGORY RESULT
    // ==========================================

    private void prepareCategoryResult() throws SQLException {

        when(resultSet.getInt("id")).thenReturn(10);

        when(resultSet.getString("name"))
                .thenReturn("Electronics");

        when(resultSet.getString("description"))
                .thenReturn("Electronic devices");
    }

    // ==========================================
    // TEST 1: FIND ALL CATEGORIES
    // ==========================================

    @Test
    void testFindAll() throws Exception {

        String sql =
                "SELECT * FROM categories ORDER BY id";

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next())
                .thenReturn(true, false);

        prepareCategoryResult();

        try (MockedStatic<DatabaseConnection> ignored =
                     mockDatabase()) {

            List<Category> categories =
                    categoryDAO.findAll();

            assertNotNull(categories);
            assertEquals(1, categories.size());

            assertEquals(
                    10,
                    categories.get(0).getId()
            );

            assertEquals(
                    "Electronics",
                    categories.get(0).getName()
            );

            verify(statement).executeQuery();
        }
    }

    // ==========================================
    // TEST 2: FIND ALL WHEN TABLE IS EMPTY
    // ==========================================

    @Test
    void testFindAllEmpty() throws Exception {

        String sql =
                "SELECT * FROM categories ORDER BY id";

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> ignored =
                     mockDatabase()) {

            List<Category> categories =
                    categoryDAO.findAll();

            assertNotNull(categories);
            assertTrue(categories.isEmpty());
        }
    }

    // ==========================================
    // TEST 3: FIND CATEGORY BY ID
    // ==========================================

    @Test
    void testFindById() throws Exception {

        String sql =
                "SELECT * FROM categories WHERE id = ?";

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(true);

        prepareCategoryResult();

        try (MockedStatic<DatabaseConnection> ignored =
                     mockDatabase()) {

            Category category =
                    categoryDAO.findById(10);

            assertNotNull(category);

            assertEquals(10, category.getId());

            assertEquals(
                    "Electronics",
                    category.getName()
            );

            assertEquals(
                    "Electronic devices",
                    category.getDescription()
            );

            verify(statement).setInt(1, 10);
        }
    }

    // ==========================================
    // TEST 4: CATEGORY NOT FOUND
    // ==========================================

    @Test
    void testFindByIdNotFound() throws Exception {

        String sql =
                "SELECT * FROM categories WHERE id = ?";

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> ignored =
                     mockDatabase()) {

            Category category =
                    categoryDAO.findById(999);

            assertNull(category);

            verify(statement).setInt(1, 999);
        }
    }

    // ==========================================
    // TEST 5: SAVE CATEGORY SUCCESSFULLY
    // ==========================================

    @Test
    void testSaveCategory() throws Exception {

        Category category = new Category();

        category.setName("Electronics");
        category.setDescription("Electronic devices");

        String sql = """
                INSERT INTO categories (name, description)
                VALUES (?, ?)
                """;

        when(connection.prepareStatement(
                sql,
                Statement.RETURN_GENERATED_KEYS
        )).thenReturn(statement);

        when(statement.executeUpdate()).thenReturn(1);

        when(statement.getGeneratedKeys())
                .thenReturn(resultSet);

        when(resultSet.next()).thenReturn(true);

        when(resultSet.getInt(1)).thenReturn(15);

        try (MockedStatic<DatabaseConnection> ignored =
                     mockDatabase()) {

            boolean saved =
                    categoryDAO.save(category);

            assertTrue(saved);

            assertEquals(
                    15,
                    category.getId()
            );

            verify(statement).setString(
                    1,
                    "Electronics"
            );

            verify(statement).setString(
                    2,
                    "Electronic devices"
            );

            verify(statement).executeUpdate();
        }
    }

    // ==========================================
    // TEST 6: SAVE CATEGORY FAILURE
    // ==========================================

    @Test
    void testSaveCategoryFailure() throws Exception {

        Category category = new Category();

        category.setName("Electronics");
        category.setDescription("Devices");

        when(connection.prepareStatement(
                contains("INSERT INTO categories"),
                eq(Statement.RETURN_GENERATED_KEYS)
        )).thenReturn(statement);

        when(statement.executeUpdate()).thenReturn(0);

        try (MockedStatic<DatabaseConnection> ignored =
                     mockDatabase()) {

            boolean saved =
                    categoryDAO.save(category);

            assertFalse(saved);

            verify(statement, never())
                    .getGeneratedKeys();
        }
    }

    // ==========================================
    // TEST 7: UPDATE CATEGORY SUCCESSFULLY
    // ==========================================

    @Test
    void testUpdateCategory() throws Exception {

        Category category = new Category(
                10,
                "Computers",
                "Laptops and desktops"
        );

        String sql = """
                UPDATE categories
                SET name = ?, description = ?
                WHERE id = ?
                """;

        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeUpdate()).thenReturn(1);

        try (MockedStatic<DatabaseConnection> ignored =
                     mockDatabase()) {

            boolean updated =
                    categoryDAO.update(category);

            assertTrue(updated);

            verify(statement).setString(
                    1,
                    "Computers"
            );

            verify(statement).setString(
                    2,
                    "Laptops and desktops"
            );

            verify(statement).setInt(3, 10);
        }
    }

    // ==========================================
    // TEST 8: UPDATE MISSING CATEGORY
    // ==========================================

    @Test
    void testUpdateCategoryNotFound() throws Exception {

        Category category = new Category(
                999,
                "Unknown",
                "Unknown category"
        );

        when(connection.prepareStatement(
                contains("UPDATE categories")
        )).thenReturn(statement);

        when(statement.executeUpdate()).thenReturn(0);

        try (MockedStatic<DatabaseConnection> ignored =
                     mockDatabase()) {

            assertFalse(
                    categoryDAO.update(category)
            );
        }
    }

    // ==========================================
    // TEST 9: DELETE CATEGORY SUCCESSFULLY
    // ==========================================

    @Test
    void testDeleteCategory() throws Exception {

        PreparedStatement checkStatement =
                mock(PreparedStatement.class);

        PreparedStatement deleteStatement =
                mock(PreparedStatement.class);

        ResultSet countResult =
                mock(ResultSet.class);

        String checkSql =
                "SELECT COUNT(*) FROM products WHERE category_id = ?";

        String deleteSql =
                "DELETE FROM categories WHERE id = ?";

        when(connection.prepareStatement(checkSql))
                .thenReturn(checkStatement);

        when(connection.prepareStatement(deleteSql))
                .thenReturn(deleteStatement);

        when(checkStatement.executeQuery())
                .thenReturn(countResult);

        when(countResult.next()).thenReturn(true);

        when(countResult.getInt(1)).thenReturn(0);

        when(deleteStatement.executeUpdate())
                .thenReturn(1);

        try (MockedStatic<DatabaseConnection> ignored =
                     mockDatabase()) {

            boolean deleted =
                    categoryDAO.delete(10);

            assertTrue(deleted);

            verify(connection).setAutoCommit(false);

            verify(checkStatement).setInt(1, 10);

            verify(deleteStatement).setInt(1, 10);

            verify(connection).commit();

            verify(connection, never()).rollback();
        }
    }

    // ==========================================
    // TEST 10: DELETE CATEGORY WITH PRODUCTS
    // ==========================================

    @Test
    void testDeleteCategoryWithProducts() throws Exception {

        PreparedStatement checkStatement =
                mock(PreparedStatement.class);

        PreparedStatement deleteStatement =
                mock(PreparedStatement.class);

        ResultSet countResult =
                mock(ResultSet.class);

        String checkSql =
                "SELECT COUNT(*) FROM products WHERE category_id = ?";

        String deleteSql =
                "DELETE FROM categories WHERE id = ?";

        when(connection.prepareStatement(checkSql))
                .thenReturn(checkStatement);

        when(connection.prepareStatement(deleteSql))
                .thenReturn(deleteStatement);

        when(checkStatement.executeQuery())
                .thenReturn(countResult);

        when(countResult.next()).thenReturn(true);

        when(countResult.getInt(1)).thenReturn(3);

        try (MockedStatic<DatabaseConnection> ignored =
                     mockDatabase()) {

            SQLException exception =
                    assertThrows(
                            SQLException.class,
                            () -> categoryDAO.delete(10)
                    );

            assertTrue(
                    exception.getMessage()
                            .contains("Category has products")
            );

            verify(connection).rollback();

            verify(connection, never()).commit();

            verify(connection, never())
                    .prepareStatement(deleteSql);
        }
    }

    // ==========================================
    // TEST 11: DELETE MISSING CATEGORY
    // ==========================================

    @Test
    void testDeleteCategoryNotFound() throws Exception {

        PreparedStatement checkStatement =
                mock(PreparedStatement.class);

        PreparedStatement deleteStatement =
                mock(PreparedStatement.class);

        ResultSet countResult =
                mock(ResultSet.class);

        String checkSql =
                "SELECT COUNT(*) FROM products WHERE category_id = ?";

        String deleteSql =
                "DELETE FROM categories WHERE id = ?";

        when(connection.prepareStatement(checkSql))
                .thenReturn(checkStatement);

        when(connection.prepareStatement(deleteSql))
                .thenReturn(deleteStatement);

        when(checkStatement.executeQuery())
                .thenReturn(countResult);

        when(countResult.next()).thenReturn(true);

        when(countResult.getInt(1)).thenReturn(0);

        when(deleteStatement.executeUpdate())
                .thenReturn(0);

        try (MockedStatic<DatabaseConnection> ignored =
                     mockDatabase()) {

            boolean deleted =
                    categoryDAO.delete(999);

            assertFalse(deleted);

            verify(deleteStatement).setInt(1, 999);

            verify(connection).commit();
        }
    }

    // ==========================================
    // TEST 12: DELETE ROLLBACK ON DATABASE ERROR
    // ==========================================

    @Test
    void testDeleteRollbackOnError() throws Exception {

        PreparedStatement checkStatement =
                mock(PreparedStatement.class);

        PreparedStatement deleteStatement =
                mock(PreparedStatement.class);

        ResultSet countResult =
                mock(ResultSet.class);

        String checkSql =
                "SELECT COUNT(*) FROM products WHERE category_id = ?";

        String deleteSql =
                "DELETE FROM categories WHERE id = ?";

        when(connection.prepareStatement(checkSql))
                .thenReturn(checkStatement);

        when(connection.prepareStatement(deleteSql))
                .thenReturn(deleteStatement);

        when(checkStatement.executeQuery())
                .thenReturn(countResult);

        when(countResult.next()).thenReturn(true);

        when(countResult.getInt(1)).thenReturn(0);

        when(deleteStatement.executeUpdate())
                .thenThrow(new SQLException("Database error"));

        try (MockedStatic<DatabaseConnection> ignored =
                     mockDatabase()) {

            assertThrows(
                    SQLException.class,
                    () -> categoryDAO.delete(10)
            );

            verify(connection).rollback();

            verify(connection, never()).commit();
        }
    }
}