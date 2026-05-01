# anthropic

Skills for Anthropic Claude API integrations.

## Skills

- [anthropic-claude](./anthropic-claude/) — Production integration with Claude 4.x models: Messages API, tool use, prompt caching, extended thinking, vision, batches, streaming.

## Required credentials

- `ANTHROPIC_API_KEY` — workspace-scoped API key from https://console.anthropic.com/settings/keys

## Notes

Keep keys server-side only. For browser apps, route requests through a backend proxy that injects the key and enforces per-user rate limits and prompt allowlists.
