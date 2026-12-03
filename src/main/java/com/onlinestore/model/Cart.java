package com.onlinestore.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * Represents a customer's shopping cart.
 * Maps to the carts table in MySQL.
 */
public class Cart {

    private int id;
    private int userId;
    private BigDecimal totalAmount;
    private LocalDateTime updatedAt;
    private List<CartItem> items;

    public Cart() {
        this.totalAmount = BigDecimal.ZERO;
        this.items = new ArrayList<>();
    }

    public Cart(int id, int userId, BigDecimal totalAmount,
                LocalDateTime updatedAt, List<CartItem> items) {

        this.id = id;
        this.userId = userId;
        this.totalAmount = totalAmount;
        this.updatedAt = updatedAt;
        this.items = items != null ? items : new ArrayList<>();
    }

    /**
     * Calculates the total price of all cart items.
     */
    public BigDecimal calculateTotal() {

        BigDecimal total = BigDecimal.ZERO;

        for (CartItem item : items) {
            total = total.add(item.calculateSubtotal());
        }

        return total;
    }

    // Getters and Setters

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public BigDecimal getTotalAmount() {
        return totalAmount;
    }

    public void setTotalAmount(BigDecimal totalAmount) {
        this.totalAmount = totalAmount;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }

    public List<CartItem> getItems() {
        return items;
    }

    public void setItems(List<CartItem> items) {
        this.items = items != null ? items : new ArrayList<>();
    }
}