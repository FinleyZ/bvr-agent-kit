# BVR Agent Kit

**AI-Powered Template Toolkit for Accelerated Development**

A versatile AI-powered platform that can be adopted for any software project to accelerate development through intelligent automation and documentation generation.

## Vision

BVR Agent Kit is a template-first approach to software development, providing AI-driven automation for common development tasks. Build your MVP quickly, then expand incrementally with custom agent workflows tailored to your project's needs.

## Phase 1 MVP - Documentation Agent

The first feature focuses on intelligent documentation generation:
- **Initial Generation**: Analyze your codebase and create comprehensive documentation automatically
- **Conversational Updates**: Chat with the agent to refine and expand documentation
- **Context-Aware**: Understands project type and adapts documentation style accordingly

Documentation includes:
- Architecture overview
- Setup instructions
- Code structure explanation
- API documentation
- Development guidelines

## Tech Stack

**Backend:**
- Java Spring Boot (REST API)
- PostgreSQL (Database)
- Spring Data JPA (Database access)

**Frontend:**
- Next.js 14 (React framework with App Router)
- TypeScript
- Tailwind CSS

**AI/ML:**
- Claude API (Code explanation and analysis)
- LangChain/LangGraph (Future: RAG implementation)

## Project Structure

```
agentKit/
├── backend/          # Spring Boot REST API
│   ├── src/main/java/com/bvrlab/backend/
│   │   ├── controller/    # REST endpoints
│   │   ├── service/       # Business logic
│   │   ├── repository/    # Database access
│   │   ├── model/         # Database entities
│   │   ├── config/        # Configuration
│   │   └── dto/           # Data transfer objects
│   └── pom.xml
├── frontend/         # Next.js application
│   ├── app/          # App router pages
│   └── package.json
├── docker/           # Docker configurations
└── docs/             # Architecture documentation
```

## Getting Started

### Prerequisites
- Java 17 or higher
- Node.js 18 or higher
- Docker and Docker Compose

### Quick Start

**1. Start PostgreSQL**
```bash
cd docker
docker-compose up -d
```

**2. Start Backend**
```bash
cd backend
./mvnw spring-boot:run
# Backend runs on http://localhost:8080
```

**3. Start Frontend**
```bash
cd frontend
npm install
npm run dev
# Frontend runs on http://localhost:3000
```

### Verify Everything Works

1. **Check Backend Health**: http://localhost:8080/api/health
   - Should return: `{"status":"OK","message":"BVR Agent Kit API is running"}`

2. **Test Database Connection**: http://localhost:8080/api/db/test
   - Should return connection details for `bvr_agent_kit` database

3. **View Frontend**: http://localhost:3000
   - Should display the BVR Agent Kit home page

## Development Roadmap

### Phase 1-2: MVP (Current)
- Monolithic Spring Boot backend + Next.js frontend
- Direct Claude API integration
- PostgreSQL for all data storage
- Basic CRUD operations for code explanations, bugs, and knowledge entries
- Documentation generation agent (first feature)

### Phase 3-4: Advanced (Future)
- Microservices architecture (Auth, Core API, AI Agent services)
- LangGraph orchestration for complex AI workflows
- Vector database integration (pgvector or dedicated solution)
- Redis caching layer
- Advanced search and similarity matching
- Project-specific agents tailored to each project's context
- Conversational knowledge base refinement
- Bug fix recording with context and solutions
- Bug-to-knowledge transformation for reusable insights
- Custom agent workflows

## Development Approach

- Start with bare minimum setup
- Build features incrementally
- Learn Spring Boot through practical implementation
- Prioritize working features over perfection

## License

TBD
