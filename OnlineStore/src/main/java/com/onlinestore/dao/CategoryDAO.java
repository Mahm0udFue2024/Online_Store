package com.onlinestore.dao;

import com.onlinestore.model.Category;
import com.onlinestore.util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * CategoryDAO
 *
 * Handles database operations for product categories.
 * Maps to the categories table in MySQL.
 */
public class CategoryDAO {

    /**
     * Get all categories.
     */
    public List<Category> findAll() throws SQLException {

        List<Category> categories = new ArrayList<>();

        String sql = "SELECT * FROM categories ORDER BY id";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                categories.add(mapCategory(rs));
            }
        }

        return categories;
    }

    /**
     * Find a category by its ID.
     */
    public Category findById(int id) throws SQLException {

        String sql = "SELECT * FROM categories WHERE id = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, id);

            try (ResultSet rs = stmt.executeQuery()) {

                if (rs.next()) {
                    return mapCategory(rs);
                }
            }
        }

        return null;
    }

    /**
     * Insert a new category.
     */
    public boolean save(Category category) throws SQLException {

        String sql = """
                INSERT INTO categories (name, description)
                VALUES (?, ?)
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                     sql, Statement.RETURN_GENERATED_KEYS)) {

            stmt.setString(1, category.getName());
            stmt.setString(2, category.getDescription());

            int rows = stmt.executeUpdate();

            if (rows > 0) {

                try (ResultSet keys = stmt.getGeneratedKeys()) {

                    if (keys.next()) {
                        category.setId(keys.getInt(1));
                    }
                }

                return true;
            }
        }

        return false;
    }

    /**
     * Update an existing category.
     */
    public boolean update(Category category) throws SQLException {

        String sql = """
                UPDATE categories
                SET name = ?, description = ?
                WHERE id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, category.getName());
            stmt.setString(2, category.getDescription());
            stmt.setInt(3, category.getId());

            return stmt.executeUpdate() > 0;
        }
    }

    /**
     * Delete a category only if no products reference it.
     */
    public boolean delete(int categoryId) throws SQLException {

        String checkSql =
                "SELECT COUNT(*) FROM products WHERE category_id = ?";

        String deleteSql =
                "DELETE FROM categories WHERE id = ?";

        try (Connection conn = DatabaseConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {

                // Check whether the category has products.
                try (PreparedStatement stmt =
                             conn.prepareStatement(checkSql)) {

                    stmt.setInt(1, categoryId);

                    try (ResultSet rs = stmt.executeQuery()) {

                        if (rs.next() && rs.getInt(1) > 0) {
                            throw new SQLException(
                                    "Category has products. Delete or move them first."
                            );
                        }
                    }
                }

                int rows;

                // Delete the category.
                try (PreparedStatement stmt =
                             conn.prepareStatement(deleteSql)) {

                    stmt.setInt(1, categoryId);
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
     * Convert a ResultSet row into a Category object.
     */
    private Category mapCategory(ResultSet rs) throws SQLException {

        Category category = new Category();

        category.setId(rs.getInt("id"));
        category.setName(rs.getString("name"));
        category.setDescription(rs.getString("description"));

        return category;
    }
}