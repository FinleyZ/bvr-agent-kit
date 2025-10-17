# BVR Agent Kit - Complete Development Workflow Guide

## Executive Summary

**For Phase 1-2 MVP (Learning):** Use **3 separate terminals** for database, backend, and frontend.

**Why?** You're learning Spring Boot - you need crystal-clear log visibility, independent service control, and easy debugging. This workflow optimizes for learning speed and debugging efficiency.

---

## Table of Contents
1. [Quick Start](#quick-start)
2. [Detailed Workflow Comparison](#detailed-workflow-comparison)
3. [Professional Best Practices](#professional-best-practices)
4. [Debugging Guide](#debugging-guide)
5. [Production Migration Path](#production-migration-path)

---

## Quick Start

### Step 1: Verify Prerequisites
```bash
java -version    # Should be 17+
node -v          # Should be 18+
docker ps        # Docker Desktop should be running
```

### Step 2: Start Services in Separate Terminals

**Terminal 1 - Database:**
```bash
./dev-db.sh
# Or manually: cd docker && docker-compose up
```

**Wait for this message:**
```
database system is ready to accept connections
```

**Terminal 2 - Backend:**
```bash
./dev-backend.sh
# Or manually: cd backend && ./mvnw spring-boot:run
```

**Wait for this message:**
```
Started AgentKitApplication in X.XXX seconds
```

**Terminal 3 - Frontend:**
```bash
./dev-frontend.sh
# Or manually: cd frontend && npm run dev
```

**Wait for this message:**
```
Local: http://localhost:3000
```

### Step 3: Verify Everything Works
```bash
# Check backend health
curl http://localhost:8080/actuator/health

# Open frontend
open http://localhost:3000
```

---

## Detailed Workflow Comparison

### Option 1: Separate Terminals (RECOMMENDED for MVP)

**Setup:**
```bash
# Terminal 1
./dev-db.sh

# Terminal 2
./dev-backend.sh

# Terminal 3
./dev-frontend.sh
```

**Pros:**
- ✅ Crystal-clear log visibility (critical for learning Spring Boot)
- ✅ Independent restart (change backend → restart only backend)
- ✅ Easy IDE debugger attachment
- ✅ Graceful shutdown (Ctrl+C per service)
- ✅ Error isolation (immediately see which service failed)
- ✅ Copy/paste log snippets for troubleshooting

**Cons:**
- ❌ Requires multiple terminal windows/tabs
- ❌ Need to start services in correct order
- ❌ No single "start everything" command

**When to Use:**
- You're learning Spring Boot (YES - this is you!)
- Active development with frequent restarts
- Debugging complex issues
- Need to see SQL queries, stack traces, startup logs

**Real-World Example:**
You add a new JPA entity. Restart flow:
1. Ctrl+C in Terminal 2 (backend only)
2. Re-run `./dev-backend.sh`
3. Watch Hibernate create table (learning!)
4. Frontend stays running (no interruption)

---

### Option 2: All-in-One Script with Concurrently (Future)

**Setup:**
First, create root `package.json`:
```json
{
  "name": "bvr-agent-kit-root",
  "private": true,
  "scripts": {
    "dev:all": "concurrently \"npm:dev:*\" --names \"DB,BACKEND,FRONTEND\" --prefix-colors \"blue,green,magenta\" --kill-others-on-fail",
    "dev:db": "cd docker && docker-compose up",
    "dev:backend": "cd backend && ./mvnw spring-boot:run",
    "dev:frontend": "cd frontend && npm run dev"
  },
  "devDependencies": {
    "concurrently": "^8.2.2"
  }
}
```

Then:
```bash
npm install
npm run dev:all
```

**Pros:**
- ✅ Single command to start everything
- ✅ Color-coded logs per service
- ✅ Kills all if one fails (prevents zombie processes)

**Cons:**
- ❌ Mixed logs (harder to read)
- ❌ Restart all or none (no granular control)
- ❌ Harder to copy/paste specific service logs

**When to Use:**
- After Phase 2 (you're comfortable with each service)
- Quick demos
- CI/CD testing environments
- When you rarely need to restart individual services

---

### Option 3: Docker Compose Full Stack (Phase 3+)

**Setup:**
Extend `docker/docker-compose.yml`:
```yaml
version: '3.8'

services:
  postgres:
    # ... existing config ...

  backend:
    build:
      context: ../backend
      dockerfile: Dockerfile.dev
    ports:
      - "8080:8080"
    environment:
      SPRING_DATASOURCE_URL: jdbc:postgresql://postgres:5432/bvr_agent_kit
      SPRING_DATASOURCE_USERNAME: postgres
      SPRING_DATASOURCE_PASSWORD: postgres
    depends_on:
      - postgres
    volumes:
      - ../backend:/app  # Hot reload

  frontend:
    build:
      context: ../frontend
      dockerfile: Dockerfile.dev
    ports:
      - "3000:3000"
    environment:
      NEXT_PUBLIC_API_URL: http://localhost:8080
    volumes:
      - ../frontend:/app
      - /app/node_modules
```

Then:
```bash
docker-compose -f docker/docker-compose.yml up
```

**Pros:**
- ✅ Matches production environment exactly
- ✅ Easy for new team members (no local setup)
- ✅ Consistent across all developer machines
- ✅ Network isolation

**Cons:**
- ❌ Slower startup (building images)
- ❌ Harder to debug (need to exec into containers)
- ❌ More complex (Dockerfiles for each service)
- ❌ Hot reload can be tricky

**When to Use:**
- Phase 3-4 (microservices)
- Multiple backend services
- Integration testing
- Mirroring production environment

---

### Option 4: Kubernetes Local Development (Phase 4)

**Tools:** Skaffold, Tilt, or minikube

**When to Use:**
- Production uses Kubernetes
- Multiple microservices (5+)
- Complex service mesh
- Learning Kubernetes

**NOT recommended for Phase 1-2 MVP.**

---

## Professional Best Practices

### What Professional Teams Actually Do

**Phase 1 (Early Startup/Prototype):**
- Separate terminals
- Shell scripts for common tasks
- Minimal tooling

**Phase 2 (Product-Market Fit):**
- Separate terminals still common
- Docker for database only
- IDE debugging heavily used

**Phase 3 (Scaling Team):**
- Docker Compose for backend services
- Frontend still runs locally (hot reload)
- Makefile or npm scripts for orchestration

**Phase 4 (Enterprise):**
- Full Docker Compose or Kubernetes
- Automated environment provisioning
- Production-like local environment

### Hot Reload Strategy

**Backend (Spring Boot):**

Add to `backend/pom.xml`:
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-devtools</artifactId>
    <scope>runtime</scope>
    <optional>true</optional>
</dependency>
```

This enables:
- Automatic restart on classpath changes
- LiveReload for browser (with extension)
- Property defaults optimization

**Frontend (Next.js):**
Already configured with Turbopack (`--turbopack` flag in `npm run dev`):
- Sub-second Fast Refresh
- Instant HMR (Hot Module Replacement)
- TypeScript error overlay

### Environment Variable Management

**Backend:**

Use Spring profiles:
```
backend/src/main/resources/
├── application.properties          # Shared config
├── application-dev.properties      # Local development
├── application-staging.properties  # Staging environment
└── application-prod.properties     # Production (encrypted!)
```

Start with profile:
```bash
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev
```

**Frontend:**

Use Next.js environment files:
```
frontend/
├── .env.local          # Local development (gitignored)
├── .env.development    # Development defaults
├── .env.production     # Production defaults
└── .env.local.example  # Template for team
```

Access in code:
```typescript
const API_URL = process.env.NEXT_PUBLIC_API_URL;
```

### Terminal Layout Recommendations

**iTerm2 (macOS):**
```
┌─────────────┬─────────────┐
│             │             │
│  Backend    │  Frontend   │
│  Logs       │  Logs       │
│             │             │
├─────────────┴─────────────┤
│                           │
│  Database Logs            │
│                           │
└───────────────────────────┘
```

**tmux (cross-platform):**
```bash
# Create session
tmux new -s bvr-agent-kit

# Split horizontally
Ctrl+b %

# Split vertically
Ctrl+b "

# Navigate panes
Ctrl+b arrow-keys
```

**VS Code (built-in):**
Use integrated terminal with splits (Cmd+\ on Mac, Ctrl+\ on Windows)

---

## Debugging Guide

### Backend Debugging

**Method 1: IDE Debugger (IntelliJ IDEA)**
1. Open `backend/src/main/java/com/bvrlab/agentkit/AgentKitApplication.java`
2. Right-click → Debug 'AgentKitApplication'
3. Set breakpoints in controllers/services
4. Access API endpoint → debugger pauses

**Method 2: Remote Debugging**
```bash
# Start with debug port
./mvnw spring-boot:run -Dspring-boot.run.jvmArguments="-Xdebug -Xrunjdwp:transport=dt_socket,server=y,suspend=n,address=5005"

# Attach IDE to port 5005
```

**Method 3: Log-Based Debugging**
Add to `application-dev.properties`:
```properties
logging.level.com.bvrlab=TRACE
spring.jpa.show-sql=true
spring.jpa.properties.hibernate.format_sql=true
```

### Frontend Debugging

**Browser DevTools:**
1. Open http://localhost:3000
2. F12 → Sources tab
3. Cmd+P → search for TypeScript file
4. Set breakpoints
5. Trigger interaction

**VS Code Debugger:**
Add `.vscode/launch.json`:
```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Next.js: debug server-side",
      "type": "node-terminal",
      "request": "launch",
      "command": "npm run dev",
      "cwd": "${workspaceFolder}/frontend"
    },
    {
      "name": "Next.js: debug client-side",
      "type": "chrome",
      "request": "launch",
      "url": "http://localhost:3000"
    }
  ]
}
```

**React DevTools:**
Install browser extension:
- Chrome: https://chrome.google.com/webstore → "React Developer Tools"
- Firefox: https://addons.mozilla.org/firefox → "React DevTools"

### Database Debugging

**Connect via CLI:**
```bash
docker exec -it bvr-agent-kit-db psql -U postgres -d bvr_agent_kit

# Useful SQL commands
\dt             -- List tables
\d+ table_name  -- Describe table
SELECT * FROM users LIMIT 10;
```

**Connect via GUI:**
- **DBeaver** (free, cross-platform)
- **pgAdmin** (PostgreSQL-specific)
- **DataGrip** (paid, JetBrains)

Connection details:
```
Host: localhost
Port: 5432
Database: bvr_agent_kit
Username: postgres
Password: postgres
```

---

## Production Migration Path

### Phase 1-2 → Phase 3 (Microservices)

**Changes:**
1. Split backend into services (Auth, Core, AI Agent)
2. Add Redis for caching
3. Add message queue (RabbitMQ/Kafka) for async tasks
4. Introduce API Gateway

**Local Development:**
```bash
# Option A: Still use terminals (6-7 terminals)
./dev-db.sh
./dev-redis.sh
./dev-auth-service.sh
./dev-core-service.sh
./dev-ai-service.sh
./dev-gateway.sh
./dev-frontend.sh

# Option B: Switch to Docker Compose (RECOMMENDED)
docker-compose -f docker/docker-compose.dev.yml up
```

### Phase 3 → Phase 4 (Production)

**Changes:**
1. Containerize all services (production Dockerfiles)
2. Kubernetes manifests (Deployments, Services, Ingress)
3. Helm charts for environment management
4. CI/CD pipeline (GitHub Actions/GitLab CI)

**Local Development:**
```bash
# Option A: Minikube
minikube start
kubectl apply -f k8s/
skaffold dev  # Hot reload in K8s

# Option B: Docker Compose (still valid)
docker-compose -f docker/docker-compose.prod.yml up
```

**Production Deployment:**
```bash
# Build images
docker build -t bvr-agent-kit-backend:v1.0 backend/
docker build -t bvr-agent-kit-frontend:v1.0 frontend/

# Push to registry
docker push your-registry.com/bvr-agent-kit-backend:v1.0

# Deploy via Helm
helm install bvr-agent-kit ./helm-chart --namespace production
```

---

## Common Issues & Solutions

### Issue: Port Already in Use

**Symptom:**
```
Error: Port 8080 is already in use
```

**Solution:**
```bash
# Find and kill process
lsof -ti:8080 | xargs kill -9

# Verify
lsof -i:8080  # Should return nothing
```

### Issue: Database Connection Refused

**Symptom:**
```
org.postgresql.util.PSQLException: Connection refused
```

**Solution:**
```bash
# Check if database is running
docker ps | grep postgres

# If not, start it
cd docker && docker-compose up -d

# Check logs
docker logs bvr-agent-kit-db
```

### Issue: Frontend Can't Reach Backend (CORS)

**Symptom:**
Browser console shows:
```
Access to fetch at 'http://localhost:8080/api/...' from origin 'http://localhost:3000' has been blocked by CORS policy
```

**Solution:**
Add to `backend/src/main/resources/application-dev.properties`:
```properties
spring.web.cors.allowed-origins=http://localhost:3000
spring.web.cors.allowed-methods=GET,POST,PUT,DELETE,OPTIONS
spring.web.cors.allowed-headers=*
spring.web.cors.allow-credentials=true
```

Or create CORS configuration class:
```java
@Configuration
public class CorsConfig {
    @Bean
    public WebMvcConfigurer corsConfigurer() {
        return new WebMvcConfigurer() {
            @Override
            public void addCorsMappings(CorsRegistry registry) {
                registry.addMapping("/**")
                    .allowedOrigins("http://localhost:3000")
                    .allowedMethods("GET", "POST", "PUT", "DELETE", "OPTIONS")
                    .allowedHeaders("*")
                    .allowCredentials(true);
            }
        };
    }
}
```

### Issue: Spring Boot Slow Startup

**Symptom:**
Backend takes 30+ seconds to start

**Solution:**
1. Check internet connection (Maven downloading dependencies)
2. Use local Maven cache: `./mvnw dependency:go-offline`
3. Disable unnecessary auto-configurations
4. Reduce logging verbosity

### Issue: Next.js Build Errors After Dependency Update

**Symptom:**
```
Error: Module not found
```

**Solution:**
```bash
cd frontend
rm -rf node_modules .next
npm install
npm run dev
```

---

## Final Recommendations

### For Phase 1-2 MVP (Current):

**✅ DO:**
- Use 3 separate terminals
- Enable verbose logging in Spring Boot (`spring.jpa.show-sql=true`)
- Use IDE debugger for complex backend issues
- Restart services frequently to understand lifecycle
- Read startup logs carefully (learning opportunity!)

**❌ DON'T:**
- Use Docker Compose for all services (overkill for MVP)
- Suppress logs (you need to learn from them)
- Mix dev and prod configs
- Commit `.env.local` or `application-local.properties`
- Run services in background with `&` (you'll lose log visibility)

### When to Upgrade:

**Switch to Docker Compose when:**
- You have 4+ backend services
- Team has 3+ developers (environment consistency matters)
- You're comfortable with each service individually
- You rarely need to see detailed logs

**Switch to Kubernetes when:**
- Production uses Kubernetes
- You have 10+ microservices
- You need service mesh (Istio/Linkerd)
- You're optimizing for cloud-native deployment

---

## Quick Reference

### Service Status Checks
```bash
# Database
docker ps | grep postgres
docker logs -f bvr-agent-kit-db

# Backend
curl http://localhost:8080/actuator/health
curl http://localhost:8080/actuator/info

# Frontend
curl http://localhost:3000
```

### Restart Flows
```bash
# Full restart (nuclear option)
# Terminal 1: Ctrl+C, then ./dev-db.sh
# Terminal 2: Ctrl+C, then ./dev-backend.sh
# Terminal 3: Ctrl+C, then ./dev-frontend.sh

# Backend only (most common)
# Terminal 2: Ctrl+C, then ./dev-backend.sh

# Frontend only
# Terminal 3: Ctrl+C, then ./dev-frontend.sh
```

### Clean State
```bash
# Reset database (WARNING: deletes all data!)
cd docker && docker-compose down -v && docker-compose up -d

# Clean backend build
cd backend && ./mvnw clean install

# Clean frontend build
cd frontend && rm -rf .next node_modules && npm install
```

---

## Resources

**Spring Boot:**
- Official Docs: https://spring.io/projects/spring-boot
- Baeldung Tutorials: https://www.baeldung.com/spring-boot
- Spring Boot Actuator: https://docs.spring.io/spring-boot/docs/current/reference/html/actuator.html

**Next.js:**
- Official Docs: https://nextjs.org/docs
- App Router Guide: https://nextjs.org/docs/app
- Environment Variables: https://nextjs.org/docs/app/building-your-application/configuring/environment-variables

**PostgreSQL:**
- Official Docs: https://www.postgresql.org/docs/
- pgAdmin: https://www.pgadmin.org/

**Docker:**
- Docker Compose Docs: https://docs.docker.com/compose/
- Docker Desktop: https://www.docker.com/products/docker-desktop/

---

## Summary

For your Phase 1-2 MVP learning journey, **stick with 3 separate terminals**. This workflow maximizes learning, debugging efficiency, and development speed. As you grow comfortable and move into Phase 3 microservices, you'll naturally transition to Docker Compose or more advanced orchestration.

**Your immediate action items:**
1. Run `./dev-db.sh` in Terminal 1
2. Run `./dev-backend.sh` in Terminal 2 (after DB is ready)
3. Run `./dev-frontend.sh` in Terminal 3
4. Keep all terminals visible
5. Watch the logs and learn!

Happy coding!
