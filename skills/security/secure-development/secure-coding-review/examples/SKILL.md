---
name: examples
description: Example outputs for the secure-coding-review skill. Use when you want a concrete security review format with findings, severity, and remediation guidance.
---

# Secure Coding Review Examples

Use the review artifact in this folder as a model for actionable application-security feedback.

## Included Artifact

- `example-output.md`: a registration-feature review organized by OWASP category, including vulnerable snippets, remediation, and merge-blocking findings

## Adapt This Pattern

- scope the review to the changed components before enumerating findings
- group observations by risk area so the review is easier to act on than a flat issue list
- include concrete fixes, not just vulnerability names
- make it explicit which findings must block release or merge and which can be tracked separately
