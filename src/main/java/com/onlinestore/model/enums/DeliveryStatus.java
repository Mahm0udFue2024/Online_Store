package com.onlinestore.model.enums;

/**
 * Defines the possible shipment and delivery statuses.
 * Values match the shipments.status column in MySQL.
 */
public enum DeliveryStatus {

    PREPARING,
    IN_TRANSIT,
    DELIVERED,
    FAILED

}