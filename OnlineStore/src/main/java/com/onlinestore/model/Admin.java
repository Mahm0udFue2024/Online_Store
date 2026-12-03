package com.onlinestore.model;

/**
 * Represents an Admin or Manager in OnlineStore.
 * Both roles use the same class.
 * Permissions are determined by the inherited role field.
 */
public class Admin extends User {

    private int adminLevel;
    private String department;

    public Admin() {
        super();
    }

    public int getAdminLevel() {
        return adminLevel;
    }

    public void setAdminLevel(int adminLevel) {
        this.adminLevel = adminLevel;
    }

    public String getDepartment() {
        return department;
    }

    public void setDepartment(String department) {
        this.department = department;
    }
}