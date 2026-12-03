package com.onlinestore.model.enums;

/**
 * Defines the possible payment statuses.
 * Values match the payments.status column in MySQL.
 */
public enum PaymentStatus {

    PENDING,
    PAID,
    FAILED,
    REFUNDED

}