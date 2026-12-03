package com.onlinestore.dao;

import com.onlinestore.model.Admin;
import com.onlinestore.model.Customer;
import com.onlinestore.model.DeliveryPerson;
import com.onlinestore.model.User;
import com.onlinestore.model.enums.Role;
import com.onlinestore.util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * UserDAO
 *
 * Handles database operations for all user types.
 *
 * All users are stored in the users table.
 * No separate tables exist for Customer, Admin or DeliveryPerson.
 */
public class UserDAO {

    /**
     * Find a user by username.
     */
    public User findByUsername(String username) throws SQLException {

        String sql = "SELECT * FROM users WHERE username = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, username);

            try (ResultSet rs = stmt.executeQuery()) {

                if (rs.next()) {
                    return mapUser(rs);
                }
            }
        }

        return null;
    }

    /**
     * Find a user by email.
     */
    public User findByEmail(String email) throws SQLException {

        String sql = "SELECT * FROM users WHERE email = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, email);

            try (ResultSet rs = stmt.executeQuery()) {

                if (rs.next()) {
                    return mapUser(rs);
                }
            }
        }

        return null;
    }

    /**
     * Find a user by ID.
     */
    public User findById(int id) throws SQLException {

        String sql = "SELECT * FROM users WHERE id = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, id);

            try (ResultSet rs = stmt.executeQuery()) {

                if (rs.next()) {
                    return mapUser(rs);
                }
            }
        }

        return null;
    }

    /**
     * Get all users.
     */
    public List<User> findAll() throws SQLException {

        List<User> users = new ArrayList<>();

        String sql = "SELECT * FROM users ORDER BY id";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                users.add(mapUser(rs));
            }
        }

        return users;
    }

    /**
     * Get users with a specific role.
     */
    public List<User> findByRole(Role role) throws SQLException {

        List<User> users = new ArrayList<>();

        String sql = "SELECT * FROM users WHERE role = ? ORDER BY id";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, role.name());

            try (ResultSet rs = stmt.executeQuery()) {

                while (rs.next()) {
                    users.add(mapUser(rs));
                }
            }
        }

        return users;
    }

    /**
     * Check whether a username already exists.
     */
    public boolean existsByUsername(String username) throws SQLException {

        String sql = "SELECT 1 FROM users WHERE username = ? LIMIT 1";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, username);

            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Check whether an email already exists.
     */
    public boolean existsByEmail(String email) throws SQLException {

        String sql = "SELECT 1 FROM users WHERE email = ? LIMIT 1";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, email);

            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Insert a new user into the database.
     *
     * The controller must validate the input and permissions.
     * This DAO saves the supplied user data.
     */
    public boolean save(User user) throws SQLException {

        String sql = """
                INSERT INTO users
                (username, email, password, role, is_active,
                 phone, vehicle, address, loyalty_points,
                 admin_level, department)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                     sql, Statement.RETURN_GENERATED_KEYS)) {

            stmt.setString(1, user.getUsername());
            stmt.setString(2, user.getEmail());
            stmt.setString(3, user.getPassword());
            stmt.setString(4, user.getRole().name());
            stmt.setBoolean(5, user.isActive());
            stmt.setString(6, user.getPhone());

            if (user instanceof DeliveryPerson delivery) {
                stmt.setString(7, delivery.getVehicle());
            } else {
                stmt.setNull(7, Types.VARCHAR);
            }

            if (user instanceof Customer customer) {

                stmt.setString(8, customer.getAddress());
                stmt.setInt(9, customer.getLoyaltyPoints());

            } else {

                stmt.setNull(8, Types.VARCHAR);
                stmt.setInt(9, 0);
            }

            if (user instanceof Admin admin) {

                stmt.setInt(10, admin.getAdminLevel());
                stmt.setString(11, admin.getDepartment());

            } else {

                stmt.setNull(10, Types.INTEGER);
                stmt.setNull(11, Types.VARCHAR);
            }

            int rows = stmt.executeUpdate();

            if (rows > 0) {

                try (ResultSet keys = stmt.getGeneratedKeys()) {

                    if (keys.next()) {
                        user.setId(keys.getInt(1));
                    }
                }

                return true;
            }
        }

        return false;
    }

    /**
     * Update a user's role.
     *
     * Role permissions must also be enforced by UserController.
     */
    public boolean updateRole(int userId, Role role) throws SQLException {

        String sql = "UPDATE users SET role = ? WHERE id = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, role.name());
            stmt.setInt(2, userId);

            return stmt.executeUpdate() > 0;
        }
    }

    /**
     * Activate or deactivate a user account.
     */
    public boolean setActive(int userId, boolean active)
            throws SQLException {

        String sql = "UPDATE users SET is_active = ? WHERE id = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setBoolean(1, active);
            stmt.setInt(2, userId);

            return stmt.executeUpdate() > 0;
        }
    }

    /**
     * Delete a user while preserving order history.
     *
     * Users with orders cannot be deleted.
     * Assigned shipments are unassigned before deletion.
     *
     * Authorization and self-deletion rules are checked
     * by UserController before this method is called.
     */
    public boolean delete(int userId) throws SQLException {

        String checkUserSql =
                "SELECT id FROM users WHERE id = ? FOR UPDATE";

        String checkOrdersSql =
                "SELECT COUNT(*) FROM orders WHERE user_id = ?";

        String unassignSql =
                "UPDATE shipments SET delivery_user_id = NULL "
                + "WHERE delivery_user_id = ?";

        String deleteSql =
                "DELETE FROM users WHERE id = ?";

        try (Connection conn = DatabaseConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {

                // Lock the user record before deletion.
                try (PreparedStatement stmt =
                             conn.prepareStatement(checkUserSql)) {

                    stmt.setInt(1, userId);

                    try (ResultSet rs = stmt.executeQuery()) {

                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }
                    }
                }

                // Preserve historical orders.
                try (PreparedStatement stmt =
                             conn.prepareStatement(checkOrdersSql)) {

                    stmt.setInt(1, userId);

                    try (ResultSet rs = stmt.executeQuery()) {

                        if (rs.next() && rs.getInt(1) > 0) {
                            throw new SQLException(
                                    "User has orders, ban instead."
                            );
                        }
                    }
                }

                // Preserve shipments when a delivery user is removed.
                try (PreparedStatement stmt =
                             conn.prepareStatement(unassignSql)) {

                    stmt.setInt(1, userId);
                    stmt.executeUpdate();
                }

                // Delete the user.
                int rows;

                try (PreparedStatement stmt =
                             conn.prepareStatement(deleteSql)) {

                    stmt.setInt(1, userId);
                    rows = stmt.executeUpdate();
                }

                conn.commit();

                return rows > 0;

            } catch (SQLException | RuntimeException e) {

                try {
                    conn.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }

                throw e;
            }
        }
    }

    /**
     * Update the user's last login time.
     */
    public boolean updateLastLogin(int userId) throws SQLException {

        String sql = """
                UPDATE users
                SET last_login = CURRENT_TIMESTAMP
                WHERE id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, userId);

            return stmt.executeUpdate() > 0;
        }
    }

    /**
     * Convert a database row into the correct User subclass.
     */
    private User mapUser(ResultSet rs) throws SQLException {

        Role role = Role.valueOf(rs.getString("role"));

        User user;

        switch (role) {

            case CUSTOMER -> {

                Customer customer = new Customer();

                customer.setAddress(rs.getString("address"));
                customer.setLoyaltyPoints(
                        rs.getInt("loyalty_points")
                );

                user = customer;
            }

            case DELIVERY -> {

                DeliveryPerson delivery = new DeliveryPerson();

                delivery.setVehicle(rs.getString("vehicle"));

                user = delivery;
            }

            case ADMIN, MANAGER -> {

                Admin admin = new Admin();

                admin.setAdminLevel(rs.getInt("admin_level"));
                admin.setDepartment(rs.getString("department"));

                user = admin;
            }

            default -> throw new SQLException(
                    "Unsupported user role: " + role
            );
        }

        user.setId(rs.getInt("id"));
        user.setUsername(rs.getString("username"));
        user.setEmail(rs.getString("email"));
        user.setPassword(rs.getString("password"));
        user.setRole(role);
        user.setActive(rs.getBoolean("is_active"));
        user.setPhone(rs.getString("phone"));

        Timestamp createdAt = rs.getTimestamp("created_at");

        if (createdAt != null) {
            user.setCreatedAt(createdAt.toLocalDateTime());
        }

        Timestamp lastLogin = rs.getTimestamp("last_login");

        if (lastLogin != null) {
            user.setLastLogin(lastLogin.toLocalDateTime());
        }

        return user;
    }
}