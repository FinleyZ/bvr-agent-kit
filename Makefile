# BVR Agent Kit - Development Makefile
# Convenient shortcuts for common development tasks

.PHONY: help dev-db dev-backend dev-frontend check clean reset-db logs-db logs-backend logs-frontend health

# Default target
help:
	@echo "BVR Agent Kit - Development Commands"
	@echo ""
	@echo "Starting services (use in separate terminals):"
	@echo "  make dev-db          Start PostgreSQL database"
	@echo "  make dev-backend     Start Spring Boot backend"
	@echo "  make dev-frontend    Start Next.js frontend"
	@echo ""
	@echo "Health checks:"
	@echo "  make check           Verify all services are running"
	@echo "  make health          Check backend health endpoint"
	@echo ""
	@echo "Logs:"
	@echo "  make logs-db         Show database logs"
	@echo "  make logs-backend    Show backend logs (if running via Docker)"
	@echo "  make logs-frontend   Show frontend logs (if running via Docker)"
	@echo ""
	@echo "Maintenance:"
	@echo "  make clean           Clean build artifacts"
	@echo "  make reset-db        Reset database (WARNING: deletes data!)"
	@echo "  make test-backend    Run backend tests"
	@echo "  make test-frontend   Run frontend tests"
	@echo ""
	@echo "Quick start workflow:"
	@echo "  Terminal 1: make dev-db"
	@echo "  Terminal 2: make dev-backend"
	@echo "  Terminal 3: make dev-frontend"

# Start database
dev-db:
	@echo "🐘 Starting PostgreSQL database..."
	cd docker && docker-compose up

# Start backend
dev-backend:
	@echo "🍃 Starting Spring Boot backend..."
	@echo "📍 Backend will be available at http://localhost:8080"
	cd backend && ./mvnw spring-boot:run

# Start frontend
dev-frontend:
	@echo "⚛️  Starting Next.js frontend..."
	@echo "📍 Frontend will be available at http://localhost:3000"
	cd frontend && npm run dev

# Check if services are running
check:
	@echo "Checking services..."
	@echo -n "Database: "
	@docker ps | grep bvr-agent-kit-db > /dev/null && echo "✅ Running" || echo "❌ Not running"
	@echo -n "Backend: "
	@curl -s http://localhost:8080/actuator/health > /dev/null && echo "✅ Running" || echo "❌ Not running"
	@echo -n "Frontend: "
	@curl -s http://localhost:3000 > /dev/null && echo "✅ Running" || echo "❌ Not running"

# Check backend health
health:
	@curl http://localhost:8080/actuator/health | jq .

# View logs
logs-db:
	docker logs -f bvr-agent-kit-db

logs-backend:
	@echo "Note: Backend logs appear in the terminal where you ran 'make dev-backend'"
	@echo "If running via Docker, use: docker logs -f bvr-agent-kit-backend"

logs-frontend:
	@echo "Note: Frontend logs appear in the terminal where you ran 'make dev-frontend'"
	@echo "If running via Docker, use: docker logs -f bvr-agent-kit-frontend"

# Clean build artifacts
clean:
	@echo "🧹 Cleaning build artifacts..."
	cd backend && ./mvnw clean
	cd frontend && rm -rf .next node_modules/.cache

# Reset database (WARNING: deletes all data)
reset-db:
	@echo "⚠️  WARNING: This will delete all database data!"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		cd docker && docker-compose down -v && docker-compose up -d; \
		echo "✅ Database reset complete"; \
	else \
		echo "❌ Database reset cancelled"; \
	fi

# Run backend tests
test-backend:
	@echo "🧪 Running backend tests..."
	cd backend && ./mvnw test

# Run frontend tests
test-frontend:
	@echo "🧪 Running frontend tests..."
	cd frontend && npm test

# Install dependencies
install-backend:
	@echo "📦 Installing backend dependencies..."
	cd backend && ./mvnw dependency:go-offline

install-frontend:
	@echo "📦 Installing frontend dependencies..."
	cd frontend && npm install

# Build for production
build-backend:
	@echo "🏗️  Building backend for production..."
	cd backend && ./mvnw clean package -DskipTests

build-frontend:
	@echo "🏗️  Building frontend for production..."
	cd frontend && npm run build

# Full setup for new developers
setup: install-backend install-frontend
	@echo "✅ Setup complete!"
	@echo ""
	@echo "Next steps:"
	@echo "  1. Terminal 1: make dev-db"
	@echo "  2. Terminal 2: make dev-backend"
	@echo "  3. Terminal 3: make dev-frontend"
