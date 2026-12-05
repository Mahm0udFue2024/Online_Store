package com.onlinestore.dao;

import com.onlinestore.model.Admin;
import com.onlinestore.model.Customer;
import com.onlinestore.model.DeliveryPerson;
import com.onlinestore.model.User;
import com.onlinestore.model.enums.Role;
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

public class UserDAOTest {

    private UserDAO userDAO;
    private Connection connection;
    private PreparedStatement statement;
    private ResultSet resultSet;

    @BeforeEach
    void setUp() {
        userDAO = new UserDAO();

        connection = mock(Connection.class);
        statement = mock(PreparedStatement.class);
        resultSet = mock(ResultSet.class);
    }

    private MockedStatic<DatabaseConnection> mockDatabase() {
        MockedStatic<DatabaseConnection> database =
                mockStatic(DatabaseConnection.class);

        database.when(DatabaseConnection::getConnection)
                .thenReturn(connection);

        return database;
    }

    private void prepareQuery(String sql) throws SQLException {
        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        when(statement.executeQuery())
                .thenReturn(resultSet);
    }

    private void prepareUserRow(Role role) throws SQLException {
        when(resultSet.getInt("id")).thenReturn(10);
        when(resultSet.getString("username")).thenReturn("testuser");
        when(resultSet.getString("email"))
                .thenReturn("test@example.com");
        when(resultSet.getString("password")).thenReturn("test-password");
        when(resultSet.getString("role")).thenReturn(role.name());
        when(resultSet.getBoolean("is_active")).thenReturn(true);
        when(resultSet.getString("phone")).thenReturn("01000000000");

        when(resultSet.getInt("loyalty_points")).thenReturn(50);
        when(resultSet.getString("address")).thenReturn("Cairo");
        when(resultSet.getString("vehicle")).thenReturn("Motorcycle");
        when(resultSet.getInt("admin_level")).thenReturn(2);
        when(resultSet.getString("department")).thenReturn("Management");
    }

    // Test 1
    @Test
    void testFindByUsername() throws Exception {
        prepareQuery("SELECT * FROM users WHERE username = ?");
        prepareUserRow(Role.CUSTOMER);
        when(resultSet.next()).thenReturn(true);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {
            User user = userDAO.findByUsername("testuser");

            assertNotNull(user);
            assertInstanceOf(Customer.class, user);
            assertEquals(10, user.getId());
            assertEquals("testuser", user.getUsername());

            verify(statement).setString(1, "testuser");
        }
    }

    // Test 2
    @Test
    void testFindByUsernameNotFound() throws Exception {
        prepareQuery("SELECT * FROM users WHERE username = ?");
        when(resultSet.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {
            assertNull(userDAO.findByUsername("missing"));
        }
    }

    // Test 3
    @Test
    void testFindByEmail() throws Exception {
        prepareQuery("SELECT * FROM users WHERE email = ?");
        prepareUserRow(Role.CUSTOMER);
        when(resultSet.next()).thenReturn(true);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {
            User user = userDAO.findByEmail("test@example.com");

            assertNotNull(user);
            assertEquals("test@example.com", user.getEmail());

            verify(statement).setString(1, "test@example.com");
        }
    }

    // Test 4
    @Test
    void testFindById() throws Exception {
        prepareQuery("SELECT * FROM users WHERE id = ?");
        prepareUserRow(Role.DELIVERY);
        when(resultSet.next()).thenReturn(true);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {
            User user = userDAO.findById(10);

            assertNotNull(user);
            assertInstanceOf(DeliveryPerson.class, user);
            assertEquals(Role.DELIVERY, user.getRole());
            assertEquals(
                    "Motorcycle",
                    ((DeliveryPerson) user).getVehicle()
            );

            verify(statement).setInt(1, 10);
        }
    }

    // Test 5
    @Test
    void testFindAll() throws Exception {
        prepareQuery("SELECT * FROM users ORDER BY id");
        prepareUserRow(Role.CUSTOMER);
        when(resultSet.next()).thenReturn(true, false);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {
            List<User> users = userDAO.findAll();

            assertEquals(1, users.size());
            assertEquals(10, users.get(0).getId());
        }
    }

    // Test 6
    @Test
    void testFindByRole() throws Exception {
        prepareQuery(
                "SELECT * FROM users WHERE role = ? ORDER BY id"
        );
        prepareUserRow(Role.ADMIN);
        when(resultSet.next()).thenReturn(true, false);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {
            List<User> users = userDAO.findByRole(Role.ADMIN);

            assertEquals(1, users.size());
            assertInstanceOf(Admin.class, users.get(0));
            assertEquals(Role.ADMIN, users.get(0).getRole());

            verify(statement).setString(1, "ADMIN");
        }
    }

    // Test 7
    @Test
    void testExistsByUsername() throws Exception {
        prepareQuery(
                "SELECT 1 FROM users WHERE username = ? LIMIT 1"
        );
        when(resultSet.next()).thenReturn(true);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {
            assertTrue(userDAO.existsByUsername("testuser"));
        }
    }

    // Test 8
    @Test
    void testExistsByEmailNotFound() throws Exception {
        prepareQuery(
                "SELECT 1 FROM users WHERE email = ? LIMIT 1"
        );
        when(resultSet.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {
            assertFalse(userDAO.existsByEmail("missing@example.com"));
        }
    }

    // Test 9
    @Test
    void testSaveCustomer() throws Exception {
        Customer customer = new Customer();
        customer.setUsername("newcustomer");
        customer.setEmail("new@example.com");
        customer.setPassword("test-password");
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);
        customer.setPhone("01000000000");
        customer.setAddress("Cairo");
        customer.setLoyaltyPoints(20);

        when(connection.prepareStatement(
                contains("INSERT INTO users"),
                eq(Statement.RETURN_GENERATED_KEYS)
        )).thenReturn(statement);

        when(statement.executeUpdate()).thenReturn(1);
        when(statement.getGeneratedKeys()).thenReturn(resultSet);
        when(resultSet.next()).thenReturn(true);
        when(resultSet.getInt(1)).thenReturn(25);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {
            assertTrue(userDAO.save(customer));
            assertEquals(25, customer.getId());

            verify(statement).setString(1, "newcustomer");
            verify(statement).setString(4, "CUSTOMER");
            verify(statement).setString(8, "Cairo");
            verify(statement).setInt(9, 20);
            verify(statement).setNull(7, Types.VARCHAR);
            verify(statement).setNull(10, Types.INTEGER);
        }
    }

    // Test 10
    @Test
    void testUpdateRole() throws Exception {
        when(connection.prepareStatement(
                "UPDATE users SET role = ? WHERE id = ?"
        )).thenReturn(statement);

        when(statement.executeUpdate()).thenReturn(1);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {
            assertTrue(userDAO.updateRole(10, Role.DELIVERY));

            verify(statement).setString(1, "DELIVERY");
            verify(statement).setInt(2, 10);
        }
    }

    // Test 11
    @Test
    void testSetActive() throws Exception {
        when(connection.prepareStatement(
                "UPDATE users SET is_active = ? WHERE id = ?"
        )).thenReturn(statement);

        when(statement.executeUpdate()).thenReturn(1);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {
            assertTrue(userDAO.setActive(10, false));

            verify(statement).setBoolean(1, false);
            verify(statement).setInt(2, 10);
        }
    }

    // Test 12
    @Test
    void testUpdateLastLogin() throws Exception {
        when(connection.prepareStatement(
                contains("UPDATE users")
        )).thenReturn(statement);

        when(statement.executeUpdate()).thenReturn(1);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {
            assertTrue(userDAO.updateLastLogin(10));

            verify(statement).setInt(1, 10);
        }
    }

    // Test 13
    @Test
    void testDeleteMissingUser() throws Exception {
        PreparedStatement checkUser = mock(PreparedStatement.class);
        ResultSet checkResult = mock(ResultSet.class);

        when(connection.prepareStatement(
                "SELECT id FROM users WHERE id = ? FOR UPDATE"
        )).thenReturn(checkUser);

        when(checkUser.executeQuery()).thenReturn(checkResult);
        when(checkResult.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {
            assertFalse(userDAO.delete(999));

            verify(connection).rollback();
            verify(connection, never()).commit();
        }
    }

    // Test 14
    @Test
    void testDeleteUserWithOrdersRejected() throws Exception {
        PreparedStatement checkUser = mock(PreparedStatement.class);
        PreparedStatement checkOrders = mock(PreparedStatement.class);

        ResultSet userResult = mock(ResultSet.class);
        ResultSet ordersResult = mock(ResultSet.class);

        when(connection.prepareStatement(
                "SELECT id FROM users WHERE id = ? FOR UPDATE"
        )).thenReturn(checkUser);

        when(connection.prepareStatement(
                "SELECT COUNT(*) FROM orders WHERE user_id = ?"
        )).thenReturn(checkOrders);

        when(checkUser.executeQuery()).thenReturn(userResult);
        when(userResult.next()).thenReturn(true);

        when(checkOrders.executeQuery()).thenReturn(ordersResult);
        when(ordersResult.next()).thenReturn(true);
        when(ordersResult.getInt(1)).thenReturn(2);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {
            assertThrows(
                    SQLException.class,
                    () -> userDAO.delete(10)
            );

            verify(connection).rollback();
            verify(connection, never()).commit();
        }
    }
}