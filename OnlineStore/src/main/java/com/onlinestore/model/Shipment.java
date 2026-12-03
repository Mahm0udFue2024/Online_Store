package com.onlinestore.model;

import com.onlinestore.model.enums.DeliveryStatus;

import java.time.LocalDateTime;

/**
 * Represents a shipment associated with an order.
 * Maps to the shipments table in MySQL.
 */
public class Shipment {

    private int id;
    private int orderId;
    private Integer deliveryUserId;
    private String carrier;
    private String trackingNumber;
    private DeliveryStatus status;
    private LocalDateTime shippedDate;
    private LocalDateTime estimatedDelivery;

    public Shipment() {
        this.status = DeliveryStatus.PREPARING;
    }

    public Shipment(int id, int orderId, Integer deliveryUserId,
                    String carrier, String trackingNumber,
                    DeliveryStatus status, LocalDateTime shippedDate,
                    LocalDateTime estimatedDelivery) {

        this.id = id;
        this.orderId = orderId;
        this.deliveryUserId = deliveryUserId;
        this.carrier = carrier;
        this.trackingNumber = trackingNumber;
        this.status = status;
        this.shippedDate = shippedDate;
        this.estimatedDelivery = estimatedDelivery;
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

    public Integer getDeliveryUserId() {
        return deliveryUserId;
    }

    public void setDeliveryUserId(Integer deliveryUserId) {
        this.deliveryUserId = deliveryUserId;
    }

    public String getCarrier() {
        return carrier;
    }

    public void setCarrier(String carrier) {
        this.carrier = carrier;
    }

    public String getTrackingNumber() {
        return trackingNumber;
    }

    public void setTrackingNumber(String trackingNumber) {
        this.trackingNumber = trackingNumber;
    }

    public DeliveryStatus getStatus() {
        return status;
    }

    public void setStatus(DeliveryStatus status) {
        this.status = status;
    }

    public LocalDateTime getShippedDate() {
        return shippedDate;
    }

    public void setShippedDate(LocalDateTime shippedDate) {
        this.shippedDate = shippedDate;
    }

    public LocalDateTime getEstimatedDelivery() {
        return estimatedDelivery;
    }

    public void setEstimatedDelivery(LocalDateTime estimatedDelivery) {
        this.estimatedDelivery = estimatedDelivery;
    }
}