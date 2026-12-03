package com.onlinestore.dao;

import com.onlinestore.model.Inventory;
import com.onlinestore.util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * InventoryDAO
 *
 * Handles inventory database operations.
 * Maps to the inventory table in MySQL.
 */
public class InventoryDAO {

    /**
     * Find inventory by product ID.
     */
    public Inventory findByProductId(int productId) throws SQLException {

        String sql = """
                SELECT *
                FROM inventory
                WHERE product_id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, productId);

            try (ResultSet rs = stmt.executeQuery()) {

                if (rs.next()) {
                    return mapInventory(rs);
                }
            }
        }

        return null;
    }

    /**
     * Get inventory records for all products.
     */
    public List<Inventory> findAll() throws SQLException {

        List<Inventory> inventoryList = new ArrayList<>();

        String sql = """
                SELECT i.*
                FROM inventory i
                JOIN products p ON i.product_id = p.id
                ORDER BY p.name
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                inventoryList.add(mapInventory(rs));
            }
        }

        return inventoryList;
    }

    /**
     * Update the available quantity of a product.
     */
    public boolean updateQuantity(int productId, int quantity)
            throws SQLException {

        if (quantity < 0) {
            throw new IllegalArgumentException(
                    "Inventory quantity cannot be negative."
            );
        }

        String sql = """
                UPDATE inventory
                SET quantity = ?,
                    last_updated = CURRENT_TIMESTAMP
                WHERE product_id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, quantity);
            stmt.setInt(2, productId);

            return stmt.executeUpdate() > 0;
        }
    }

    /**
     * Find products with stock quantity of 5 or less.
     */
    public List<Inventory> findLowStock() throws SQLException {

        List<Inventory> inventoryList = new ArrayList<>();

        String sql = """
                SELECT i.*
                FROM inventory i
                JOIN products p ON i.product_id = p.id
                WHERE i.quantity <= 5
                ORDER BY i.quantity ASC, p.name
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                inventoryList.add(mapInventory(rs));
            }
        }

        return inventoryList;
    }

    /**
     * Convert a ResultSet row into an Inventory object.
     */
    private Inventory mapInventory(ResultSet rs) throws SQLException {

        Inventory inventory = new Inventory();

        inventory.setId(rs.getInt("id"));
        inventory.setProductId(rs.getInt("product_id"));
        inventory.setQuantity(rs.getInt("quantity"));

        Timestamp lastUpdated = rs.getTimestamp("last_updated");

        if (lastUpdated != null) {
            inventory.setLastUpdated(
                    lastUpdated.toLocalDateTime()
            );
        }

        return inventory;
    }
}