# BVR Agent Kit - Development Workflow

## Quick Start (MVP Phase)

### Prerequisites
- Java 17+ (verify: `java -version`)
- Node.js 18+ (verify: `node -v`)
- Docker Desktop running (verify: `docker ps`)
- PostgreSQL client (optional, for database inspection)

### Starting Services

**Open 3 terminals and run:**

```bash
# Terminal 1 - Database
./dev-db.sh

# Terminal 2 - Backend (wait for DB to be ready first)
./dev-backend.sh

# Terminal 3 - Frontend
./dev-frontend.sh
```

### Service URLs

| Service | URL | Purpose |
|---------|-----|---------|
| Frontend | http://localhost:3000 | Next.js UI |
| Backend API | http://localhost:8080 | Spring Boot REST API |
| Database | localhost:5432 | PostgreSQL (internal) |

### Development Workflow

#### 1. **Database Changes**
```bash
# View logs
docker logs -f bvr-agent-kit-db

# Connect to PostgreSQL
docker exec -it bvr-agent-kit-db psql -U postgres -d bvr_agent_kit

# Reset database (WARNING: deletes all data)
cd docker && docker-compose down -v && docker-compose up -d
```

#### 2. **Backend Changes**
Spring Boot auto-restarts on file changes (if spring-boot-devtools is configured).

**Manual restart:**
- Press `Ctrl+C` in backend terminal
- Re-run `./dev-backend.sh`

**Useful commands:**
```bash
# Full rebuild
cd backend && ./mvnw clean install

# Run tests
cd backend && ./mvnw test

# Check logs for specific classes
# Add to application.properties:
# logging.level.com.bvrlab=DEBUG
```

#### 3. **Frontend Changes**
Next.js Fast Refresh handles most changes automatically. If UI breaks:
- Check browser console (F12)
- Check terminal for build errors
- Hard refresh browser (Cmd+Shift+R on Mac, Ctrl+F5 on Windows)

**Manual restart (rarely needed):**
- Press `Ctrl+C` in frontend terminal
- Delete `.next` folder: `rm -rf frontend/.next`
- Re-run `./dev-frontend.sh`

### Debugging

#### Backend Debugging (IntelliJ IDEA / VS Code)
1. Instead of `./dev-backend.sh`, run from IDE:
   - **IntelliJ**: Right-click main class → Debug
   - **VS Code**: Use Spring Boot Dashboard extension
2. Set breakpoints in Java code
3. Access API from frontend or Postman

#### Frontend Debugging (Browser DevTools)
1. Open http://localhost:3000
2. Press F12 → Sources tab
3. Set breakpoints in TypeScript code
4. Use React DevTools extension for component inspection

### Common Issues

#### Port Already in Use
```bash
# Kill process on port 8080 (backend)
lsof -ti:8080 | xargs kill -9

# Kill process on port 3000 (frontend)
lsof -ti:3000 | xargs kill -9

# Kill process on port 5432 (database)
docker-compose -f docker/docker-compose.yml down
```

#### Database Connection Failed
1. Ensure Docker is running: `docker ps`
2. Check database is up: `docker logs bvr-agent-kit-db`
3. Verify credentials in `backend/src/main/resources/application.properties`

#### Frontend Can't Reach Backend
1. Check backend is running: `curl http://localhost:8080/actuator/health`
2. Verify CORS configuration in Spring Boot
3. Check browser console for CORS errors

### Environment Variables

#### Backend (application.properties)
```properties
# Database
spring.datasource.url=jdbc:postgresql://localhost:5432/bvr_agent_kit
spring.datasource.username=postgres
spring.datasource.password=postgres

# JPA
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true

# Server
server.port=8080
```

#### Frontend (.env.local)
Create `frontend/.env.local`:
```env
NEXT_PUBLIC_API_URL=http://localhost:8080
```

### When to Use Scripts vs IDE

| Scenario | Recommendation |
|----------|----------------|
| Learning Spring Boot | Use `./dev-backend.sh` to see full logs |
| Debugging backend logic | Use IDE debugger |
| Quick frontend changes | Use `./dev-frontend.sh` |
| Complex frontend debugging | Use browser DevTools + React DevTools |
| Database schema changes | Use terminal + PostgreSQL client |

---

## Advanced: Optional Tools (Future Phase 3-4)

### Option A: Concurrently (All-in-One Terminal)
**When to use:** After you're comfortable with each service individually

```bash
npm install -g concurrently
```

Create `package.json` in root:
```json
{
  "scripts": {
    "dev:all": "concurrently \"npm:dev:*\" --names \"DB,BACKEND,FRONTEND\" --prefix-colors \"blue,green,magenta\"",
    "dev:db": "cd docker && docker-compose up",
    "dev:backend": "cd backend && ./mvnw spring-boot:run",
    "dev:frontend": "cd frontend && npm run dev"
  }
}
```

Then: `npm run dev:all`

### Option B: Docker Compose (Full Stack)
**When to use:** Phase 3-4 microservices, or when deploying to staging

Extend `docker/docker-compose.yml` to include backend and frontend containers.

### Option C: Kubernetes (Production)
**When to use:** Phase 4, multi-service orchestration at scale

---

## Migration Path to Phase 3-4

### Phase 3: Microservices
Your terminal workflow stays similar, but you'll have more terminals:
- Terminal 1: Database + Redis (Docker Compose)
- Terminal 2: Auth Service (Spring Boot)
- Terminal 3: Core API Service (Spring Boot)
- Terminal 4: AI Agent Service (Spring Boot)
- Terminal 5: Frontend (Next.js)

**At this point**, switch to Docker Compose or Kubernetes for local development.

### Phase 4: Production
- All services containerized
- Kubernetes manifests for orchestration
- CI/CD pipeline handles deployments
- Local development uses Skaffold or Tilt for hot reload in Kubernetes

---

## Pro Tips for Learning Spring Boot

1. **Watch the startup logs carefully** - Spring Boot prints which beans are created, which ports are bound, and connection pool status. This teaches you how the framework works.

2. **Enable SQL logging** - Add `spring.jpa.show-sql=true` to see every query. You'll learn Hibernate/JPA patterns quickly.

3. **Use Spring Boot Actuator** - Add this dependency to `pom.xml`:
   ```xml
   <dependency>
       <groupId>org.springframework.boot</groupId>
       <artifactId>spring-boot-starter-actuator</artifactId>
   </dependency>
   ```
   Access http://localhost:8080/actuator/health to verify backend is running.

4. **IDE integration beats terminal for debugging** - Once comfortable with logs, switch to IDE debugging for complex issues.

5. **Keep terminals visible** - Use a terminal multiplexer (tmux/iTerm2 splits) or IDE's built-in terminal to see all logs simultaneously.

---

## What to Avoid (Anti-Patterns)

❌ **Don't** run all services in one terminal with `&` backgrounds - you'll lose log visibility
❌ **Don't** use complex orchestration (Kubernetes) during MVP - overkill for learning
❌ **Don't** suppress logs (`> /dev/null`) - you're learning, you NEED to see output
❌ **Don't** mix development and production configs - use Spring profiles (`application-dev.properties`)
❌ **Don't** commit `.env.local` or `application-local.properties` - add to `.gitignore`

✅ **Do** keep it simple during Phase 1-2
✅ **Do** read the logs - they're teaching you
✅ **Do** restart services often - learn what changes require restart
✅ **Do** use separate terminals until services become second nature
