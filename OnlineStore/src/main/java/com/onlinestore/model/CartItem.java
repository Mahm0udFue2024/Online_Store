package com.onlinestore.model;

import java.math.BigDecimal;

/**
 * Represents one product inside a shopping cart.
 * Maps to the cart_items table in MySQL.
 */
public class CartItem {

    private int id;
    private int cartId;
    private int productId;
    private String productName;
    private int quantity;
    private BigDecimal price;

    public CartItem() {
    }

    public CartItem(int id, int cartId, int productId,
                    String productName, int quantity,
                    BigDecimal price) {

        this.id = id;
        this.cartId = cartId;
        this.productId = productId;
        this.productName = productName;
        this.quantity = quantity;
        this.price = price;
    }

    /**
     * Calculates the subtotal for this cart item.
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

    public int getCartId() {
        return cartId;
    }

    public void setCartId(int cartId) {
        this.cartId = cartId;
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