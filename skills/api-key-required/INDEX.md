# api-key-required Index

This collection groups skills that require vendor API keys or tokens. Each skill documents the exact env vars, scopes, and credential-handling rules in its `Prerequisites` section.

## Skills

| Vendor | Skill | Required credentials |
|---|---|---|
| OpenAI | [openai-transcribe](./openai/openai-transcribe/) | `OPENAI_API_KEY` |
| Anthropic | [anthropic-claude](./anthropic/anthropic-claude/) | `ANTHROPIC_API_KEY` |
| Cloudflare | [cloudflare-deploy](./cloudflare/cloudflare-deploy/) | `CLOUDFLARE_API_TOKEN` (scoped) |
| Netlify | [netlify-deploy](./netlify/netlify-deploy/) | `NETLIFY_AUTH_TOKEN`, `NETLIFY_SITE_ID` |
| Render | [render-deploy](./render/render-deploy/) | `RENDER_API_KEY` |
| Sentry | [sentry-observability](./sentry/sentry-observability/) | `SENTRY_AUTH_TOKEN`, project DSN |

## Vendor guides

- [openai](./openai/README.md)
- [anthropic](./anthropic/README.md)
- [cloudflare](./cloudflare/README.md)
- [netlify](./netlify/README.md)
- [render](./render/README.md)
- [sentry](./sentry/README.md)

## Credential handling rules

- Use **workspace- or project-scoped tokens** with the minimum required scopes; never the global/owner key.
- Inject secrets from environment or a secret manager. Never commit values, even temporarily.
- Rotate quarterly and immediately on suspected exposure.
- Redact tokens and prompts/responses from CI logs and observability pipelines.
- For browser apps, route any vendor call through a server-side proxy that enforces per-user authz and rate limits.

## Naming rule

Use vendor-prefixed skill folder names so names stay globally unique for flat target sync.

Examples: `openai-transcribe`, `anthropic-claude`, `cloudflare-deploy`, `sentry-observability`.
