---
name: decision-table-testing
description: Convert business rules into decision tables, collapse them, and derive the minimum complete set of test cases per ISTQB. Use when behavior depends on combinations of conditions (eligibility, pricing, routing, access).
source: self
date_added: 2026-05-01
---

# Decision Table Testing

A decision table makes hidden combinatorial logic explicit and gives you the **minimal complete** test set — every business rule covered exactly once — instead of guessing combinations.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Spec | ISTQB CTFL 4.0 §4.2.4, ISO/IEC/IEEE 29119-4 |
| Encoding | Markdown table in repo, OpenRules / DMN if regulated |
| Test bind | `@ParameterizedTest @CsvFileSource` (JUnit), `parametrize` (pytest), `it.each` (Vitest) |
| Pairing | Equivalence Partitioning + BVA for each condition |
| Visualization | Mermaid / DMN diagrams; Cucumber Examples for stakeholder review |

## When to Use

- Eligibility / access rules (age + region + plan + KYC).
- Pricing / discount / tax calculation.
- Routing (channel × content type × locale → handler).
- Auth/Z (role × resource × action).
- Loan / underwriting / claim adjudication.

## Method

1. **List conditions** (boolean or enumerable) and **actions** (outputs).
2. **Build the full table** — `2^N` columns for N booleans, or product for enums.
3. **Mark each rule's expected actions**.
4. **Collapse** duplicates and "don't care" cells (denoted `—`) using rule-merging.
5. **Verify completeness** — every input combination maps to exactly one rule (no gaps, no contradictions).
6. **Derive one test per rule**; combine with EP/BVA for ranges within a condition.

## Worked Example

Spec: free shipping if (member ∧ subtotal ≥ 50) ∨ (promo ∧ region=EU); else flat €5; reject if region unknown.

Conditions:
- C1 member: T/F
- C2 subtotal ≥ 50: T/F
- C3 promo: T/F
- C4 region: EU / US / unknown

Actions:
- A1 ship cost: 0 / 5
- A2 reject: T/F

Collapsed table:

| Rule | C1 member | C2 ≥50 | C3 promo | C4 region | A1 cost | A2 reject |
| ---: | :-: | :-: | :-: | :-: | ---: | :-: |
| R1 | — | — | — | unknown | — | T |
| R2 | T | T | — | EU/US | 0 | F |
| R3 | F | — | T | EU | 0 | F |
| R4 | T | T | — | EU/US | 0 | F (dup, drop) |
| R5 | else (default) | — | — | EU/US | 5 | F |

After merge: R1 (reject unknown), R2 (member ≥50), R3 (promo + EU), R5 (default 5). Tests: 4 rules × representative inputs.

## Code

```csv
member,subtotal,promo,region,expected_cost,expected_reject
true,50,false,US,0,false
true,49,false,US,5,false
false,30,true,EU,0,false
false,30,true,US,5,false
true,30,true,XX,0,true
false,30,false,US,5,false
```

```ts
it.each(loadCsv('shipping.csv'))('rule %#: %j', (row) => {
  const r = shipping.quote(row);
  if (row.expected_reject) expect(r.rejected).toBe(true);
  else expect(r.cost).toBe(row.expected_cost);
});
```

## DMN / Cucumber Variant

For regulated rules, encode in DMN and execute via Camunda DMN Engine. For stakeholder review, mirror the table as a Cucumber `Examples` block in a Scenario Outline.

## Verifying Completeness

- Count rows = product of condition cardinalities (after collapsing, expand mentally to confirm coverage).
- Conflict check: no two rules match the same input with different actions.
- Default rule: always have an explicit "otherwise" rule.

## Common Pitfalls

| Pitfall | Fix |
| --- | --- |
| Implicit defaults ("else just works") | Add an explicit default rule |
| Two rules cover the same combination differently | Conflict — fix the spec, not the table |
| Conditions that are actually continuous (price tiers) | Pair with BVA at each tier boundary |
| Combinatorial explosion (10+ booleans) | Apply pairwise (PICT) within rules; or split the table |
| Ignoring "don't care" cells | Mark `—`; merge rules; document why |
| Table only in a doc | Source it as CSV/DMN and bind directly to tests |

## Output Format

```
Rule R3 (promo + EU): 4 tests
  - subtotal at boundary {0, 1, 49, 50, 999}
  - country EU representatives {DE, FR, IE}
Coverage: rules 4/4 ✅; conflicts 0 ✅; gaps 0 ✅
```

## References

- ISTQB CTFL Syllabus 4.0 — Decision Table Testing
- DMN 1.5 (OMG): <https://www.omg.org/spec/DMN/>
- Camunda DMN Engine: <https://docs.camunda.org/manual/latest/user-guide/dmn-engine/>
- ISO/IEC/IEEE 29119-4
