---
name: equivalence-partitioning
description: Partition each input domain into equivalence classes (valid + invalid) and pick one representative per class to maximize coverage with minimum cases. Use to design unit/component/API tests systematically.
source: self
date_added: 2026-05-01
---

# Equivalence Partitioning (EP)

If two inputs would exercise the same code path, you only need one. EP names those classes explicitly and selects one representative each — pair with BVA to also pin down the edges.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Spec | ISTQB CTFL 4.0 §4.2.1, ISO/IEC/IEEE 29119-4 |
| Pair-with | Boundary Value Analysis, Decision Tables |
| Encoding | Parameterized tests (JUnit/pytest/Vitest), Cucumber Examples |
| Generative complement | Property-based (Hypothesis, fast-check, jqwik) |

## When to Use

- Designing tests from a spec or contract.
- Reducing a wandering test set to the partitions that actually matter.
- Deriving negative tests (every invalid partition deserves a test).
- Building risk-tagged test catalogs.

## Method

1. **Identify variables** and their input domains (from OpenAPI, type signature, business rule).
2. **Partition each domain into valid classes** (e.g., qty 1..9, 10..49, 50..199, 200..999) **and invalid classes** (qty < 1, qty > 999, qty non-integer, qty missing, qty NaN).
3. **Confirm partitions are disjoint and complete** (cover the full domain).
4. **Pick one representative per class**, biased toward the boundary when paired with BVA.
5. **Derive tests**: one per valid class (plus boundaries), one per invalid class.
6. **Combine multivariable** with pairwise (PICT) to bound explosion.

## Worked Example

Spec: `POST /users { name: string 2..32, age: int 13..120, country: ISO-3166 alpha-2 }`.

| Variable | Valid partitions | Invalid partitions |
| --- | --- | --- |
| name | "2 chars", "3..31", "32 chars" | empty, 1 char, 33+, contains control chars, missing |
| age | 13..17 (minor), 18..64 (adult), 65..120 (senior) | <13, >120, non-int, missing |
| country | EU, US, ROW | unknown code, missing, lowercase |

Representative test rows derive from this — 7 valid combinations (paired) + 1 negative per invalid partition.

## Code

```python
import pytest

@pytest.mark.parametrize("name,age,country,valid", [
    ("Al",  13, "DE", True),    # min name, min age, EU
    ("Bob", 30, "US", True),    # adult, US
    ("Carol", 100, "JP", True), # senior, ROW
    ("",    30, "DE", False),   # invalid name (empty)
    ("X",   30, "DE", False),   # invalid name (1 char)
    ("Bob", 12, "DE", False),   # invalid age (minor)
    ("Bob", 121,"DE", False),   # invalid age (>max)
    ("Bob", 30, "XX", False),   # invalid country
    ("Bob", 30, "de", False),   # case
])
def test_create_user(name, age, country, valid):
    r = client.post("/users", json={"name":name,"age":age,"country":country})
    assert r.ok if valid else r.status_code == 422
```

## Pairwise to Tame Explosion

For 5+ variables, use PICT or AllPairs to ensure every pair of values appears at least once — typically 10–20× fewer cases than full Cartesian with comparable defect detection.

```text
# pict model
Name:     Min, Mid, Max, Empty(invalid), Long(invalid)
Age:      Minor, Adult, Senior, Below(invalid), Above(invalid)
Country:  EU, US, ROW, Unknown(invalid)

IF [Name] in {"Empty", "Long"} OR [Age] in {"Below","Above"} OR [Country]="Unknown"
  THEN [Result] = "422"
```

## Common Pitfalls

| Pitfall | Fix |
| --- | --- |
| Forgetting invalid partitions | Each invalid class needs its own negative test |
| Overlapping partitions ("18..30" and "25..40") | Disjoint partitions; revisit the spec |
| Random representative without boundary | Pair with BVA — pick edges |
| Combinatorial explosion | Apply pairwise (PICT/AllPairs/Hypothesis) |
| EP tested only at API; UI never validated | Mirror the same partitions at UI/component level for relevant fields |
| Locale/encoding partitions ignored | Add UTF-8 multibyte, RTL, emoji, NFC/NFD as classes for string fields |

## Output Format

```
Variable: name
  valid:   {2 chars, 3..31, 32 chars}      reps: "Al", "Bob", "Bob"x32
  invalid: {empty, 1 char, 33+, ctrl, missing}  reps: "", "X", "X"x33, "\u0007", omitted
Test rows: 9 (4 valid pairwise + 5 invalid singletons)
```

## References

- ISTQB CTFL Syllabus 4.0 — Equivalence Partitioning
- ISO/IEC/IEEE 29119-4
- Microsoft PICT: <https://github.com/microsoft/pict>
- ACTS (NIST combinatorial test): <https://csrc.nist.gov/projects/automated-combinatorial-testing-for-software>
- *A Practitioner's Guide to Software Test Design* — L. Copeland
