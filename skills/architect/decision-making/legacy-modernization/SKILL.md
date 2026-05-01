---
name: legacy-modernization
description: Apply incremental modernization patterns - anti-corruption layer, branch by abstraction, encapsulate-then-replace - to evolve legacy systems without big-bang rewrites. Use when replacing or refactoring a system that still carries production load.
---

# Legacy Modernization

Big-bang rewrites fail predictably. Modernization succeeds when teams reduce risk through small, reversible steps that keep the legacy system in production while new capability grows beside it. Combine Fowler's patterns with Gartner's TIME quadrant to decide *what* to modernize before deciding *how*.

## Stack Baseline (2026)
| Concern | Recommended |
| --- | --- |
| Portfolio triage | Gartner TIME (Tolerate, Invest, Migrate, Eliminate) |
| Decomposition | Domain-Driven Design + EventStorming |
| Core patterns | Strangler Fig, Anti-Corruption Layer, Branch by Abstraction |
| Data | Change Data Capture (Debezium), dual-write with outbox |
| Safety | Feature flags (OpenFeature), parallel run, shadow traffic |
| Observability | OpenTelemetry traces across legacy + new edges |

## When to Use
- Monolith blocks team scaling or release cadence (DORA metrics regressing).
- Vendor end-of-life or unsupported runtime forces action.
- Compliance or security debt cannot be fixed in place.
- New product bets require capabilities the legacy model cannot express.

## Prerequisites
- Inventory of services, owners, and data stores.
- TIME classification per system, signed off by product + architecture.
- Production telemetry sufficient to baseline behavior (latency, error budget).
- Test harness or contract tests around the seam being modernized.

## Instructions

```mermaid
flowchart LR
  A[Legacy module] --> B[Encapsulate behind facade]
  B --> C[Anti-Corruption Layer]
  C --> D[Branch by Abstraction]
  D --> E[Implement new behind flag]
  E --> F[Shadow / parallel run]
  F --> G{Parity met?}
  G -- yes --> H[Cutover slice]
  G -- no --> E
  H --> I[Decommission legacy slice]
```

1. **Triage with TIME.** Classify each system: Tolerate (leave), Invest (modernize in place), Migrate (replace), Eliminate (retire). Focus modernization budget on Migrate.
2. **Identify a seam.** Use EventStorming to find a bounded context with clear inputs/outputs and tolerable blast radius.
3. **Encapsulate the legacy module.** Wrap it behind an explicit interface (HTTP, gRPC, or in-process facade) so callers no longer reach into internals.
4. **Insert an Anti-Corruption Layer.** Translate legacy data shapes to the new domain model so the new code is not infected by legacy concepts.
5. **Branch by Abstraction.** Introduce an abstraction with two implementations (old, new) selected by an OpenFeature flag. Ship the abstraction first; switch implementations later.
6. **Run in parallel.** Mirror reads (and idempotent writes) to the new implementation; compare outputs with a diff harness. Track divergence as SLIs.
7. **Cutover by slice.** Roll forward by tenant, region, or traffic percentage. Keep the rollback flag wired until the legacy slice is decommissioned.
8. **Decommission deliberately.** Delete dead code, revoke credentials, archive data per retention policy, and update the ADR.

### Branch-by-Abstraction Sketch (TypeScript)

```typescript
interface PricingEngine {
  quote(req: QuoteRequest): Promise<Quote>;
}

class LegacyPricing implements PricingEngine { /* calls COBOL service */ }
class NewPricing    implements PricingEngine { /* new domain model */ }

export function pricing(flags: FlagClient): PricingEngine {
  return flags.isEnabled("pricing.v2")
    ? new NewPricing()
    : new LegacyPricing();
}
```

### Parallel-Run Diff Harness

```python
async def shadow(req):
    old, new = await asyncio.gather(legacy.quote(req), nextgen.quote(req))
    if not equivalent(old, new):
        metrics.inc("pricing.divergence", tags={"field": diff_field(old, new)})
    return old  # legacy still authoritative
```

## Common Pitfalls
| Pitfall | Symptom | Mitigation |
| --- | --- | --- |
| Big-bang rewrite | Multi-year project, no value shipped | Strangler Fig + slice-by-slice cutover |
| No anti-corruption layer | Legacy concepts leak into new model | Translate at the boundary; own the new ubiquitous language |
| Skipping parallel run | Production regressions on cutover | Shadow traffic + diff harness before flipping |
| Modernizing "Tolerate" systems | Wasted budget | Apply TIME quadrant; defend "do nothing" |
| Forgotten decommission | Two systems forever, double cost | Set decommission date in the ADR; track as a KPI |

## Output Format
- Modernization roadmap with TIME classification per system.
- ADRs for each seam (encapsulation, ACL, replacement choice).
- Parallel-run dashboard showing divergence and cutover progress.
- Decommission checklist per legacy slice.

## Authoritative References
- Martin Fowler, "Strangler Fig Application" and "Branch by Abstraction" - https://martinfowler.com
- Sam Newman, "Monolith to Microservices" (O'Reilly, 2nd ed. 2024)
- Gartner, "Use the TIME Model to Manage Application Portfolios" (2025 refresh)
- Eric Evans, "Domain-Driven Design" - Anti-Corruption Layer
- ThoughtWorks Technology Radar Vol 31 (2026) - CDC with Debezium (Adopt)
