---
name: boundary-value-analysis
description: Apply Boundary Value Analysis (BVA) per ISTQB to derive minimal, high-yield test cases at value boundaries — including 2-point, 3-point, and multidimensional variants. Use when designing tests for numeric ranges, dates, lengths, sizes, and quotas.
source: self
date_added: 2026-05-01
---

# Boundary Value Analysis (BVA)

Off-by-one, overflow, and "exactly at the limit" defects cluster at boundaries. BVA gives you the smallest set of inputs that exposes them with high probability.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Specs | ISTQB CTFL 4.0 §4.2.2 (BVA), ISO/IEC/IEEE 29119-4 |
| Pair-with | Equivalence Partitioning, Decision Tables, Property-based testing |
| Tools | JUnit 5 / pytest / Vitest parameterized; Hypothesis, fast-check, jqwik for generative complement |
| Specification source | OpenAPI 3.1 ranges, JSON Schema `minimum`/`maximum`/`maxLength`, business rules |

## When to Use

- Any input has a numeric range, length, count, date window, file size, quota.
- A bug history shows off-by-one or overflow defects.
- Designing acceptance tests from a precise spec.
- Reducing a giant random suite to the points that actually matter.

## Method

1. **List variables** with bounded domains. Capture the spec for each: type, min, max, step (or "open/closed").
2. **Choose the BVA variant**:
   - **2-point**: boundary and just-outside (`min`, `min−1`; `max`, `max+1`). Standard ISTQB.
   - **3-point**: boundary, just-inside, just-outside (`min−1`, `min`, `min+1`). Catches inclusive/exclusive bugs.
3. **Cover both ends** of every range, plus interior representative if combined with EP.
4. **Combine with Equivalence Partitioning** so each partition contributes its boundary values, not duplicate interior values.
5. **For multidimensional inputs** (price × qty × discount), apply BVA per variable and use pairwise (PICT/AllPairs) to bound combinations.
6. **Treat data types as boundaries too**: `Integer.MAX_VALUE`, `Long.MAX_VALUE`, empty string, single-char string, max-length string, leap day, DST transition, time zone wrap, `null`, undefined.

## Worked Example

Spec: discount tier — qty 1..9 → 0%, 10..49 → 15%, 50..199 → 20%, 200+ → 25%. Max qty 999.

3-point BVA across all boundaries:

| qty | expected % | rationale |
| ---: | ---: | --- |
| 0 | reject | below min |
| 1 | 0 | at min |
| 2 | 0 | inside |
| 9 | 0 | upper of tier 1 |
| 10 | 15 | lower of tier 2 |
| 11 | 15 | inside |
| 49 | 15 | upper of tier 2 |
| 50 | 20 | lower of tier 3 |
| 199 | 20 | upper of tier 3 |
| 200 | 25 | lower of tier 4 |
| 999 | 25 | at max |
| 1000 | reject | above max |

12 cases cover 4 tiers × 3-point boundaries — versus 999 exhaustive.

## Code

```ts
import { describe, it, expect } from 'vitest';

const cases: Array<[number, number | 'reject']> = [
  [0,'reject'],[1,0],[2,0],[9,0],
  [10,15],[11,15],[49,15],
  [50,20],[199,20],
  [200,25],[999,25],
  [1000,'reject'],
];

describe('discount BVA', () => {
  it.each(cases)('qty=%i → %s', (qty, expected) => {
    if (expected === 'reject') {
      expect(() => discountFor(qty)).toThrow();
    } else {
      expect(discountFor(qty)).toBe(expected);
    }
  });
});
```

## Combine With Property-Based

Use BVA for the named, regulator-visible boundaries and property-based generation for the interior to catch surprises:

```ts
import fc from 'fast-check';
test('discount monotonically non-decreasing in qty', () => {
  fc.assert(fc.property(fc.integer({min:1,max:999}), fc.integer({min:1,max:999}),
    (a,b) => (a<=b ? discountFor(a) <= discountFor(b) : true)));
});
```

## Common Pitfalls

| Pitfall | Fix |
| --- | --- |
| Testing only mid-partition values | BVA explicitly targets the edges; add `min/max ±1` |
| Confusing inclusive vs. exclusive ranges | Use 3-point BVA — it surfaces inclusivity bugs immediately |
| Missing data-type limits | Include `MAX_VALUE`, overflow, empty, max-length |
| Skipping date/time boundaries | Test leap day, year-end, DST forward/back, midnight, week start |
| Combining BVA with full Cartesian explosion | Use pairwise; BVA per variable, pairwise across |
| Asserting on flaky fields (timestamps) | Freeze clock or assert structurally |

## Output Format

Document a BVA worksheet alongside the test:

```
Variable  Domain         BVA points
qty       1..999         0,1,2,9,10,11,49,50,199,200,999,1000
discount% derived        partition-driven (0,15,20,25)
```

## References

- ISTQB CTFL Syllabus 4.0 — Black-box techniques
- ISO/IEC/IEEE 29119-4 Test Techniques
- B. Beizer — *Software Testing Techniques*
- Hypothesis: <https://hypothesis.readthedocs.io/>
- fast-check: <https://fast-check.dev/>
