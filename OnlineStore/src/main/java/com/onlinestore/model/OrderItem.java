package com.onlinestore.model;

import java.math.BigDecimal;

/**
 * Represents one product purchased in an order.
 * Maps to the order_items table in MySQL.
 *
 * Product name and price are saved at purchase time.
 */
public class OrderItem {

    private int id;
    private int orderId;
    private int productId;
    private String productName;
    private int quantity;
    private BigDecimal price;

    public OrderItem() {
    }

    public OrderItem(int id, int orderId, int productId,
                     String productName, int quantity,
                     BigDecimal price) {

        this.id = id;
        this.orderId = orderId;
        this.productId = productId;
        this.productName = productName;
        this.quantity = quantity;
        this.price = price;
    }

    /**
     * Calculates the subtotal using the price at purchase time.
     */
    public BigDecimal calculateSubtotal() {
        return price.multiply(BigDecimal.valueOf(quantity));
    }

    // Getters and Setters

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getOrderId() {
        return orderId;
    }

    public void setOrderId(int orderId) {
        this.orderId = orderId;
    }

    public int getProductId() {
        return productId;
    }

    public void setProductId(int productId) {
        this.productId = productId;
    }

    public String getProductName() {
        return productName;
    }

    public void setProductName(String productName) {
        this.productName = productName;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }
}