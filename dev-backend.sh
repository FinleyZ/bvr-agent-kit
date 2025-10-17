#!/bin/bash
# Start Spring Boot backend with development profile
# Usage: ./dev-backend.sh

set -e

echo "🍃 Starting Spring Boot backend..."
echo "📍 Backend will be available at http://localhost:8080"
echo "📋 Logs will appear below. Press Ctrl+C to stop."
echo ""

cd backend && ./mvnw spring-boot:run

# Spring Boot features automatic restart via spring-boot-devtools
# Useful Maven commands:
# - ./mvnw clean install (rebuild after major changes)
# - ./mvnw test (run tests)
# - ./mvnw spring-boot:run -Dspring-boot.run.profiles=dev (explicit profile)
