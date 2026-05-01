---
name: nodejs-backend
description: Build production Node.js backends with NestJS, Fastify, or Express. Use for API design, project structure, async patterns, error handling, validation, security defaults, observability, and performance on Node 20+/22+ LTS.
source: self
date_added: 2026-04-30
---

# Node.js Backend

Build maintainable Node.js HTTP/event-driven services on the current LTS line. Optimize for type safety, predictable async behavior, and operability.

## When to Use

- New service, REST or GraphQL, in TypeScript on Node.js.
- Choosing between NestJS, Fastify, Hono, or Express.
- Adding validation, auth, rate limiting, observability, or graceful shutdown.
- Diagnosing event-loop latency, memory leaks, or unhandled rejections.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Runtime | Node.js 22 LTS (or 20 LTS); Bun/Deno for specific use cases |
| Language | TypeScript 5.x with `strict: true` |
| Framework | NestJS for structured apps; Fastify for performance-first; Hono for edge |
| Validation | Zod (or Valibot) — single source of truth for types and runtime validation |
| ORM | Prisma, Drizzle, or Kysely (typed SQL) |
| Auth | OIDC via `openid-client`; JWT with `jose`; `Passport` only for legacy strategies |
| Logging | `pino` (JSON, async) — never `console.log` in production |
| Observability | OpenTelemetry SDK + auto-instrumentations |
| Testing | Vitest or Node's built-in test runner; supertest for HTTP |
| Package mgr | pnpm or npm with lockfile committed |

## Core Principles

1. **TypeScript strict.** No `any`, no implicit any. DTOs validated at the edge with Zod schemas that derive types.
2. **One async style.** `async/await` everywhere. No mixed callbacks/promises in the same module.
3. **Never block the event loop.** CPU-heavy work goes to worker threads or a queue.
4. **Errors are values at the boundary.** Centralized error middleware maps domain errors -> HTTP problem+json (RFC 9457).
5. **Graceful shutdown.** Handle `SIGTERM`: stop accepting connections, drain in-flight, close DB/Redis, exit.
6. **Single config object.** Validate `process.env` once at startup with Zod; fail fast on missing config.
7. **Stateless processes.** Sessions/cache in Redis, not memory. Enables horizontal scaling.

## Anti-Patterns

- `try { await x() } catch (e) { console.log(e) }` swallowing errors.
- Synchronous `fs` calls or heavy `JSON.parse` on hot paths.
- Sharing mutable module-level state across requests.
- Custom `setTimeout`-based retry instead of a library (`p-retry`, broker-side retries).
- Running migrations from the app at boot in multi-replica deployments.
- `npm install` in Docker `CMD`; missing `npm ci --omit=dev` in build.

## Project Structure (NestJS-style, framework-agnostic)

```
src/
  main.ts                  // bootstrap, OTel, config validation
  modules/
    orders/
      orders.controller.ts // HTTP layer, DTOs, Zod
      orders.service.ts    // use cases, transactions
      orders.repo.ts       // persistence adapter
      orders.schema.ts     // Zod schemas
  shared/
    config/                // env validation
    errors/                // domain errors + http mapper
    observability/         // logger, tracer, metrics
```

## Quality Gates

- `tsc --noEmit` and ESLint pass in CI.
- All endpoints validate input with a schema; output types are derived from schemas.
- `unhandledRejection` and `uncaughtException` handlers exit the process (let orchestrator restart).
- Health (`/health`) and readiness (`/ready`) endpoints exist; readiness checks downstream deps.
- Container runs as non-root with a pinned base image digest.
- Load test confirms event-loop lag stays below threshold (e.g., p99 < 50ms).

## Security Defaults

- Helmet/secure headers, CORS allow-list, body size limits, rate limiting at edge.
- JWT verification with audience + issuer checks; never `alg: none`.
- Secrets from env or vault; never committed.
- Dependency audit (`npm audit`, Renovate/Dependabot) and SBOM in pipeline.

## References

- Node.js docs: https://nodejs.org/en/docs
- NestJS: https://docs.nestjs.com/
- Fastify: https://fastify.dev/docs/latest/
- OpenTelemetry Node: https://opentelemetry.io/docs/languages/js/
- OWASP API Security Top 10
