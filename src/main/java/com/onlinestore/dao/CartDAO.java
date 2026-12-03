package com.onlinestore.dao;

import com.onlinestore.model.Cart;
import com.onlinestore.model.CartItem;
import com.onlinestore.util.DatabaseConnection;

import java.sql.*;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

/**
 * CartDAO
 *
 * Handles shopping cart database operations.
 *
 * Tables:
 * - carts
 * - cart_items
 *
 * Cart prices are always read from products.
 */
public class CartDAO {

    /**
     * Get the user's cart or create one if it does not exist.
     */
    public Cart getOrCreateCart(int userId) throws SQLException {

        if (userId <= 0) {
            throw new IllegalArgumentException("Invalid user ID.");
        }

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

        try (Connection conn = DatabaseConnection.getConnection()) {

            int cartId;

            try (PreparedStatement stmt =
                         conn.prepareStatement(insertSql)) {

                stmt.setInt(1, userId);
                stmt.executeUpdate();
            }

            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(
                         "SELECT LAST_INSERT_ID()")) {

                if (!rs.next()) {
                    throw new SQLException("Could not get cart ID.");
                }

                cartId = rs.getInt(1);
            }

            Cart cart = null;

            try (PreparedStatement stmt =
                         conn.prepareStatement(selectSql)) {

                stmt.setInt(1, cartId);

                try (ResultSet rs = stmt.executeQuery()) {

                    if (rs.next()) {
                        cart = mapCart(rs);
                    }
                }
            }

            if (cart == null) {
                throw new SQLException("Cart not found.");
            }

            cart.setItems(getItems(cartId));
            cart.setTotalAmount(cart.calculateTotal());

            return cart;
        }
    }

    /**
     * Get all items in a cart.
     *
     * Product name and price come from products.
     */
    public List<CartItem> getItems(int cartId) throws SQLException {

        List<CartItem> items = new ArrayList<>();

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

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, cartId);

            try (ResultSet rs = stmt.executeQuery()) {

                while (rs.next()) {

                    CartItem item = new CartItem();

                    item.setId(rs.getInt("id"));
                    item.setCartId(rs.getInt("cart_id"));
                    item.setProductId(rs.getInt("product_id"));
                    item.setProductName(rs.getString("product_name"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setPrice(rs.getBigDecimal("price"));

                    items.add(item);
                }
            }
        }

        return items;
    }

    /**
     * Add a product to the cart.
     *
     * If the product already exists, increase its quantity.
     */
    public boolean addItem(int cartId, int productId, int quantity)
            throws SQLException {

        validateQuantity(quantity);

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

        try (Connection conn = DatabaseConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {

                lockCart(conn, cartId);

                // Check whether the product is active.
                try (PreparedStatement stmt =
                             conn.prepareStatement(checkProductSql)) {

                    stmt.setInt(1, productId);

                    try (ResultSet rs = stmt.executeQuery()) {

                        if (!rs.next()) {
                            throw new SQLException(
                                    "Product not found."
                            );
                        }

                        if (!rs.getBoolean("is_active")) {
                            throw new SQLException(
                                    "Inactive products cannot be added."
                            );
                        }
                    }
                }

                // Add the product or increase its quantity.
                try (PreparedStatement stmt =
                             conn.prepareStatement(insertSql)) {

                    stmt.setInt(1, cartId);
                    stmt.setInt(2, productId);
                    stmt.setInt(3, quantity);
                    stmt.setInt(4, quantity);

                    stmt.executeUpdate();
                }

                updateCartTotal(conn, cartId);

                conn.commit();

                return true;

            } catch (SQLException | RuntimeException e) {

                rollback(conn, e);
                throw e;
            }
        }
    }

    /**
     * Update the quantity of a product in the cart.
     */
    public boolean updateQuantity(int cartId, int productId,
                                  int quantity) throws SQLException {

        validateQuantity(quantity);

        String sql = """
                UPDATE cart_items
                SET quantity = ?
                WHERE cart_id = ?
                  AND product_id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {

                lockCart(conn, cartId);

                int rows;

                try (PreparedStatement stmt =
                             conn.prepareStatement(sql)) {

                    stmt.setInt(1, quantity);
                    stmt.setInt(2, cartId);
                    stmt.setInt(3, productId);

                    rows = stmt.executeUpdate();
                }

                updateCartTotal(conn, cartId);

                conn.commit();

                return rows > 0;

            } catch (SQLException | RuntimeException e) {

                rollback(conn, e);
                throw e;
            }
        }
    }

    /**
     * Remove a product from the cart.
     */
    public boolean removeItem(int cartId, int productId)
            throws SQLException {

        String sql = """
                DELETE FROM cart_items
                WHERE cart_id = ?
                  AND product_id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {

                lockCart(conn, cartId);

                int rows;

                try (PreparedStatement stmt =
                             conn.prepareStatement(sql)) {

                    stmt.setInt(1, cartId);
                    stmt.setInt(2, productId);

                    rows = stmt.executeUpdate();
                }

                updateCartTotal(conn, cartId);

                conn.commit();

                return rows > 0;

            } catch (SQLException | RuntimeException e) {

                rollback(conn, e);
                throw e;
            }
        }
    }

    /**
     * Remove all items from the cart.
     */
    public boolean clear(int cartId) throws SQLException {

        String sql = """
                DELETE FROM cart_items
                WHERE cart_id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {

                lockCart(conn, cartId);

                try (PreparedStatement stmt =
                             conn.prepareStatement(sql)) {

                    stmt.setInt(1, cartId);
                    stmt.executeUpdate();
                }

                updateCartTotal(conn, cartId);

                conn.commit();

                return true;

            } catch (SQLException | RuntimeException e) {

                rollback(conn, e);
                throw e;
            }
        }
    }

    /**
     * Validate cart item quantity.
     */
    private void validateQuantity(int quantity) {

        if (quantity <= 0) {
            throw new IllegalArgumentException(
                    "Quantity must be greater than zero."
            );
        }
    }

    /**
     * Lock a cart before modifying its items.
     */
    private void lockCart(Connection conn, int cartId)
            throws SQLException {

        String sql = """
                SELECT id
                FROM carts
                WHERE id = ?
                FOR UPDATE
                """;

        try (PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, cartId);

            try (ResultSet rs = stmt.executeQuery()) {

                if (!rs.next()) {
                    throw new SQLException("Cart not found.");
                }
            }
        }
    }

    /**
     * Recalculate the cart total using current product prices.
     *
     * Must be called inside the same transaction.
     */
    private void updateCartTotal(Connection conn, int cartId)
            throws SQLException {

        String sql = """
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

        try (PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, cartId);
            stmt.setInt(2, cartId);

            stmt.executeUpdate();
        }
    }

    /**
     * Roll back a failed transaction.
     */
    private void rollback(Connection conn, Exception originalError) {

        try {
            conn.rollback();
        } catch (SQLException rollbackError) {
            originalError.addSuppressed(rollbackError);
        }
    }

    /**
     * Convert a database row into a Cart object.
     */
    private Cart mapCart(ResultSet rs) throws SQLException {

        Cart cart = new Cart();

        cart.setId(rs.getInt("id"));
        cart.setUserId(rs.getInt("user_id"));
        cart.setTotalAmount(rs.getBigDecimal("total_amount"));

        Timestamp updatedAt = rs.getTimestamp("updated_at");

        if (updatedAt != null) {
            cart.setUpdatedAt(updatedAt.toLocalDateTime());
        }

        return cart;
    }
}