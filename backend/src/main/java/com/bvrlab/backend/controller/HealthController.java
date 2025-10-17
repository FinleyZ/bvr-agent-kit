package com.bvrlab.backend.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Health check controller - provides simple endpoints to verify the API is running
 */
@RestController  // Tells Spring Boot this class handles HTTP requests and returns JSON
@RequestMapping("/api")  // All endpoints in this class start with /api
public class HealthController {

    /**
     * Simple health check endpoint
     * Access at: http://localhost:8080/api/health
     *
     * @return A simple status message
     */
    @GetMapping("/health")  // This method handles GET requests to /api/health
    public HealthResponse health() {
        return new HealthResponse("OK", "BVR Agent Kit API is running");
    }

    /**
     * Simple response class for health endpoint
     * Java 17 'record' - automatically creates constructor, getters, equals, hashCode
     * Spring Boot will convert this to JSON: {"status":"OK","message":"..."}
     */
    public record HealthResponse(String status, String message) {
    }
}
