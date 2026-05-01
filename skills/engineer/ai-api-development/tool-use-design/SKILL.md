---
name: tool-use-design
description: Design LLM tool/function-calling interfaces that are reliable, cheap, and safe. Use when adding tools to an agent or chat feature, debugging "the model picked the wrong tool" bugs, or scaling an existing tool surface beyond ~10 tools.
source: self
date_added: 2026-05-01
---

# Tool Use Design

Tools are how an LLM acts on the world. Bad tool design is the single biggest cause of agent loops, wrong actions, and runaway cost.

## When to Use

- Designing tools for OpenAI/Anthropic/Gemini function calling, MCP, or a custom agent harness.
- Tool count is growing; the model picks the wrong one or invents arguments.
- Tool calls fail, the agent retries blindly, costs spike.
- Adding side-effecting tools (DB writes, external APIs, file edits).

## Core Principles

1. **Tools are an API for the model.** Apply the same rigor as a public API: stable names, typed inputs, predictable errors, idempotency where possible.
2. **Fewer, sharper tools beat many overlapping ones.** Models pick badly when tools blur.
3. **Make the right tool obvious from name + description alone.** The model rarely reads further.
4. **Validate inputs server-side.** Treat model output as untrusted.
5. **Errors must teach the model how to fix the call.** Vague errors cause loops.
6. **Side effects need explicit consent paths.** Confirmation, dry-run, or human-in-the-loop for destructive actions.

## Tool Naming and Description

- Verb-first, specific: `search_orders` not `orders` or `do_search`.
- Description: one sentence on **what** + when to use + when **not** to use.
- Mention authoritative scope: "Use to search the user's own orders only."
- If two tools sound similar, the description should explicitly differentiate them.

Bad:
```
get_data — Returns data from the system.
```

Good:
```
search_orders — Search the current user's orders by date range and status.
Use when the user asks about their own past purchases.
Do NOT use for other users' orders, refunds, or shipping (use refund_lookup or shipping_status).
```

## Argument Schema

- Closed schemas: `additionalProperties: false`. Always.
- `required` everything that's actually required. Don't make the model guess optionals.
- Enums for finite choices — drastically reduces invented values.
- Bounded strings/arrays (`maxLength`, `maxItems`).
- Field `description` per argument with units, format, examples.
- Don't accept free-form `query: string` if you can offer `{ field, operator, value }`.

## Errors That Teach

Return structured errors the model can act on:

```json
{
  "error": "INVALID_DATE_RANGE",
  "message": "start_date must be on or before end_date.",
  "fix": "Pass start_date <= end_date in YYYY-MM-DD format."
}
```

- Use stable `error` codes the model can pattern-match.
- Include the **fix**, not just the failure.
- Don't dump stack traces (cost + leakage).
- For partial success, return what worked + what to retry, not all-or-nothing.

## Idempotency and Side Effects

- Mutating tools should accept an `idempotency_key` (model-provided or generated upstream).
- Reads default; writes opt-in. Tag tools as `read_only` vs `mutating` in the description so policy can gate them.
- Destructive actions (delete, send, charge): require an explicit `confirm: true` or a separate `confirm_*` tool the model must call after a `preview_*`.
- Dry-run mode for any tool that has cost or external side effects — the agent can plan without paying.

## Tool Count and Discovery

- Hard cap on tools per call (typically 10-20). More than that hurts selection accuracy and bloats every prompt.
- For large catalogs: **two-stage tool discovery** — a `find_tool(query)` returns a small candidate set, then a second call invokes one.
- Group related tools by namespace (`orders.search`, `orders.refund`) so descriptions can reference siblings.
- Prune tools per session based on user role and intent.

## Parallel Tool Calls

- Allow them when the operations are independent (multiple lookups).
- Forbid them when there are write-after-read dependencies; the model will violate them.
- Cap the parallel fan-out to bound cost and downstream load.
- Aggregate results; don't dump N raw responses back into context.

## Output Shaping

- Return the **smallest useful payload**. Pagination over dumping 1000 rows.
- Summarize before returning: "found 47 orders, here are the 5 most recent matching" + a `next_cursor`.
- Strip fields the model doesn't need (internal IDs, audit metadata).
- Keep response shapes stable — schema drift breaks prompt caches and confuses the model.

## Security and Policy

- Authenticate the **caller**, not the model. Tools enforce ACLs based on the actual user session.
- Allow-list tools per role / tenant; deny by default.
- Rate-limit per user and per tool.
- Log every tool call with arguments and outcome (with PII redaction).
- Tag content from tool outputs as untrusted when feeding it back to the model — protects against prompt injection in returned data.

## Testing Tools

- Unit-test the tool function directly with adversarial inputs.
- Property-test argument validation.
- Eval set: prompts → expected tool name + argument shape. Run on every prompt/model change.
- Replay production tool-call traces against new prompts before rollout.

## Cost and Latency

- Tool definitions add tokens to **every** call — measure and prune.
- Place the tool list in the cacheable prefix (see `prompt-caching-patterns`).
- Long tool descriptions kill cache savings if they change often — version them.
- Streaming tool calls: parse arguments incrementally to start preflight checks early.

## Anti-Patterns

- Catch-all `execute_query(sql)` or `run_code(code)` — turns the agent into an unbounded RCE surface.
- Tool descriptions that say "useful for many things" — the model will use it for none correctly.
- Returning HTTP errors verbatim (`502 Bad Gateway`); the model can't recover.
- Renaming tools without versioning — breaks prompt caches and any prior chat history.
- Letting the model pick whether a write is "safe" — make destructive tools require explicit confirmation tokens.
- Trusting the model's `idempotency_key` for security — generate yours server-side and bind to user session.
- Free-form filter strings ("status = 'shipped' AND ...") instead of structured filters.

## Quick Wins Checklist

- [ ] Each tool has a one-sentence purpose + when-not-to-use note
- [ ] Schemas are closed; enums used for categorical args
- [ ] Errors return `code` + `fix` fields
- [ ] Tools tagged `read_only` vs `mutating`; mutations require confirmation or idempotency keys
- [ ] Tool list size < 20 per call (or two-stage discovery)
- [ ] Tool definitions in cacheable prefix; unchanged byte-for-byte across calls
- [ ] Eval set: prompt → expected tool + args
- [ ] Tool outputs are bounded, paginated, and summarized

## References

- OpenAI function calling docs; Anthropic tool use docs; Gemini function calling docs
- Model Context Protocol (MCP) spec
- Related skills: `mcp-server-design`, `agent-architecture-patterns`, `agent-loop-budgeting`, `structured-output-design`, `prompt-injection-defense`, `llm-application-security`
