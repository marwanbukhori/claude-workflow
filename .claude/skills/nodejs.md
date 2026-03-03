---
paths:
  - "src/**/*.ts"
  - "src/**/*.js"
  - "backend/**/*.ts"
  - "api/**/*.ts"
  - "package.json"
---
# Skill: Node.js / TypeScript (Backend)

## When This Applies
Node.js backend services, Express/Fastify APIs, TypeScript server code.

## Core Patterns
- TypeScript strict mode (`"strict": true` in tsconfig)
- Async/await over callbacks or raw promises
- Structured error handling: custom error classes with HTTP status codes
- Dependency injection for testability
- Environment config via validated schema (zod, joi) — not raw process.env
- Structured logging (pino, winston) with request IDs
- Graceful shutdown handling (SIGTERM, SIGINT)

## Anti-Patterns
- Unhandled promise rejections (always .catch or try/catch)
- Throwing strings instead of Error objects
- `any` type (defeats TypeScript's purpose)
- Sync file I/O in request handlers
- Missing request validation at API boundary
- Console.log in production (use structured logger)

## Gotchas
- Node.js event loop: CPU-heavy sync code blocks everything
- `JSON.parse` throws on invalid input — always wrap in try/catch
- Date handling: use date-fns or dayjs, not native Date for business logic
- Memory leaks: event listeners not cleaned up, closures holding references
- `Buffer.from(string)` defaults to UTF-8, not binary

## Testing Patterns
- Jest or Vitest for unit tests
- Supertest for HTTP endpoint tests
- Testcontainers for database integration tests
- Mock external services at HTTP level (nock, msw), not at import level

## Security Considerations
- Validate all input with schema validation
- Parameterized queries — never string interpolation for SQL
- Rate limiting on public endpoints (express-rate-limit)
- Helmet.js for security headers
- Keep dependencies updated (npm audit, renovate/dependabot)

## Reference Commands
- `npx tsc --noEmit` — type check
- `npm test -- --coverage` — tests with coverage
- `node --inspect src/index.ts` — debug mode
- `npm audit --production` — security audit
