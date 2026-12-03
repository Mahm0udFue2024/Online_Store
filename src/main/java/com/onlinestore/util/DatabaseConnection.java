package com.onlinestore.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * DatabaseConnection
 *
 * Manages JDBC connections to the OnlineStore MySQL database.
 */
public class DatabaseConnection {

    private static final String URL =
            "jdbc:mysql://localhost:3306/OnlineStore"
            + "?useSSL=false"
            + "&allowPublicKeyRetrieval=true"
            + "&serverTimezone=UTC";

    private static final String USERNAME = "onlinestore_app";

    private static final String PASSWORD = "123";

    /**
     * Explicitly load the MySQL JDBC driver.
     */
    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError(
                    "MySQL JDBC Driver not found: " + e.getMessage()
            );
        }
    }

    /**
     * Prevent creating instances of this utility class.
     */
    private DatabaseConnection() {
    }

    /**
     * Open a new database connection.
     */
    public static Connection getConnection() throws SQLException {

        return DriverManager.getConnection(
                URL,
                USERNAME,
                PASSWORD
        );
    }
}