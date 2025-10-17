package com.bvrlab.backend.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.sql.Connection;

/**
 * Database test controller - verifies database connection is working
 */
@RestController
@RequestMapping("/api/db")
public class DatabaseTestController {

    @Autowired
    private DataSource dataSource;

    /**
     * Test database connection
     * Access at: http://localhost:8080/api/db/test
     *
     * @return Connection status
     */
    @GetMapping("/test")
    public DatabaseTestResponse testConnection() {
        try (Connection connection = dataSource.getConnection()) {
            String dbName = connection.getCatalog();
            String dbUrl = connection.getMetaData().getURL();
            return new DatabaseTestResponse(
                true,
                "Database connection successful",
                dbName,
                dbUrl
            );
        } catch (Exception e) {
            return new DatabaseTestResponse(
                false,
                "Database connection failed: " + e.getMessage(),
                null,
                null
            );
        }
    }

    /**
     * Response for database test endpoint
     */
    public record DatabaseTestResponse(
        boolean connected,
        String message,
        String databaseName,
        String databaseUrl
    ) {
    }
}
