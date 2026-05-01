---
name: python-backend
description: Build production Python backends with FastAPI, Django, or Flask. Use for API design, async patterns, Pydantic validation, ORM choice, packaging, observability, and performance on Python 3.12+/3.13.
source: self
date_added: 2026-04-30
---

# Python Backend

Build typed, observable Python services on the current supported line. Optimize for clarity, validated boundaries, and predictable concurrency.

## When to Use

- New REST/GraphQL service in Python.
- Choosing between FastAPI, Django/DRF, Flask, or Litestar.
- Adding async I/O, background workers, validation, auth, or observability.
- Triaging GIL contention, slow endpoints, or memory growth.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Python | 3.12 or 3.13 (no 3.10 in new services) |
| Framework | FastAPI for APIs; Django 5.x for full-stack/admin; Litestar as alternative |
| Validation | Pydantic v2 (FastAPI/Litestar) or Django forms/serializers |
| ORM | SQLAlchemy 2.x (async) or Django ORM; SQLModel for simple cases |
| Migrations | Alembic (SQLAlchemy) or Django migrations |
| Server | Uvicorn + Gunicorn (workers) or Granian; behind a reverse proxy |
| Background | Celery, Dramatiq, or arq (async) |
| Tooling | uv (deps + venv), Ruff (lint+format), Mypy or Pyright (strict) |
| Logging | `structlog` with JSON renderer in non-local |
| Observability | OpenTelemetry Python + auto-instrumentations |
| Testing | pytest + pytest-asyncio + httpx; Testcontainers for integration |

## Core Principles

1. **Typed everywhere.** Pydantic at the edges, dataclasses or attrs internally; type-check with strict Mypy/Pyright.
2. **Pick one concurrency model per service.** Async (FastAPI + asyncpg + httpx) OR sync (Django + WSGI + threads). Don't mix `requests` calls in async handlers.
3. **No blocking calls in async code.** Wrap unavoidable blocking I/O with `asyncio.to_thread`.
4. **Validate at the boundary.** Reject invalid input with Pydantic before any business logic.
5. **Settings as a typed object.** `pydantic-settings` reads env once at startup; fail fast.
6. **Migrations are code.** Reviewed in PRs, run via the deployment pipeline, never auto-applied at app start in multi-replica setups.
7. **Errors return RFC 9457 problem+json** (or DRF's standard error envelope), never raw stack traces.

## Anti-Patterns

- `*` imports, mutable default arguments, module-level DB engines created at import time.
- `requests` (sync) inside FastAPI async handlers — blocks the event loop.
- Heavy work inside request handlers instead of background workers.
- N+1 queries (`for user in users: user.orders`) without `selectinload`/`prefetch_related`.
- Pickling untrusted data; using `eval`/`exec` on user input.
- `gunicorn -w 1` in production; or too many workers without measuring CPU.
- Pinning to `requirements.txt` without a lockfile (`uv.lock`/`poetry.lock`/`pip-tools`).

## Project Structure (FastAPI example)

```
src/
  app/
    main.py                # FastAPI(), routers, OTel, lifespan
    api/v1/
      orders.py            # routers, response_model
    domain/
      orders/
        models.py          # Pydantic / domain
        service.py         # use cases
        repo.py            # SQLAlchemy adapter
    db/                    # session, base, alembic env
    core/
      config.py            # pydantic-settings
      errors.py            # exception handlers -> problem+json
      logging.py
tests/
pyproject.toml             # ruff, mypy, pytest config
```

## Quality Gates

- `ruff check`, `ruff format --check`, and `mypy --strict` (or Pyright strict) pass in CI.
- Endpoints documented via OpenAPI (FastAPI auto) and reviewed.
- 90%+ coverage on `domain/` and request handlers; integration tests with real DB via Testcontainers.
- `/health` (liveness) and `/ready` (checks DB, cache) endpoints.
- Container: pinned base image digest, non-root user, multi-stage build, `uv pip install --no-cache`.
- Profiling baseline captured (py-spy or scalene) for hot endpoints.

## Performance Notes

- Use `asyncpg` over `psycopg` v3 sync when fully async; `psycopg` v3 async is fine too.
- Connection pool sized to `(workers * pool_size) <= db_max_connections`.
- For CPU-bound work, use a process pool or move to a worker queue.
- Free-threaded Python (3.13+ no-GIL builds) is experimental — pilot, don't default.

## Security Defaults

- HTTPS-only behind proxy; secure cookies; CSRF for browser flows.
- OAuth2/OIDC with `authlib` or framework-native; verify issuer + audience.
- Secrets via env or vault, never committed.
- `bandit` and `pip-audit` (or `uv pip audit`) in CI.

## References

- FastAPI: https://fastapi.tiangolo.com/
- Django: https://docs.djangoproject.com/en/stable/
- SQLAlchemy 2.0: https://docs.sqlalchemy.org/en/20/
- Pydantic v2: https://docs.pydantic.dev/latest/
- OpenTelemetry Python: https://opentelemetry.io/docs/languages/python/
