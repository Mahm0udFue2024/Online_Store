package com.onlinestore.model;

import java.time.LocalDateTime;

/**
 * Represents the inventory record of a product.
 * Maps to the inventory table in MySQL.
 */
public class Inventory {

    private int id;
    private int productId;
    private int quantity;
    private LocalDateTime lastUpdated;

    public Inventory() {
    }

    public Inventory(int id, int productId, int quantity,
                     LocalDateTime lastUpdated) {

        this.id = id;
        this.productId = productId;
        this.quantity = quantity;
        this.lastUpdated = lastUpdated;
    }

    // Getters and Setters

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getProductId() {
        return productId;
    }

    public void setProductId(int productId) {
        this.productId = productId;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public LocalDateTime getLastUpdated() {
        return lastUpdated;
    }

    public void setLastUpdated(LocalDateTime lastUpdated) {
        this.lastUpdated = lastUpdated;
    }
}