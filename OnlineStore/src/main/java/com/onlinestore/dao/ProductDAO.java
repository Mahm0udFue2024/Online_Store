package com.onlinestore.dao;

import com.onlinestore.model.Product;
import com.onlinestore.util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * ProductDAO
 *
 * Handles database operations for products.
 * Maps to the products table in MySQL.
 */
public class ProductDAO {

    /**
     * Get all active products.
     */
    public List<Product> findAll() throws SQLException {

        List<Product> products = new ArrayList<>();

        String sql = """
                SELECT * FROM products
                WHERE is_active = TRUE
                ORDER BY id
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                products.add(mapProduct(rs));
            }
        }

        return products;
    }

    /**
     * Find an active product by ID.
     */
    public Product findById(int id) throws SQLException {

        String sql = """
                SELECT * FROM products
                WHERE id = ? AND is_active = TRUE
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, id);

            try (ResultSet rs = stmt.executeQuery()) {

                if (rs.next()) {
                    return mapProduct(rs);
                }
            }
        }

        return null;
    }

    /**
     * Find active products by category.
     */
    public List<Product> findByCategory(int categoryId)
            throws SQLException {

        List<Product> products = new ArrayList<>();

        String sql = """
                SELECT * FROM products
                WHERE category_id = ?
                AND is_active = TRUE
                ORDER BY id
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, categoryId);

            try (ResultSet rs = stmt.executeQuery()) {

                while (rs.next()) {
                    products.add(mapProduct(rs));
                }
            }
        }

        return products;
    }

    /**
     * Search active products by name.
     */
    public List<Product> search(String keyword)
            throws SQLException {

        List<Product> products = new ArrayList<>();

        String sql = """
                SELECT * FROM products
                WHERE name LIKE ?
                AND is_active = TRUE
                ORDER BY id
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, "%" + keyword + "%");

            try (ResultSet rs = stmt.executeQuery()) {

                while (rs.next()) {
                    products.add(mapProduct(rs));
                }
            }
        }

        return products;
    }

    /**
     * Get all products, including inactive products.
     * Used by Admin and Manager.
     */
    public List<Product> findAllIncludingInactive()
            throws SQLException {

        List<Product> products = new ArrayList<>();

        String sql = "SELECT * FROM products ORDER BY id";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                products.add(mapProduct(rs));
            }
        }

        return products;
    }

    /**
     * Insert a new product and create its inventory record.
     */
    public boolean save(Product product) throws SQLException {

        String productSql = """
                INSERT INTO products
                (name, description, price, image_url,
                 is_active, category_id)
                VALUES (?, ?, ?, ?, ?, ?)
                """;

        String inventorySql = """
                INSERT INTO inventory (product_id, quantity)
                VALUES (?, 0)
                """;

        try (Connection conn = DatabaseConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {

                int productId;

                try (PreparedStatement stmt =
                             conn.prepareStatement(
                                     productSql,
                                     Statement.RETURN_GENERATED_KEYS)) {

                    stmt.setString(1, product.getName());
                    stmt.setString(2, product.getDescription());
                    stmt.setBigDecimal(3, product.getPrice());
                    stmt.setString(4, product.getImageUrl());
                    stmt.setBoolean(5, product.isActive());
                    stmt.setInt(6, product.getCategoryId());

                    int rows = stmt.executeUpdate();

                    if (rows == 0) {
                        throw new SQLException(
                                "Failed to create product."
                        );
                    }

                    try (ResultSet keys = stmt.getGeneratedKeys()) {

                        if (!keys.next()) {
                            throw new SQLException(
                                    "Failed to get product ID."
                            );
                        }

                        productId = keys.getInt(1);
                    }
                }

                // Every product must have one inventory record.
                try (PreparedStatement stmt =
                             conn.prepareStatement(inventorySql)) {

                    stmt.setInt(1, productId);
                    stmt.executeUpdate();
                }

                conn.commit();

                product.setId(productId);

                return true;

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
     * Update an existing product.
     */
    public boolean update(Product product) throws SQLException {

        String sql = """
                UPDATE products
                SET name = ?,
                    description = ?,
                    price = ?,
                    image_url = ?,
                    is_active = ?,
                    category_id = ?
                WHERE id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, product.getName());
            stmt.setString(2, product.getDescription());
            stmt.setBigDecimal(3, product.getPrice());
            stmt.setString(4, product.getImageUrl());
            stmt.setBoolean(5, product.isActive());
            stmt.setInt(6, product.getCategoryId());
            stmt.setInt(7, product.getId());

            return stmt.executeUpdate() > 0;
        }
    }

    /**
     * Activate or deactivate a product.
     */
    public boolean setActive(int productId, boolean active)
            throws SQLException {

        String sql = """
                UPDATE products
                SET is_active = ?
                WHERE id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setBoolean(1, active);
            stmt.setInt(2, productId);

            return stmt.executeUpdate() > 0;
        }
    }

    /**
     * Delete a product only when it has never been ordered.
     *
     * Products referenced by orders are deactivated instead.
     * Products in carts are also deactivated to preserve
     * existing cart relationships.
     */
    public boolean delete(int productId) throws SQLException {

        String lockSql = """
                SELECT id FROM products
                WHERE id = ?
                FOR UPDATE
                """;

        String orderCheckSql = """
                SELECT COUNT(*) FROM order_items
                WHERE product_id = ?
                """;

        String cartCheckSql = """
                SELECT COUNT(*) FROM cart_items
                WHERE product_id = ?
                """;

        String deactivateSql = """
                UPDATE products
                SET is_active = FALSE
                WHERE id = ?
                """;

        String deleteSql = """
                DELETE FROM products
                WHERE id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {

                // Lock the product record.
                try (PreparedStatement stmt =
                             conn.prepareStatement(lockSql)) {

                    stmt.setInt(1, productId);

                    try (ResultSet rs = stmt.executeQuery()) {

                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }
                    }
                }

                boolean hasOrders;
                boolean hasCartItems;

                // Check order history.
                try (PreparedStatement stmt =
                             conn.prepareStatement(orderCheckSql)) {

                    stmt.setInt(1, productId);

                    try (ResultSet rs = stmt.executeQuery()) {

                        rs.next();
                        hasOrders = rs.getInt(1) > 0;
                    }
                }

                // Check shopping carts.
                try (PreparedStatement stmt =
                             conn.prepareStatement(cartCheckSql)) {

                    stmt.setInt(1, productId);

                    try (ResultSet rs = stmt.executeQuery()) {

                        rs.next();
                        hasCartItems = rs.getInt(1) > 0;
                    }
                }

                int rows;

                if (hasOrders || hasCartItems) {

                    // Preserve product references.
                    try (PreparedStatement stmt =
                                 conn.prepareStatement(deactivateSql)) {

                        stmt.setInt(1, productId);
                        rows = stmt.executeUpdate();
                    }

                } else {

                    // Inventory is deleted automatically by FK CASCADE.
                    try (PreparedStatement stmt =
                                 conn.prepareStatement(deleteSql)) {

                        stmt.setInt(1, productId);
                        rows = stmt.executeUpdate();
                    }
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
     * Convert a ResultSet row into a Product object.
     */
    private Product mapProduct(ResultSet rs) throws SQLException {

        Product product = new Product();

        product.setId(rs.getInt("id"));
        product.setName(rs.getString("name"));
        product.setDescription(rs.getString("description"));
        product.setPrice(rs.getBigDecimal("price"));
        product.setImageUrl(rs.getString("image_url"));
        product.setActive(rs.getBoolean("is_active"));
        product.setCategoryId(rs.getInt("category_id"));

        Timestamp createdAt = rs.getTimestamp("created_at");

        if (createdAt != null) {
            product.setCreatedAt(createdAt.toLocalDateTime());
        }

        return product;
    }
}