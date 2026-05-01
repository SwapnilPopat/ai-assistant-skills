---
name: nextjs
description: Build production Next.js apps on the App Router with Server Components, server actions, caching, streaming, and Vercel/self-host deployment. Use for routing, data fetching, rendering strategy, auth, performance, and SEO decisions on Next.js 15+.
source: self
date_added: 2026-04-30
---

# Next.js (App Router)

Build performant, SEO-friendly React apps on the App Router. Default to Server Components; opt into client only where it pays.

## When to Use

- New Next.js project or migration from Pages Router.
- Choosing rendering strategy (static, dynamic, ISR, streaming).
- Designing data fetching, caching, and revalidation.
- Adding auth, middleware, internationalization, or server actions.
- Deploying to Vercel, Cloudflare, AWS, or a Node container.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Next.js | 15.x (App Router) on React 19 |
| Language | TypeScript strict |
| Styling | Tailwind CSS v4 + CSS Modules; or vanilla-extract |
| State | React state + URL state (search params); Zustand for cross-tree client state; TanStack Query for client data |
| Forms | Server Actions + `useActionState` + Zod |
| Auth | Auth.js (NextAuth) v5 or Clerk; OIDC via `openid-client` for custom |
| Data | Server Components fetching directly from DB/services; Drizzle/Prisma ORM |
| Testing | Vitest + Testing Library; Playwright for e2e |
| Deploy | Vercel; or Node runtime container; Cloudflare via OpenNext |

## Core Principles

1. **Server-first.** Default to Server Components. Add `"use client"` only for interactivity, browser APIs, or component libraries that require it. Push it as deep as possible in the tree.
2. **Fetch where you render.** Co-locate `fetch`/DB calls in the Server Component that needs them. Pass data down, not props-drill providers.
3. **Cache intentionally.** Be explicit with `fetch(..., { next: { revalidate, tags } })`, `unstable_cache`, and `revalidateTag/Path`. Don't rely on implicit caching defaults — they change between versions.
4. **Stream long pages.** Use `<Suspense>` boundaries around slow data; ship a fast shell.
5. **Server Actions for mutations.** Validate inputs with Zod, return typed errors, revalidate affected tags/paths, progressive-enhancement first.
6. **Edge vs Node** runtime per route — pick based on dependencies (no Node APIs on edge) and latency profile.
7. **Static when you can, dynamic when you must.** ISR with tag-based revalidation beats route-level `dynamic = 'force-dynamic'`.

## Project Structure

```
app/
  (marketing)/           # route group, separate layout
  (app)/
    layout.tsx           // auth gate, providers
    dashboard/page.tsx
  api/
    webhook/route.ts     // route handlers when not a server action
  layout.tsx
  globals.css
components/
  ui/                    // primitives (Server-safe by default)
  client/                // explicit "use client" components
lib/
  db/                    // server-only DB access
  auth/                  // session helpers (server-only)
  validation/            // Zod schemas (shared)
```

Mark server-only modules with `import "server-only"` to fail builds on accidental client imports.

## Data & Caching Cheat Sheet

| Need | Use |
| --- | --- |
| Static page revalidated every N seconds | `fetch(..., { next: { revalidate: 60 } })` |
| Invalidate by event (admin saved post) | `revalidateTag("posts")` after mutation |
| Per-request, never cache | `fetch(..., { cache: "no-store" })` or `dynamic = "force-dynamic"` |
| Memoize within a single request | React `cache()` |
| Cache an arbitrary server function | `unstable_cache(fn, key, { tags, revalidate })` |
| Client data with optimistic updates | TanStack Query + Server Action |

## Performance Defaults

- `next/image` for all images (sized, with `priority` only on LCP).
- `next/font` for self-hosted, FOUT-free fonts.
- Dynamic-import heavy client components (`next/dynamic` with `ssr: false` only when truly client-only).
- Route prefetching enabled (default `<Link prefetch>`); preload critical data.
- Bundle analyzer in CI; budget per-route JS size.
- LCP target < 2.5s, INP < 200ms, CLS < 0.1 in field data.

## Security & Auth

- Sessions via Auth.js v5 with database adapter (or stateless JWT with strict validation).
- All Server Actions check session + authorize the operation; never trust the client to filter.
- CSRF: Server Actions are protected by Next; route handlers handling cookies must verify origin/CSRF.
- Set CSP via `headers()` in `next.config.js` or middleware; nonce for inline scripts.
- Validate and sanitize every user input with Zod.
- Avoid `dangerouslySetInnerHTML`; if needed, sanitize with DOMPurify on the server.
- Don't expose secrets via `NEXT_PUBLIC_*` env vars.

## Anti-Patterns

- Adding `"use client"` to layouts/pages "to make state work" — refactor to push interactivity into a small client island.
- Fetching in `useEffect` on client when a Server Component could fetch directly.
- Calling internal route handlers from Server Components instead of the underlying function.
- `dynamic = "force-dynamic"` everywhere — kills caching and CDN value.
- Mixing Pages Router and App Router for the same routes.
- Storing tokens in `localStorage`; cookies (httpOnly, secure, SameSite) instead.
- Deploying without a runbook for cache invalidation.

## Deployment Notes

- Vercel: default. Use ISR + tag-based revalidation; configure Edge/Node runtime per route.
- Self-host (Node): standalone output (`output: 'standalone'`), behind a reverse proxy with proper `X-Forwarded-*`; cache layer (Vercel KV equivalent: Redis).
- Cloudflare/edge: use OpenNext for unsupported APIs; verify all dependencies are edge-compatible.

## Quality Gates

- TypeScript + ESLint (`next/core-web-vitals`) + `eslint-plugin-react-server-components` clean.
- Lighthouse CI / Web Vitals budget enforced per route.
- Playwright e2e covers critical paths incl. auth and forms with JS disabled (progressive enhancement).
- Bundle analyzer report attached to PRs touching client components.
- `next build` reproducible in CI (lockfile committed).

## References

- Next.js docs: https://nextjs.org/docs
- React Server Components: https://react.dev/reference/rsc
- Web.dev — Core Web Vitals
- Auth.js v5: https://authjs.dev/
