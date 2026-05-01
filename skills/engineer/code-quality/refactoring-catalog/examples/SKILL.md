---
name: examples
description: Example outputs for the refactoring-catalog skill. Use when you want a concrete before-and-after refactoring artifact with rationale and test safety net.
---

# Refactoring Catalog Examples

Use the example in this folder as a pattern for describing refactors in terms of code smell, technique, and preserved behavior.

## Included Artifact

- `example-output.md`: a user-registration refactor using Extract Method and Replace Flag Argument, with before-and-after code and reasoning

## Adapt This Pattern

- name the smell first so the refactor has a clear purpose
- show the smallest useful set of transformations instead of rewriting everything at once
- call out the tests or invariants that protect behavior during cleanup
- explain why the resulting API is clearer, easier to test, or easier to extend
