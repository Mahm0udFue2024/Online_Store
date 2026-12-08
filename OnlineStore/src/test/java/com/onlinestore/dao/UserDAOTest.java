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

    // Declare the real DAO object
    private UserDAO userDAO;

    // Declare mocked database objects
    private Connection connection;
    private PreparedStatement statement;
    private ResultSet resultSet;


    // ==========================================
    // SETUP: RUN BEFORE EACH TEST
    // ==========================================

    @BeforeEach
    void setUp() {

        // Create the real UserDAO object
        userDAO = new UserDAO();

        // Create a fake database connection
        connection = mock(Connection.class);

        // Create a fake SQL statement
        statement = mock(PreparedStatement.class);

        // Create fake database results
        resultSet = mock(ResultSet.class);
    }


    // ==========================================
    // HELPER 1: MOCK DATABASE CONNECTION
    // ==========================================

    private MockedStatic<DatabaseConnection> mockDatabase() {

        // Mock the static methods of DatabaseConnection
        MockedStatic<DatabaseConnection> database =
                mockStatic(DatabaseConnection.class);

        // Return the fake connection instead of
        // connecting to the real database
        database.when(DatabaseConnection::getConnection)
                .thenReturn(connection);

        // Return the static mock
        return database;
    }


    // ==========================================
    // HELPER 2: PREPARE SQL QUERY
    // ==========================================

    private void prepareQuery(String sql) throws SQLException {

        // Return a fake statement when preparing SQL
        when(connection.prepareStatement(sql))
                .thenReturn(statement);

        // Return fake results when executing the query
        when(statement.executeQuery())
                .thenReturn(resultSet);
    }


    // ==========================================
    // HELPER 3: PREPARE FAKE USER DATA
    // ==========================================

    private void prepareUserRow(Role role) throws SQLException {

        // General user information

        when(resultSet.getInt("id"))
                .thenReturn(10);

        when(resultSet.getString("username"))
                .thenReturn("testuser");

        when(resultSet.getString("email"))
                .thenReturn("test@example.com");

        when(resultSet.getString("password"))
                .thenReturn("test-password");

        // Convert the Enum role into a String
        when(resultSet.getString("role"))
                .thenReturn(role.name());

        // Simulate an active account
        when(resultSet.getBoolean("is_active"))
                .thenReturn(true);

        when(resultSet.getString("phone"))
                .thenReturn("01000000000");


        // Customer information

        when(resultSet.getInt("loyalty_points"))
                .thenReturn(50);

        when(resultSet.getString("address"))
                .thenReturn("Cairo");


        // Delivery person information

        when(resultSet.getString("vehicle"))
                .thenReturn("Motorcycle");


        // Administrative information

        when(resultSet.getInt("admin_level"))
                .thenReturn(2);

        when(resultSet.getString("department"))
                .thenReturn("Management");
    }


    // ==========================================
    // TEST 1: FIND USER BY USERNAME
    // ==========================================

    @Test
    void testFindByUsername() throws Exception {

        // Arrange: Prepare the SQL query
        prepareQuery("SELECT * FROM users WHERE username = ?");

        // Prepare fake customer data
        prepareUserRow(Role.CUSTOMER);

        // Simulate that a user was found
        when(resultSet.next()).thenReturn(true);

        // Activate the mocked database connection
        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {

            // Act: Execute the real DAO method
            User user = userDAO.findByUsername("testuser");


            // Assert: Check that the user exists
            assertNotNull(user);

            // Check the actual object type
            assertInstanceOf(Customer.class, user);

            // Get the actual user ID
            int actualId = user.getId();

            // Check the user ID
            assertEquals(10, actualId);

            // Get the actual username
            String actualUsername = user.getUsername();

            // Check the username
            assertEquals("testuser", actualUsername);

        }
    }


    // ==========================================
    // TEST 2: USERNAME NOT FOUND
    // ==========================================

    @Test
    void testFindByUsernameNotFound() throws Exception {

        // Arrange: Prepare the SQL query
        prepareQuery("SELECT * FROM users WHERE username = ?");

        // Simulate that no user was found
        when(resultSet.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {

            // Act: Search for a missing user
            User user = userDAO.findByUsername("missing");

            // Assert: The method should return null
            assertNull(user);
        }
    }


    // ==========================================
    // TEST 3: FIND USER BY EMAIL
    // ==========================================

    @Test
    void testFindByEmail() throws Exception {

        // Arrange: Prepare the SQL query
        prepareQuery("SELECT * FROM users WHERE email = ?");

        // Prepare fake customer data
        prepareUserRow(Role.CUSTOMER);

        // Simulate that a user was found
        when(resultSet.next()).thenReturn(true);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {

            // Act: Find the user using the email
            User user = userDAO.findByEmail("test@example.com");

            // Assert: Check that the user exists
            assertNotNull(user);

            // Get the actual email
            String actualEmail = user.getEmail();

            // Compare expected and actual email
            assertEquals("test@example.com", actualEmail);

            // Verify the SQL parameter
            verify(statement).setString(1, "test@example.com");
        }
    }


    // ==========================================
    // TEST 4: FIND USER BY ID
    // ==========================================

    @Test
    void testFindById() throws Exception {

        // Arrange: Prepare the SQL query
        prepareQuery("SELECT * FROM users WHERE id = ?");

        // Prepare fake delivery person data
        prepareUserRow(Role.DELIVERY);

        // Simulate that the user exists
        when(resultSet.next()).thenReturn(true);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {

            // Act: Find the user with ID 10
            User user = userDAO.findById(10);

            // Assert: Check that the user exists
            assertNotNull(user);

            // Check that the object is a DeliveryPerson
            assertInstanceOf(DeliveryPerson.class, user);

            // Get the actual role
            Role actualRole = user.getRole();

            // Check the user role
            assertEquals(Role.DELIVERY, actualRole);

            // Downcast User to DeliveryPerson
            DeliveryPerson deliveryPerson = (DeliveryPerson) user;

            // Get the delivery vehicle
            String actualVehicle = deliveryPerson.getVehicle();

            // Check the vehicle type
            assertEquals("Motorcycle", actualVehicle);

            // Verify that ID 10 was passed to SQL
            verify(statement).setInt(1, 10);
        }
    }


    // ==========================================
    // TEST 5: FIND ALL USERS
    // ==========================================

    @Test
    void testFindAll() throws Exception {

        // Arrange: Prepare SQL to retrieve all users
        prepareQuery("SELECT * FROM users ORDER BY id");

        // Prepare fake customer data
        prepareUserRow(Role.CUSTOMER);

        // First next() returns true: one user exists
        // Second next() returns false: no more users
        when(resultSet.next()).thenReturn(true, false);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {

            // Act: Retrieve all users
            List<User> users = userDAO.findAll();

            // Get the actual number of users
            int actualSize = users.size();

            // Assert: The list should contain one user
            assertEquals(1, actualSize);

            // Get the first user from the list
            User firstUser = users.get(0);

            // Get the user ID
            int actualId = firstUser.getId();

            // Check the user ID
            assertEquals(10, actualId);
        }
    }


    // ==========================================
    // TEST 6: FIND USERS BY ROLE
    // ==========================================

    @Test
    void testFindByRole() throws Exception {

        // Arrange: Prepare the SQL query
        prepareQuery(
                "SELECT * FROM users WHERE role = ? ORDER BY id"
        );

        // Prepare fake Admin data
        prepareUserRow(Role.ADMIN);

        // Simulate that only one Admin exists
        when(resultSet.next()).thenReturn(true, false);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {

            // Act: Retrieve users with ADMIN role
            List<User> users = userDAO.findByRole(Role.ADMIN);

            // Get the number of returned users
            int actualSize = users.size();

            // Assert: The list should contain one user
            assertEquals(1, actualSize);

            // Get the first user
            User firstUser = users.get(0);

            // Check the actual object type
            assertInstanceOf(Admin.class, firstUser);

            // Get the actual role
            Role actualRole = firstUser.getRole();

            // Check that the role is ADMIN
            assertEquals(Role.ADMIN, actualRole);

            // Verify that ADMIN was passed to SQL
            verify(statement).setString(1, "ADMIN");
        }
    }


    // ==========================================
    // TEST 7: CHECK IF USERNAME EXISTS
    // ==========================================

    @Test
    void testExistsByUsername() throws Exception {

        // Arrange: Prepare the SQL query
        prepareQuery(
                "SELECT 1 FROM users WHERE username = ? LIMIT 1"
        );

        // Simulate that the username exists
        when(resultSet.next()).thenReturn(true);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {

            // Act: Check whether the username exists
            boolean exists = userDAO.existsByUsername("testuser");

            // Assert: The result should be true
            assertTrue(exists);
        }
    }


    // ==========================================
    // TEST 8: EMAIL DOES NOT EXIST
    // ==========================================

    @Test
    void testExistsByEmailNotFound() throws Exception {

        // Arrange: Prepare the SQL query
        prepareQuery(
                "SELECT 1 FROM users WHERE email = ? LIMIT 1"
        );

        // Simulate that the email does not exist
        when(resultSet.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {

            // Act: Check whether the email exists
            boolean exists =
                    userDAO.existsByEmail("missing@example.com");

            // Assert: The result should be false
            assertFalse(exists);
        }
    }


    // ==========================================
    // TEST 9: SAVE A NEW CUSTOMER
    // ==========================================

    @Test
    void testSaveCustomer() throws Exception {

        // Arrange: Create a real Customer object
        Customer customer = new Customer();

        // Set customer information
        customer.setUsername("newcustomer");
        customer.setEmail("new@example.com");
        customer.setPassword("test-password");
        customer.setRole(Role.CUSTOMER);
        customer.setActive(true);
        customer.setPhone("01000000000");
        customer.setAddress("Cairo");
        customer.setLoyaltyPoints(20);


        // Return the mocked statement for an INSERT query
        // Request the automatically generated user ID
        when(connection.prepareStatement(
                contains("INSERT INTO users"),
                eq(Statement.RETURN_GENERATED_KEYS)
        )).thenReturn(statement);

        // Simulate that one row was inserted
        when(statement.executeUpdate()).thenReturn(1);

        // Return fake generated keys
        when(statement.getGeneratedKeys())
                .thenReturn(resultSet);

        // Simulate that a generated ID exists
        when(resultSet.next()).thenReturn(true);

        // Simulate that the generated ID is 25
        when(resultSet.getInt(1)).thenReturn(25);


        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {

            // Act: Save the customer
            boolean saved = userDAO.save(customer);

            // Assert: Saving should succeed
            assertTrue(saved);

            // Get the generated customer ID
            int actualId = customer.getId();

            // Check that the generated ID was assigned
            assertEquals(25, actualId);

            // Verify the username parameter
            verify(statement).setString(1, "newcustomer");

            // Verify the role parameter
            verify(statement).setString(4, "CUSTOMER");

            // Verify the address parameter
            verify(statement).setString(8, "Cairo");

            // Verify the loyalty points parameter
            verify(statement).setInt(9, 20);

            // Verify that unused fields are set to SQL NULL
            verify(statement).setNull(7, Types.VARCHAR);
            verify(statement).setNull(10, Types.INTEGER);
        }
    }


    // ==========================================
    // TEST 10: UPDATE USER ROLE
    // ==========================================

    @Test
    void testUpdateRole() throws Exception {

        // Arrange: Prepare the mocked UPDATE statement
        when(connection.prepareStatement(
                "UPDATE users SET role = ? WHERE id = ?"
        )).thenReturn(statement);

        // Simulate that one row was updated
        when(statement.executeUpdate()).thenReturn(1);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {

            // Act: Change user 10 to DELIVERY
            boolean updated =
                    userDAO.updateRole(10, Role.DELIVERY);

            // Assert: Updating should succeed
            assertTrue(updated);

            // Verify the new role parameter
            verify(statement).setString(1, "DELIVERY");

            // Verify the user ID parameter
            verify(statement).setInt(2, 10);
        }
    }


    // ==========================================
    // TEST 11: DEACTIVATE USER ACCOUNT
    // ==========================================

    @Test
    void testSetActive() throws Exception {

        // Arrange: Prepare the mocked UPDATE statement
        when(connection.prepareStatement(
                "UPDATE users SET is_active = ? WHERE id = ?"
        )).thenReturn(statement);

        // Simulate that one row was updated
        when(statement.executeUpdate()).thenReturn(1);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {

            // Act: Deactivate user 10
            boolean updated = userDAO.setActive(10, false);

            // Assert: Updating should succeed
            assertTrue(updated);

            // Verify the new account status
            verify(statement).setBoolean(1, false);

            // Verify the user ID
            verify(statement).setInt(2, 10);
        }
    }


    // ==========================================
    // TEST 12: UPDATE LAST LOGIN
    // ==========================================

    @Test
    void testUpdateLastLogin() throws Exception {

        // Arrange: Match a query containing UPDATE users
        when(connection.prepareStatement(
                contains("UPDATE users")
        )).thenReturn(statement);

        // Simulate that one row was updated
        when(statement.executeUpdate()).thenReturn(1);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {

            // Act: Update the last login of user 10
            boolean updated = userDAO.updateLastLogin(10);

            // Assert: Updating should succeed
            assertTrue(updated);

            // Verify that the correct user ID was used
            verify(statement).setInt(1, 10);
        }
    }


    // ==========================================
    // TEST 13: DELETE A MISSING USER
    // ==========================================

    @Test
    void testDeleteMissingUser() throws Exception {

        // Arrange: Create a fake statement for checking the user
        PreparedStatement checkUser =
                mock(PreparedStatement.class);

        // Create fake results for the user check
        ResultSet checkResult =
                mock(ResultSet.class);

        // Prepare the query that checks and locks the user row
        when(connection.prepareStatement(
                "SELECT id FROM users WHERE id = ? FOR UPDATE"
        )).thenReturn(checkUser);

        // Return the fake result
        when(checkUser.executeQuery())
                .thenReturn(checkResult);

        // Simulate that the user does not exist
        when(checkResult.next()).thenReturn(false);

        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {

            // Act: Try to delete a missing user
            boolean deleted = userDAO.delete(999);

            // Assert: Deleting should fail
            assertFalse(deleted);

            // Verify that the transaction was rolled back
            verify(connection).rollback();

            // Verify that the transaction was never committed
            verify(connection, never()).commit();
        }
    }


    // ==========================================
    // TEST 14: REJECT DELETING USER WITH ORDERS
    // ==========================================

    @Test
    void testDeleteUserWithOrdersRejected() throws Exception {

        // Arrange: Create a fake statement for checking the user
        PreparedStatement checkUser =
                mock(PreparedStatement.class);

        // Create a fake statement for checking orders
        PreparedStatement checkOrders =
                mock(PreparedStatement.class);

        // Create fake user results
        ResultSet userResult =
                mock(ResultSet.class);

        // Create fake order results
        ResultSet ordersResult =
                mock(ResultSet.class);


        // Prepare the query that checks and locks the user row
        when(connection.prepareStatement(
                "SELECT id FROM users WHERE id = ? FOR UPDATE"
        )).thenReturn(checkUser);

        // Prepare the query that counts user orders
        when(connection.prepareStatement(
                "SELECT COUNT(*) FROM orders WHERE user_id = ?"
        )).thenReturn(checkOrders);


        // Return fake user results
        when(checkUser.executeQuery())
                .thenReturn(userResult);

        // Simulate that the user exists
        when(userResult.next()).thenReturn(true);


        // Return fake order results
        when(checkOrders.executeQuery())
                .thenReturn(ordersResult);

        // Simulate that the count result exists
        when(ordersResult.next()).thenReturn(true);

        // Simulate that the user has two orders
        when(ordersResult.getInt(1)).thenReturn(2);


        try (MockedStatic<DatabaseConnection> ignored = mockDatabase()) {

            // Act and Assert:
            // Deleting a user with orders should throw SQLException
            assertThrows(
                    SQLException.class,
                    () -> userDAO.delete(10)
            );

            // Verify that the transaction was rolled back
            verify(connection).rollback();

            // Verify that the transaction was never committed
            verify(connection, never()).commit();
        }
    }
}