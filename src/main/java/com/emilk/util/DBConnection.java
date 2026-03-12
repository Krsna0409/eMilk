package com.emilk.util;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * DBConnection — loads db.properties and returns JDBC connections.
 * This is a simple utility class; every DAO calls DBConnection.getConnection()
 * to get a fresh connection, and closes it in a finally block.
 */
public class DBConnection {

    private static String driver;
    private static String url;
    private static String username;
    private static String password;

    // Static initializer: runs once when the class is first loaded.
    static {
        try {
            // Load properties file from classpath (src/main/resources/db.properties)
            InputStream input = DBConnection.class
                    .getClassLoader()
                    .getResourceAsStream("db.properties");

            if (input == null) {
                throw new RuntimeException("db.properties not found in classpath!");
            }

            Properties props = new Properties();
            props.load(input);

            driver   = props.getProperty("db.driver");
            url      = props.getProperty("db.url");
            username = props.getProperty("db.username");
            password = props.getProperty("db.password");

            // Register the JDBC driver with the DriverManager
            Class.forName(driver);

        } catch (IOException | ClassNotFoundException e) {
            throw new RuntimeException("Failed to initialize DBConnection: " + e.getMessage(), e);
        }
    }

    /**
     * Returns a new JDBC connection to the emilk_db database.
     * Caller is responsible for closing this connection.
     */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, username, password);
    }
}
