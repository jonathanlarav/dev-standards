---
description: Development principles for AI-agent-friendly, human-readable code. Use when starting a new feature, reviewing code structure, or deciding how to organize logic. Covers: explicit over implicit, self-documenting structure, type conventions, modular files, consistent patterns, ADRs, test-as-documentation, and schema-as-source-of-truth.
---

# Development Principles for AI-Agent Friendly Code

## Why These Principles Matter

AI coding agents work by:
1. Reading code and documentation to build context
2. Reasoning about structure and patterns
3. Generating modifications based on understood patterns

Code that is explicit, consistent, and well-organized enables AI to:
- Understand intent quickly with limited context windows
- Avoid introducing bugs from misunderstanding hidden behavior
- Generate code that matches existing patterns
- Make targeted changes without unintended side effects

**The same principles that make code AI-friendly also make it human-friendly.** Clear structure, explicit behavior, and consistent patterns help everyone.

---

## 1. Explicit Over Implicit

**Avoid magic, hidden behavior, or implicit conventions. Everything should be visible and traceable.**

### Why It Matters for AI
Hidden behavior leads to incomplete understanding and bugs. When behavior is implicit, an AI might miss important constraints, generate code that breaks implicit contracts, or undo intentional design decisions it can't see.

### How to Apply It

**Use typed constants instead of magic strings:**
```typescript
// Bad
status = "active"

// Good
status = SurveyStatus.ACTIVE  // where SurveyStatus is a typed enum
```

**Explicit type definitions for all data structures:**
- Every function parameter and return type is typed
- No `any` except where absolutely necessary
- Union types for known variants

**Dependency injection over global state:**
- Services receive dependencies as constructor parameters
- No hidden singletons or global variables
- Makes testing easier and dependencies visible

**Configuration over convention:**
- Don't rely on naming conventions for behavior
- Defaults should be visible in config, not assumed

---

## 2. Self-Documenting Code Structure

**File and folder organization should reveal intent before reading the code.**

### Why It Matters for AI
AI agents use file paths and names to understand context before reading code. When asked to "modify the user authentication logic," the AI should be able to find it based on structure alone.

### How to Apply It

**Domain-driven directory structure:**
```
src/
├── domains/                    # Business logic by domain
│   ├── users/
│   │   ├── users.service.ts    # Business logic
│   │   ├── users.queries.ts    # DB queries
│   │   ├── users.routes.ts     # HTTP endpoints
│   │   ├── users.schemas.ts    # Zod validation
│   │   ├── users.types.ts      # TypeScript types
│   │   └── users.test.ts       # Tests
│   └── [other-domains]/
├── infrastructure/             # Technical concerns (db, cache, queue)
├── shared/                     # Cross-cutting utilities
│   ├── middleware/
│   ├── errors/
│   └── utils/
└── server.ts
```

**Predictable file naming (always):**
- `*.routes.ts` — HTTP route handlers
- `*.service.ts` — Business logic
- `*.queries.ts` — Database queries
- `*.schemas.ts` — Zod validation schemas
- `*.types.ts` — TypeScript types
- `*.test.ts` — Tests (co-located next to source)
- `*.utils.ts` — Utility functions

---

## 3. Comprehensive Type Definitions

**Strong typing for all data structures. Types serve as documentation.**

### Why It Matters for AI
Types serve as documentation and constraints. AI can read types to understand what data shapes are valid, what states are possible, and what a function accepts/returns. Without types, AI must infer from usage, which is error-prone.

### How to Apply It

**Every API request/response has a type:**
```typescript
interface CreateUserRequest {
  email: string;
  firstName: string;
  role: UserRole;
}

interface CreateUserResponse {
  data: User;
}
```

**Use discriminated unions for variants:**
```typescript
type ApiEvent =
  | { type: 'USER_CREATED'; user: User }
  | { type: 'USER_DELETED'; userId: string }
  | { type: 'ERROR'; error: AppError };

// TypeScript narrows the type in each case branch
switch (event.type) {
  case 'USER_CREATED': // event.user is available here
  case 'USER_DELETED': // event.userId is available here
}
```

**Separate types file per domain:**
- `src/domains/users/users.types.ts`
- `src/domains/surveys/surveys.types.ts`
- Keeps types organized and discoverable

**Zod as single source of truth:**
```typescript
const CreateUserSchema = z.object({
  email: z.string().email(),
  role: z.enum(['admin', 'user']),
});

type CreateUserInput = z.infer<typeof CreateUserSchema>;
// One definition drives both runtime validation and compile-time types
```

---

## 4. Modular, Single-Purpose Files

**Each file does one thing. Files are typically under 200 lines.**

### Why It Matters for AI
AI context windows are limited. When a file is small and focused, AI can read the entire file and understand it completely without missing important context due to truncation.

### How to Apply It

**One service per file:**
- `user.service.ts` contains `UserService`
- `email.service.ts` contains `EmailService`

**Separate validation, transformation, and persistence:**
- Validation logic → its own module (schemas)
- Data transformation → its own module (utils)
- Database operations → their own module (queries)
- Business logic → service orchestrates these

**Extract complex logic into named functions:**
```typescript
// Even within a file, break complex operations into named functions
async function calculateUserScore(answers: Answer[]): Promise<number> { ... }
async function applyFatigueProtection(users: User[]): Promise<User[]> { ... }

// Service method composes them
async function processResponses(surveyId: string) {
  const answers = await getAnswers(surveyId);
  const scores = await calculateUserScore(answers);
  const eligible = await applyFatigueProtection(users);
  // ...
}
```

---

## 5. Consistent Patterns

**Same approach to similar problems throughout the codebase.**

### Why It Matters for AI
Pattern recognition allows AI to predict structure. When adding a new feature, AI can follow established patterns. Inconsistency causes confusion about which approach to use and generates code that doesn't match surroundings.

### How to Apply It

**All services follow the same interface:**
```typescript
class EntityService {
  create(data: CreateInput): Promise<Entity>
  update(id: string, data: UpdateInput): Promise<Entity>
  delete(id: string): Promise<void>
  getById(id: string): Promise<Entity | null>
  list(filters: FilterInput): Promise<PaginatedResult<Entity>>
}
```

**All API endpoints follow the same structure:**
- Same error response format everywhere
- Same pagination format everywhere
- Same auth/authorization checks everywhere
- Same validation approach everywhere

**Error handling follows the same pattern:**
```typescript
// Custom error classes
class NotFoundError extends AppError {
  constructor(resource: string, id: string) {
    super('NOT_FOUND', `${resource} with id ${id} not found`, 404);
  }
}

// Consistent error response
{ error: { code: string, message: string, details?: [...] } }
```

**Components use the same state management approach:**
- Same patterns for loading states
- Same patterns for error states
- Same patterns for form handling

---

## 6. Architecture Decision Records (ADRs)

**Document why decisions were made, not just what was decided.**

### Why It Matters for AI
Without context on *why* a decision was made, AI might undo intentional decisions while "improving" code, or suggest alternatives that were already considered and rejected.

### ADR Template

Store in `docs/decisions/`:

```markdown
# ADR-XXX: Title

## Status
Proposed | Accepted | Deprecated | Superseded by ADR-YYY

## Context
What is the issue motivating this decision?

## Decision
What are we proposing or have agreed to implement?

## Alternatives Considered
What other options were evaluated? Why were they not chosen?

## Consequences
What becomes easier or more difficult because of this change?
```

---

## 7. Tests as Documentation

**Tests describe expected behavior in readable format.**

### Why It Matters for AI
Tests show AI what the code should do (expected behavior), what inputs are valid, what outputs are expected, and edge cases that might not be obvious from reading the implementation.

### How to Apply It

**Descriptive test names that explain behavior:**
```typescript
describe('UserService', () => {
  describe('create', () => {
    it('creates a user with the correct role')
    it('sends an invitation email on creation')
    it('throws ConflictError when email already exists')
    it('defaults status to "invited"')
  });
});
```

**Arrange/Act/Assert structure:**
```typescript
it('returns null when user does not exist', async () => {
  // Arrange
  const nonExistentId = 'fake-uuid';

  // Act
  const result = await userService.getById(nonExistentId);

  // Assert
  expect(result).toBeNull();
});
```

**Coverage requirements:**
- All service methods must have tests
- All API routes must have integration tests
- All error handling paths must be tested
- Complex business logic needs thorough coverage

**Test files location:** Co-located next to source files (`users.test.ts` beside `users.service.ts`).

---

## 8. Schema Files as Source of Truth

**Explicit schema definitions for database and API serve as the authoritative reference.**

### Why It Matters for AI
AI can read schemas to understand data shape without reading all implementation. Schemas are typically more concise and complete than scattered code.

### How to Apply It

**Database migrations are explicit:**
- SQL migration files or Drizzle schema definitions
- No implicit column additions or changes
- Clear history of schema evolution

**Zod schemas for runtime validation:**
- Single source of truth for validation AND TypeScript types
- Type is inferred from schema — never define both manually

**Run `db:generate` after schema changes, then `db:migrate`.**

---

## 9. README Files Per Domain Directory

**README.md in major directories explains purpose, structure, and entry points.**

### Template

```markdown
# [Domain Name] Domain

Brief description of what this domain handles.

## Key Concepts
- **ConceptA**: What it is
- **ConceptB**: What it is

## Directory Structure
- `*.service.ts` — Business logic
- `*.queries.ts` — Database access
- `*.routes.ts` — HTTP endpoints

## Key Files
- `[domain].types.ts` — All TypeScript interfaces
- `[domain].service.ts` — Main CRUD operations

## Dependencies
- Depends on: [other domains]
- Used by: [consumers]
```

---

## 10. Meaningful Commit Messages

**Track what changed and why.**

```
feat: add user invitation flow with email notification

Added UserInvitationService that generates a token, stores it,
and queues an invitation email. Invitation links expire after 7 days.

Closes #42
```

- First line: concise summary (≤50 chars, imperative mood)
- Body: explanation of *why*, not just *what*
- Reference issues when applicable

---

## Summary

These principles create a codebase that is:
- **Discoverable** — Structure reveals intent
- **Understandable** — Explicit behavior, comprehensive types
- **Predictable** — Consistent patterns throughout
- **Maintainable** — Single-purpose modules, documented decisions
- **Testable** — Modular design, explicit dependencies
- **AI-friendly** — Small files, explicit code, predictable locations
