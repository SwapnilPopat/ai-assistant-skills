---
name: examples
description: Example outputs for the tdd-workflow skill. Use when you want a concrete red-green-refactor walkthrough to mirror.
---

# TDD Workflow Examples

Use the walkthrough in this folder as a model for keeping each TDD cycle small and explicit.

## Included Artifact

- `example-output.md`: a shopping-cart feature broken into red, green, verify, and refactor steps across multiple cycles

## Adapt This Pattern

- write one failing test per behavior change instead of batching several at once
- implement the smallest code change needed to make the current test pass
- note what was learned in each cycle and what the next test should prove
- keep refactoring separate from feature expansion so behavior changes stay visible
