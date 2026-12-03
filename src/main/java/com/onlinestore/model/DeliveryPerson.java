package com.onlinestore.model;

/**
 * Represents a delivery person in OnlineStore.
 * Inherits common user information from User.
 * Delivery persons are stored in the users table.
 */
public class DeliveryPerson extends User {

    private String vehicle;

    public DeliveryPerson() {
        super();
    }

    public String getVehicle() {
        return vehicle;
    }

    public void setVehicle(String vehicle) {
        this.vehicle = vehicle;
    }
}