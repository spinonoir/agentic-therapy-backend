# Agentic Backend for Therapeutic Self-Discovery

A comprehensive agentic backend system built with LangGraph + FastAPI for therapeutic self-discovery, featuring full version control of agent insights and biographical data.

## Project Vision

Build a sophisticated therapeutic AI system that provides:
- **Two-phase conversation flow**: Fast acknowledgment → Deep analysis
- **Comprehensive agent ecosystem**: CBT, DBT, Attachment, Emotion Regulation specialists
- **Full version control**: Track how agent insights evolve over time
- **Safety-first approach**: Crisis detection, harm reduction, grounding techniques
- **Auto-detected KPIs**: Measure therapeutic progress during natural conversation

## Architecture Overview

### Technology Stack
- **Backend**: Python 3.11+, FastAPI + Uvicorn
- **Agent Orchestration**: LangGraph (state machine + DAG execution)
- **Database**: PostgreSQL with pgvector for embeddings
- **Cache/Sessions**: Redis
- **LLM Providers**: Anthropic Claude (primary), OpenAI GPT, Google Gemini
- **Observability**: LangSmith + structured logging
- **Deployment**: Docker + Alembic migrations
- **Dependency Management**: uv

### Conversation Phases
1. **Loading Phase** (Fast Models - Claude 3.5 Haiku)
   - Active listening and reflection
   - Minimal analysis, multi-turn by design
   - Configurable switching thresholds

2. **Deep Phase** (Smart Models - Claude 3.5 Sonnet/Opus)
   - Comprehensive analysis and synthesis
   - Specialist agent orchestration
   - KPI auto-detection and micro-plan generation

## Quick Start

### Prerequisites
- Docker & Docker Compose
- Python 3.11+ with [uv](https://github.com/astral-sh/uv) package manager
- PostgreSQL 15+ with pgvector extension
- Redis 7+

### Environment Setup

1. **Clone and enter the repository**
```bash
git clone <repository-url>
cd agentic-therapy-backend
```

2. **Install uv** (if not already installed)
```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

3. **Create environment file**
```bash
cp .env.example .env
# Edit .env with your configuration (see Configuration section below)
```

4. **Start with Docker Compose**
```bash
# Start all services (PostgreSQL, Redis, API)
docker-compose up -d

# View logs
docker-compose logs -f api
```

5. **Alternative: Local development setup**
```bash
# Install dependencies with uv
uv sync

# Run database migrations
uv run alembic upgrade head

# Start the development server
uv run uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### Verify Installation
```bash
# Check API health
curl http://localhost:8000/health

# Create a test session
curl -X POST http://localhost:8000/sessions \
  -H "Content-Type: application/json" \
  -d '{"user_id": "test-user"}'
```

## Configuration

### Core Environment Variables

```bash
# Database
DATABASE_URL=postgresql://user:password@localhost:5432/therapy_db
REDIS_URL=redis://localhost:6379/0

# LLM Configuration
ANTHROPIC_API_KEY=your_anthropic_key
OPENAI_API_KEY=your_openai_key
GOOGLE_API_KEY=your_google_key

# Model Tiers
FAST_TIER_MODEL=claude-3-5-haiku
SMART_TIER_MODEL=claude-3-5-sonnet
ANALYSIS_TIER_MODEL=claude-3-5-opus

# Debug and Development
AGENT_COMPARE_MODE=false              # Enable multi-model comparison
SUMMARY_DEBUG=false                   # Generate debug summaries
DEFAULT_LOADING_TURNS=5               # Turns before deep phase
KEYWORD_TRIGGERS="analyze,help,stuck" # Deep phase triggers

# Safety Configuration
CRISIS_RESOURCES_REGION=LA            # Default crisis resources region
CRISIS_HOTLINE=988                    # Crisis hotline number
ENABLE_GROUNDING_FLOW=true            # Offer grounding techniques
```

### Development vs Production
```bash
# Development
ENVIRONMENT=development
LOG_LEVEL=DEBUG
ENABLE_CORS=true

# Production
ENVIRONMENT=production
LOG_LEVEL=INFO
ENABLE_CORS=false
```

## Docker Configuration

### Multi-Container Setup
The project uses Docker Compose for orchestrating multiple services:

```yaml
# docker-compose.yml structure
services:
  api:          # FastAPI application
  postgres:     # PostgreSQL with pgvector
  redis:        # Session cache
  alembic:      # Database migrations
```

### Container Management
```bash
# Start all services
docker-compose up -d

# Rebuild API container after code changes
docker-compose build api
docker-compose up -d api

# Run migrations in container
docker-compose exec api uv run alembic upgrade head

# Access container shell
docker-compose exec api bash

# View service logs
docker-compose logs -f api
docker-compose logs postgres
```

### Development with Docker
```bash
# Mount source code for hot reload
docker-compose -f docker-compose.dev.yml up

# Install new dependencies (rebuilds container)
# 1. Add to pyproject.toml
# 2. Rebuild container
docker-compose build api
```

## Development Workflow

### Dependency Management with uv
```bash
# Add production dependency
uv add fastapi langchain-anthropic

# Add development dependency
uv add --group dev pytest black isort

# Install all dependencies
uv sync

# Update dependencies
uv update

# Lock dependencies
uv lock
```

### Database Migrations
```bash
# Create new migration
uv run alembic revision --autogenerate -m "Add agent summaries table"

# Run migrations
uv run alembic upgrade head

# Rollback migration
uv run alembic downgrade -1
```

### Running Tests
```bash
# Run all tests
uv run pytest

# Run with coverage
uv run pytest --cov=app tests/

# Run specific test file
uv run pytest tests/test_agents.py

# In Docker
docker-compose exec api uv run pytest
```

## API Documentation

### Core Endpoints

#### Session Management
```http
POST /sessions                    # Create new session
POST /sessions/{id}/messages     # Send message, trigger agents
GET /sessions/{id}/state         # Current session state
GET /sessions/{id}/summary       # Session summaries
```

#### Profile & Biography
```http
GET /profile                     # Current biographical snapshot
GET /profile/versions           # Biography change history
PATCH /profile                  # Update biographical information
```

#### KPI Tracking
```http
GET /kpis                       # Available KPIs for user
POST /kpis/events              # Manual KPI entry
GET /kpis/trends               # KPI analytics over time
```

### Development Endpoints
```http
GET /debug/agents              # Agent execution history
GET /debug/compare/{agent}     # Multi-model comparison results
GET /debug/env                 # Environment configuration status
```

### Interactive API Documentation
- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

## Testing

### Test Structure
```
tests/
├── unit/           # Unit tests for individual components
├── integration/    # Integration tests for agent workflows
├── e2e/           # End-to-end API tests
└── fixtures/      # Test data and fixtures
```

### Test Categories
```bash
# Unit tests (fast)
uv run pytest tests/unit/ -v

# Integration tests (medium)
uv run pytest tests/integration/ -v

# End-to-end tests (slow)
uv run pytest tests/e2e/ -v

# Test specific agent
uv run pytest tests/unit/agents/test_cbt_coach.py
```

## Implementation Phases

### Phase 1: Foundation (Months 1-3) Current Focus
- Core conversation flow with phase switching
- Basic agent set (Driver, Safety, CBT, Emotion, Summarizer, Profile)
- Complete database schema with version control design
- Docker containerization and CI/CD setup
- Environment setup and project structure

### Phase 2: Agent Expansion (Months 4-6)
- Additional specialist agents (Attachment, DBT, ACT, etc.)
- Agent summary version control implementation
- Parallel execution for independent agents
- Enhanced KPI auto-detection

### Phase 3: Advanced Features (Months 7+)
- Multi-model comparison framework
- Full parallel orchestration with DAG execution
- Advanced analytics and agent evolution tracking
- Multi-user safety systems

## Safety & Ethics

### Crisis Detection
- Automatic detection of crisis indicators
- Immediate provision of region-specific resources
- Grounding technique recommendations
- Conversation flow interruption when necessary

### Harm Reduction Approach
- Non-moralizing stance on substance use
- Function-focused analysis of behaviors
- Clear escalation protocols for acute risk
- Privacy-first data handling

## Development Resources

### Key Dependencies
- **LangGraph**: Agent orchestration and state management
- **LangChain**: LLM provider integrations
- **FastAPI**: High-performance web framework
- **SQLAlchemy**: Database ORM with async support
- **Alembic**: Database migration management
- **Pydantic**: Data validation and serialization

### Architecture Patterns
- **State Machine**: Conversation phase management
- **Repository Pattern**: Data access abstraction
- **Dependency Injection**: Service composition
- **Event Sourcing**: Version control implementation

## Contributing

### Development Setup
1. Fork the repository
2. Create feature branch: `git checkout -b feature/amazing-feature`
3. Follow the development workflow above
4. Ensure tests pass: `uv run pytest`
5. Submit pull request

### Code Standards
- **Formatting**: Black + isort (run `uv run black . && uv run isort .`)
- **Type Hints**: Full type annotation required
- **Testing**: Minimum 80% coverage for new code
- **Documentation**: Docstrings for all public methods

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

- **Issues**: GitHub Issues for bug reports and feature requests
- **Documentation**: Full API documentation at `/docs`
- **Development**: See `DEVELOPMENT.md` for detailed development guide

---

**Built for therapeutic AI and human wellbeing**
