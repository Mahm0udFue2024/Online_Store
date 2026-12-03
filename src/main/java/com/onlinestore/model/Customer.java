package com.onlinestore.model;

/**
 * Represents a customer in OnlineStore.
 * Inherits common user information from User.
 */
public class Customer extends User {

    private String address;
    private int loyaltyPoints;

    public Customer() {
        super();
    }

    public String getAddress() {
        return address;
    }

    public void setAddress(String address) {
        this.address = address;
    }

    public int getLoyaltyPoints() {
        return loyaltyPoints;
    }

    public void setLoyaltyPoints(int loyaltyPoints) {
        this.loyaltyPoints = loyaltyPoints;
    }
}