---
name: examples
description: Example outputs for the systematic-debugging skill. Use when you want a concrete debugging write-up with reproduction, hypotheses, experiments, and verification.
---

# Systematic Debugging Examples

Use the artifact in this folder as a template for disciplined, hypothesis-driven debugging.

## Included Artifact

- `example-output.md`: a memory-leak investigation with reproduction steps, measurements, a falsifiable hypothesis, experiments, root cause, fix, and verification

## Adapt This Pattern

- document reproduction and measurement data before jumping to fixes
- test one hypothesis at a time with an experiment that can clearly fail
- separate the observed symptom from the actual control-flow or resource-management bug
- finish with verification that proves the original failure mode is gone
