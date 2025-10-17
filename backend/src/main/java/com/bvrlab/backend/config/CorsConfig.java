package com.bvrlab.backend.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * CORS Configuration
 *
 * CORS = Cross-Origin Resource Sharing
 * This allows your frontend (running on localhost:3000) to make requests
 * to your backend (running on localhost:8080)
 *
 * Without this, browsers would block the requests for security reasons
 */
@Configuration  // Tells Spring Boot this is a configuration class
public class CorsConfig implements WebMvcConfigurer {

    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/api/**")  // Apply CORS to all /api/* endpoints
                .allowedOrigins("http://localhost:3000")  // Allow requests from Next.js frontend
                .allowedMethods("GET", "POST", "PUT", "DELETE", "PATCH")  // Allowed HTTP methods
                .allowedHeaders("*")  // Allow all headers
                .allowCredentials(true);  // Allow cookies/authentication
    }
}
