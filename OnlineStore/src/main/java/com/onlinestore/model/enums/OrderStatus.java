package com.onlinestore.model.enums;

/**
 * Defines the possible statuses of an order.
 * Values match the orders.status column in MySQL.
 */
public enum OrderStatus {

    PENDING,
    PAID,
    SHIPPED,
    DELIVERED,
    CANCELLED

}