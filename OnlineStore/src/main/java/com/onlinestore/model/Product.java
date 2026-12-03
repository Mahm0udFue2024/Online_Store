package com.onlinestore.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Represents a product in OnlineStore.
 * Maps to the products table in MySQL.
 */
public class Product {

    private int id;
    private String name;
    private String description;
    private BigDecimal price;
    private String imageUrl;
    private boolean isActive;
    private LocalDateTime createdAt;
    private int categoryId;

    public Product() {
        this.isActive = true;
    }

    public Product(int id, String name, String description,
                   BigDecimal price, String imageUrl,
                   boolean isActive, LocalDateTime createdAt,
                   int categoryId) {

        this.id = id;
        this.name = name;
        this.description = description;
        this.price = price;
        this.imageUrl = imageUrl;
        this.isActive = isActive;
        this.createdAt = createdAt;
        this.categoryId = categoryId;
    }

    // Getters and Setters

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public boolean isActive() {
        return isActive;
    }

    public boolean getIsActive() {
        return isActive;
    }

    public void setActive(boolean active) {
        this.isActive = active;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public int getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(int categoryId) {
        this.categoryId = categoryId;
    }
}