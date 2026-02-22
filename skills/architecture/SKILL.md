---
description: Code architecture standards for TypeScript monorepo projects — domain-driven structure, file naming conventions, service patterns, API design, testing stack, and caching strategy. Use when scaffolding a new project, adding a new domain, designing API endpoints, or deciding how to organize code.
---

# Code Architecture Standards

## Monorepo Structure

```
project/
├── apps/
│   ├── web/              # Next.js frontend (App Router)
│   ├── api/              # Fastify backend API
│   └── [other-apps]/     # Additional services as needed
├── packages/
│   ├── shared/           # Shared types, constants, utils
│   ├── db/               # Drizzle schema, migrations, queries
│   └── config/           # Shared configs (eslint, tsconfig)
├── docker/
│   └── docker-compose.yml
├── docs/                 # Requirements & specifications
├── turbo.json
├── pnpm-workspace.yaml
└── CLAUDE.md
```

### Monorepo Tooling

| Tool | Purpose |
|------|---------|
| **Turborepo** | Build orchestration, caching, task running |
| **pnpm** | Package management, workspace support |

---

## Tech Stack Defaults

| Layer | Technology |
|-------|------------|
| Language | TypeScript 5.x |
| Runtime | Node.js 20.x LTS |
| Frontend | Next.js (App Router) |
| Backend API | Fastify |
| Database | PostgreSQL 15 |
| Query Layer | Drizzle (type-safe SQL — NOT an ORM with magic) |
| Caching | Redis (ioredis) |
| Job Queue | BullMQ |
| Auth (Frontend) | NextAuth.js (Auth.js) |
| Auth (API) | Custom JWT (jose) |
| Validation | Zod |
| UI | Shadcn/ui + Tailwind CSS |
| Icons | Lucide React |
| HTTP Client | fetch / ky |
| Date Handling | date-fns |

### Testing Stack

| Layer | Tools |
|-------|-------|
| Unit Tests | Vitest |
| API Tests | Supertest |
| Component Tests | React Testing Library |
| E2E Tests | Playwright |
| Test Database | Testcontainers |

---

## API Directory Structure

```
apps/api/
└── src/
    ├── domains/
    │   ├── auth/
    │   │   ├── auth.routes.ts
    │   │   ├── auth.service.ts
    │   │   ├── auth.schemas.ts
    │   │   └── auth.types.ts
    │   ├── users/
    │   │   ├── users.routes.ts
    │   │   ├── users.service.ts
    │   │   ├── users.queries.ts
    │   │   ├── users.schemas.ts
    │   │   └── users.types.ts
    │   └── [domain]/         # Same pattern per domain
    ├── infrastructure/
    │   ├── database/
    │   ├── cache/
    │   ├── queue/
    │   └── email/
    ├── shared/
    │   ├── middleware/
    │   ├── errors/
    │   └── utils/
    ├── plugins/              # Fastify plugins
    └── server.ts
```

## Frontend Directory Structure

```
apps/web/
├── app/                      # Next.js App Router
│   ├── (auth)/               # Auth routes (login, OAuth)
│   ├── (dashboard)/          # Authenticated routes
│   │   ├── [feature]/
│   │   │   ├── page.tsx
│   │   │   └── [id]/
│   │   │       └── page.tsx
│   └── layout.tsx
├── components/
│   ├── ui/                   # Shadcn components
│   └── [feature]/            # Feature-specific components
└── lib/
    ├── api-client.ts
    └── auth.ts
```

## Database Package Structure

```
packages/db/
└── src/
    ├── schema/               # Drizzle schema definitions
    │   ├── [entity].ts
    │   └── index.ts
    ├── migrations/           # SQL migration files
    ├── queries/              # Reusable query functions
    │   └── [entity].queries.ts
    ├── client.ts             # Database client setup
    └── index.ts
```

---

## File Naming Conventions

```
*.routes.ts      # API route handlers (Fastify)
*.service.ts     # Business logic
*.queries.ts     # Database queries (Drizzle)
*.schemas.ts     # Zod validation schemas
*.types.ts       # TypeScript types
*.test.ts        # Tests (co-located next to source file)
*.utils.ts       # Utility functions
```

**Keep all files under 200 lines, single purpose.** This is critical for AI context windows and human comprehension alike.

---

## Service Layer Pattern

All services follow the same interface:

```typescript
class EntityService {
  constructor(private db: Database, private cache: Cache) {}

  async create(data: CreateEntityInput): Promise<Entity>
  async update(id: string, data: UpdateEntityInput): Promise<Entity>
  async delete(id: string): Promise<void>
  async getById(id: string): Promise<Entity | null>
  async list(filters: EntityFilters): Promise<PaginatedResult<Entity>>
}
```

- Services receive dependencies as constructor parameters (dependency injection)
- No hidden singletons or global state
- Business logic lives exclusively in the service layer
- Routes are thin — they validate, call service, return response

---

## API Design

### URL Structure

```
/api/v1/{resource}
/api/v1/{resource}/{id}
/api/v1/{resource}/{id}/{sub-resource}
```

### Standard Response Formats

**Success:**
```json
{
  "data": { ... },
  "meta": {
    "page": 1,
    "pageSize": 20,
    "total": 100
  }
}
```

**Error:**
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid input",
    "details": [
      { "field": "email", "message": "Invalid email format" }
    ]
  }
}
```

### Common Error Codes

```
VALIDATION_ERROR     # Zod / input validation failed
NOT_FOUND            # Resource does not exist
UNAUTHORIZED         # Not authenticated
FORBIDDEN            # Authenticated but lacks permission
CONFLICT             # Resource already exists
INTERNAL_ERROR       # Unexpected server error
```

### Authentication Endpoints (standard set)

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/v1/auth/login` | Login with email/password |
| POST | `/api/v1/auth/logout` | Logout, invalidate session |
| POST | `/api/v1/auth/refresh` | Refresh access token |
| GET | `/api/v1/auth/me` | Get current user |
| POST | `/api/v1/auth/password/reset-request` | Request password reset |
| POST | `/api/v1/auth/password/reset` | Reset with token |

### JWT Defaults

- Access token: 15 min
- Refresh token: 7 days
- Session idle timeout: 1 hour
- Account lockout: 3 failed attempts

---

## Validation Pattern

Use Zod as the single source of truth for both runtime validation AND TypeScript types:

```typescript
// schemas.ts
export const CreateUserSchema = z.object({
  email: z.string().email(),
  firstName: z.string().min(1).max(100),
  role: z.enum(['admin', 'user']),
});

export type CreateUserInput = z.infer<typeof CreateUserSchema>;

// routes.ts — Fastify integration
fastify.post('/users', {
  schema: { body: zodToJsonSchema(CreateUserSchema) }
}, async (request, reply) => {
  const input = CreateUserSchema.parse(request.body);
  const user = await userService.create(input);
  return { data: user };
});
```

---

## Type System Conventions

- No `any` types except where absolutely necessary
- Discriminated unions for variants:

```typescript
type Question = ProductivityQuestion | GenericQuestion;

interface ProductivityQuestion {
  type: 'productivity';
  scaleType: ScaleType;
  weight: number;
}

interface GenericQuestion {
  type: 'generic';
  questionType: QuestionType;
  isRequired: boolean;
}
```

- Typed enums/constants instead of magic strings:

```typescript
// Bad
status = "active"

// Good
export const SurveyStatus = {
  ACTIVE: 'active',
  DRAFT: 'draft',
  CLOSED: 'closed',
} as const;
export type SurveyStatus = typeof SurveyStatus[keyof typeof SurveyStatus];
```

---

## Caching Strategy (Redis)

| Use Case | Key Pattern | TTL |
|----------|-------------|-----|
| Dashboard aggregations | `cache:org:{orgId}:dashboard` | 5 min |
| Resource results | `cache:{resource}:{id}:results` | 5 min |
| User session | `session:{sessionId}` | 7 days |
| Rate limiting | `ratelimit:{ip}:{endpoint}` | 1 min |
| Token blacklist | `blacklist:token:{tokenId}` | 7 days |

Cache invalidation: invalidate on write operations for the relevant resource.

---

## Background Jobs (BullMQ)

```typescript
// Standard job queues
const emailQueue = new Queue('email');
const notificationsQueue = new Queue('notifications');
const reportsQueue = new Queue('reports');
const maintenanceQueue = new Queue('maintenance');

// Job pattern
await emailQueue.add('send-invitation', {
  userId: 'xxx',
}, {
  attempts: 3,
  backoff: { type: 'exponential', delay: 1000 }
});
```

---

## Architecture Decision Records (ADRs)

Store in `docs/decisions/`:

```markdown
# ADR-XXX: Title

## Status
Proposed | Accepted | Deprecated | Superseded by ADR-YYY

## Context
What problem is this solving?

## Decision
What are we doing?

## Alternatives Considered
What else was evaluated? Why not chosen?

## Consequences
What becomes easier or harder?
```

---

## Local Development

### Docker Compose (minimal)

```yaml
services:
  postgres:
    image: postgres:15-alpine
    environment:
      POSTGRES_USER: app
      POSTGRES_PASSWORD: app_dev
      POSTGRES_DB: app_dev
    ports:
      - "5432:5432"

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
```

### Standard Commands

```bash
pnpm dev                  # Start all apps
pnpm dev --filter=web     # Start specific app
pnpm dev --filter=api
pnpm test                 # All tests
pnpm test --filter=api    # Specific package
pnpm db:generate          # Generate migrations from schema
pnpm db:migrate           # Apply migrations
pnpm db:studio            # Open Drizzle Studio
```

### Environment Files

```
.env.local           # Local overrides (gitignored)
.env.development     # Development defaults
.env.test            # Test environment
.env.production      # Production template
```

---

## AI Agent Code Organization

| Practice | Benefit |
|----------|---------|
| One file per concept | AI can read entire context without truncation |
| Max 200 lines per file | Fits in AI context window |
| Explicit imports | AI can trace dependencies |
| Consistent naming | AI can predict file locations |
| Types in separate files | Clear data contracts |
| README.md per domain dir | AI understands purpose before reading code |
