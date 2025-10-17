# Development Plan - Phase 1: Documentation Generation Agent

## Overview
Build the first feature of BVR Agent Kit - an AI-powered documentation generation agent that analyzes codebases and creates comprehensive project documentation.

---

## Database Schema Design

### Tables Overview
- `projects`: Stores information about codebases to analyze
- `documentation_sessions`: Tracks documentation generation runs
- `documentation_sections`: Individual documentation sections (architecture, setup, API docs, etc.)
- `conversation_messages`: Multi-turn chat history for documentation refinement

### Complete SQL Schema

```sql
-- Projects table: stores the codebase metadata
CREATE TABLE projects (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    repository_path TEXT NOT NULL,  -- Local path or Git URL
    programming_language VARCHAR(50),
    framework VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Documentation sessions: each time agent generates docs
CREATE TABLE documentation_sessions (
    id BIGSERIAL PRIMARY KEY,
    project_id BIGINT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    status VARCHAR(50) NOT NULL,  -- PENDING, IN_PROGRESS, COMPLETED, FAILED
    generation_type VARCHAR(50),  -- INITIAL, REFINEMENT, REGENERATION
    prompt_context TEXT,  -- User's custom instructions
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,
    error_message TEXT
);

-- Documentation sections: the actual generated content
CREATE TABLE documentation_sections (
    id BIGSERIAL PRIMARY KEY,
    session_id BIGINT NOT NULL REFERENCES documentation_sessions(id) ON DELETE CASCADE,
    section_type VARCHAR(100) NOT NULL,  -- ARCHITECTURE, SETUP_GUIDE, API_DOCS, DEV_GUIDELINES, etc.
    title VARCHAR(500) NOT NULL,
    content TEXT NOT NULL,  -- Markdown content
    order_index INTEGER NOT NULL,  -- Display order
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Conversation messages: for refinement chat
CREATE TABLE conversation_messages (
    id BIGSERIAL PRIMARY KEY,
    session_id BIGINT NOT NULL REFERENCES documentation_sessions(id) ON DELETE CASCADE,
    role VARCHAR(20) NOT NULL,  -- USER, ASSISTANT, SYSTEM
    content TEXT NOT NULL,
    tokens_used INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for common queries
CREATE INDEX idx_sessions_project ON documentation_sessions(project_id);
CREATE INDEX idx_sections_session ON documentation_sections(session_id);
CREATE INDEX idx_messages_session ON conversation_messages(session_id);
CREATE INDEX idx_sessions_status ON documentation_sessions(status);
```

### Why This Structure?
- **Separation of concerns**: Projects are separate from documentation sessions (you can regenerate docs multiple times)
- **Versioning-ready**: Each session creates a new set of documentation sections
- **Conversation history**: Stored per session for context-aware refinements
- **Scalable**: Foreign keys with proper indexes support future features like comparing documentation versions

---

## API Endpoint Structure

### Base URL
```
http://localhost:8080/api
```

### Endpoints

#### Project Management
```
POST   /api/projects                    - Create new project
GET    /api/projects                    - List all projects
GET    /api/projects/{id}               - Get project details
PUT    /api/projects/{id}               - Update project
DELETE /api/projects/{id}               - Delete project
```

#### Documentation Generation
```
POST   /api/projects/{id}/docs/generate - Trigger documentation generation
GET    /api/projects/{id}/docs/sessions - List documentation sessions
GET    /api/docs/sessions/{sessionId}   - Get session details + all sections
DELETE /api/docs/sessions/{sessionId}   - Delete a session
```

#### Conversation (Refinement)
```
POST   /api/docs/sessions/{sessionId}/chat  - Send refinement message
GET    /api/docs/sessions/{sessionId}/chat  - Get conversation history
```

#### Status Polling
```
GET    /api/docs/sessions/{sessionId}/status - Check generation progress
```

### Request/Response Examples

#### Create Project
```json
// POST /api/projects
Request:
{
  "name": "My Awesome App",
  "description": "E-commerce platform",
  "repositoryPath": "/Users/dev/my-app",
  "programmingLanguage": "Java",
  "framework": "Spring Boot"
}

Response:
{
  "id": 1,
  "name": "My Awesome App",
  "description": "E-commerce platform",
  "repositoryPath": "/Users/dev/my-app",
  "programmingLanguage": "Java",
  "framework": "Spring Boot",
  "createdAt": "2024-01-15T10:30:00",
  "updatedAt": "2024-01-15T10:30:00"
}
```

#### Generate Documentation
```json
// POST /api/projects/1/docs/generate
Request:
{
  "promptContext": "Focus on security architecture and API authentication flows"
}

Response:
{
  "sessionId": 123,
  "status": "IN_PROGRESS",
  "message": "Documentation generation started"
}
```

#### Chat Refinement
```json
// POST /api/docs/sessions/123/chat
Request:
{
  "message": "Can you add more details about the database schema?"
}

Response:
{
  "messageId": 456,
  "role": "ASSISTANT",
  "content": "I've updated the database documentation section...",
  "updatedSections": [
    {
      "sectionId": 789,
      "sectionType": "ARCHITECTURE",
      "title": "Database Schema",
      "content": "## Database Schema\n\n..."
    }
  ]
}
```

---

## Claude API Integration

### For MVP (Phase 1-2): Direct HTTP Client Integration

**Architecture Decision:**
- Use Spring's `WebClient` (modern, reactive) for HTTP calls
- Create a dedicated service: `ClaudeApiService`
- Store API key in environment variables (never in code)
- Implement retry logic and error handling from day one

### Dependencies Needed (pom.xml)

```xml
<!-- Add to dependencies section -->
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
<dependency>
    <groupId>com.fasterxml.jackson.core</groupId>
    <artifactId>jackson-databind</artifactId>
</dependency>
```

### Configuration (application.yml)

```yaml
# Claude API Configuration
claude:
  api:
    key: ${CLAUDE_API_KEY}  # Read from environment variable
    base-url: https://api.anthropic.com/v1
    model: claude-3-5-sonnet-20241022
    max-tokens: 4096
    timeout-seconds: 60
```

### Service Structure

```java
@Service
public class ClaudeApiService {

    private final WebClient webClient;

    @Value("${claude.api.key}")
    private String apiKey;

    @Value("${claude.api.model}")
    private String model;

    // Method: sendMessage(conversationHistory, systemPrompt)
    // Returns: Claude's response

    // Method: generateDocumentation(codebaseContext, instructions)
    // Returns: Generated documentation sections

    // Method: refineDocumentation(currentDoc, userFeedback, conversationHistory)
    // Returns: Updated documentation
}
```

### Best Practices for MVP
1. **Cost Control**: Track token usage in database (`tokens_used` field)
2. **Error Handling**: Graceful degradation if API fails
3. **Timeouts**: Set reasonable limits (60s for generation, 30s for chat)
4. **Rate Limiting**: Add simple request counter to avoid API overuse
5. **Logging**: Log all API calls with correlation IDs for debugging

### Future Scaling Path (Phase 3-4)
- Replace direct calls with LangChain Java library
- Add Redis caching for repeated queries
- Implement async processing with Spring `@Async` or message queues
- Add streaming responses with Server-Sent Events (SSE)

---

## Implementation Timeline

### Phase 1: Database Foundation (Day 1-2)

**Tasks:**
1. Add Flyway dependency to pom.xml for database migrations
2. Create initial migration (`V1__initial_schema.sql`) with 4 tables
3. Create JPA Entity classes with proper annotations:
   - `Project.java`
   - `DocumentationSession.java`
   - `DocumentationSection.java`
   - `ConversationMessage.java`
4. Create Repository interfaces extending JpaRepository
5. Test database setup - Run Spring Boot to auto-execute migrations

### Phase 2: Project CRUD Operations (Day 3-4)

**Tasks:**
6. Create DTOs for API contracts:
   - `CreateProjectRequest.java`
   - `UpdateProjectRequest.java`
   - `ProjectResponse.java`
7. Create ProjectService with business logic for CRUD operations
8. Create ProjectController with REST endpoints
9. Add validation using `@Valid`, `@NotNull`, `@Size` annotations
10. Create custom exceptions (ProjectNotFoundException, etc.)
11. Create GlobalExceptionHandler with `@ControllerAdvice`
12. Test with curl/Postman - Create and retrieve projects

### Phase 3: Claude API Integration (Day 5-7)

**Tasks:**
13. Add WebClient dependency to pom.xml (spring-boot-starter-webflux)
14. Update application.yml with Claude API configuration
15. Create ClaudeApiService with methods:
    - `sendMessage()` - Basic Claude API call
    - `generateDocumentation()` - Specialized for doc generation
    - `refineDocumentation()` - For conversation-based refinement
16. Add retry logic and error handling
17. Create test endpoint `POST /api/test/claude` to verify API integration
18. Test Claude responses with sample prompts

### Phase 4: Documentation Generation Core (Day 8-10)

**Tasks:**
19. Create GenerateDocsRequest DTO for generation parameters
20. Create DocumentationService with main logic:
    - Scan repository path for code files
    - Build context prompt for Claude
    - Parse Claude response into sections
    - Save to database with proper relationships
21. Create DocumentationController with endpoints
22. Add status tracking (PENDING, IN_PROGRESS, COMPLETED, FAILED)
23. Implement file scanning logic - Read project files and extract code context
24. Test end-to-end flow - Generate documentation for a sample project

### Phase 5: Status Polling & Chat Refinement (Day 11-14)

**Tasks:**
25. Add status endpoint `GET /api/docs/sessions/{sessionId}/status`
26. Create ChatMessageRequest/Response DTOs
27. Add chat endpoints to DocumentationController
28. Implement conversation logic:
    - Retrieve chat history from database
    - Include current documentation context
    - Send to Claude API
    - Update documentation sections if needed
    - Save conversation messages
29. Test conversation flow - Refine documentation through chat

---

## Spring Boot Concepts You'll Learn

### Week 1: Foundation

**1. Spring Boot Auto-Configuration**
- When you add dependencies, Spring Boot automatically configures them
- Example: Adding `spring-boot-starter-data-jpa` automatically sets up Hibernate
- You override defaults in `application.yml`

**2. Dependency Injection (@Autowired)**
- Spring manages object creation (called "beans")
- You declare what you need, Spring provides it
- Example: Controller needs Service, Service needs Repository - Spring wires them up

```java
@RestController
public class ProjectController {
    private final ProjectService projectService;  // Spring injects this

    public ProjectController(ProjectService projectService) {
        this.projectService = projectService;
    }
}
```

**3. JPA Entity Lifecycle**
- Entities have states: Transient, Managed, Detached, Removed
- `save()` makes entity Managed (tracked by Hibernate)
- Changes to Managed entities automatically sync to DB

**4. Transaction Management**
- `@Transactional` ensures operations are atomic
- If exception occurs, changes rollback
- Important for multi-step operations

### Week 2: Integration

**5. DTO Pattern**
- Never expose entities directly in APIs
- DTOs define the API contract
- Entities can change, DTOs stay stable

**6. Service Layer Pattern**
- Controllers handle HTTP (thin layer)
- Services handle business logic (thick layer)
- Repositories handle database (data access only)

**7. Exception Handling Strategy**
- Don't let exceptions leak to users
- Use `@ControllerAdvice` for global handling
- Return consistent error structure

---

## Technical Decisions

### Best Practices Choices:

- **Database Migrations**: Flyway (industry standard, simple)
- **HTTP Client**: WebClient (modern, reactive, future-proof)
- **Code Reduction**: Lombok annotations (@Data, @Builder, @NoArgsConstructor, @AllArgsConstructor)
- **Validation**: Bean Validation annotations from the start
- **Error Response Format**: Standardized JSON structure
  ```json
  {
    "timestamp": "2024-01-15T10:30:00",
    "status": 400,
    "error": "Bad Request",
    "message": "Project not found",
    "path": "/api/projects/999"
  }
  ```
- **Environment Variables**: Claude API key stored securely in `CLAUDE_API_KEY` env var
- **Transaction Management**: @Transactional on service methods that modify data

---

## Architecture Diagram

```
Frontend (Next.js)
      |
      | HTTP/REST
      v
+------------------+
| Spring Boot API  |
+------------------+
      |
      +-- ProjectController -----> ProjectService -------> ProjectRepository --> PostgreSQL
      |
      +-- DocController ---------> DocumentationService -> SessionRepository --> PostgreSQL
            |                           |                   SectionRepository
            |                           |
            +---------------------------+
                        |
                        v
                  ClaudeApiService
                        |
                        | HTTPS
                        v
                  Claude API (Anthropic)
```

### Data Flow for Documentation Generation

1. User clicks "Generate Docs" in frontend
2. Frontend calls `POST /api/projects/1/docs/generate`
3. `DocumentationController` receives request
4. `DocumentationService.generateDocumentation()` called:
   - Creates DocumentationSession (status: IN_PROGRESS)
   - Scans project repository path for code files
   - Builds context prompt with code samples
   - Calls `ClaudeApiService.generateDocumentation()`
   - Claude API returns structured documentation
   - Parses response into sections
   - Saves sections to database
   - Updates session status to COMPLETED
5. Returns session ID to frontend
6. Frontend polls `GET /api/docs/sessions/{id}/status`
7. When complete, frontend displays documentation sections

---

## Files to Create

### Database Migration
- `/backend/src/main/resources/db/migration/V1__initial_schema.sql`

### Entity Models
- `Project.java` - Maps to projects table
- `DocumentationSession.java` - Maps to documentation_sessions table
- `DocumentationSection.java` - Maps to documentation_sections table
- `ConversationMessage.java` - Maps to conversation_messages table

### Repositories
- `ProjectRepository.java` - Database access for projects
- `DocumentationSessionRepository.java`
- `DocumentationSectionRepository.java`
- `ConversationMessageRepository.java`

### DTOs
- `CreateProjectRequest.java` - Request body for creating projects
- `ProjectResponse.java` - API response for project data
- `GenerateDocsRequest.java` - Request body for generating docs
- `ChatMessageRequest.java` - Request body for chat

### Services
- `ProjectService.java` - Business logic for projects
- `ClaudeApiService.java` - Claude API integration
- `DocumentationService.java` - Main documentation generation logic

### Controllers
- `ProjectController.java` - REST endpoints for projects
- `DocumentationController.java` - REST endpoints for docs generation

### Configuration
- Add Flyway dependency for database migrations
- Add WebClient configuration for Claude API
- Update application.yml with Claude API settings

### Exception Handling
- `GlobalExceptionHandler.java` - Consistent error responses
- Custom exceptions (ProjectNotFoundException, etc.)

---

## Success Criteria

✅ Database tables created and verified in PostgreSQL
✅ Can create and retrieve projects via REST API
✅ Claude API integration working (can send/receive messages)
✅ Can trigger documentation generation for a project
✅ Documentation sections saved to database
✅ Can view generated documentation
✅ Can chat with agent to refine documentation
✅ Conversation history persisted

---

## Quick Start Commands

```bash
# 1. Add dependencies and rebuild
cd /Users/hongfeizhang/Developer/projects/agentKit/backend
mvn clean install

# 2. Start Spring Boot (auto-runs migrations)
mvn spring-boot:run

# 3. Test project creation
curl -X POST http://localhost:8080/api/projects \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Project",
    "repositoryPath": "/path/to/code",
    "programmingLanguage": "Java"
  }'

# 4. Set Claude API key environment variable
export CLAUDE_API_KEY=your_api_key_here

# 5. Test documentation generation
curl -X POST http://localhost:8080/api/projects/1/docs/generate \
  -H "Content-Type: application/json" \
  -d '{
    "promptContext": "Focus on REST API documentation"
  }'
```

---

## Next Steps After Phase 1

### Frontend Integration
Build the Next.js frontend to:
- Display project list
- Upload/register new projects
- Trigger documentation generation
- Show real-time status updates
- Display generated documentation sections
- Chat interface for refinement

### Phase 3-4 Migration Path
- Microservices architecture
- LangGraph orchestration
- Vector database integration
- Redis caching layer
- Advanced search and similarity matching
