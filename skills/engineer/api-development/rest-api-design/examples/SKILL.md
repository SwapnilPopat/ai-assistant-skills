---
name: examples
description: Example outputs for the rest-api-design skill. Use when you want a concrete REST API design artifact with resources, endpoints, and payload contracts.
---

# REST API Design Examples

Use the artifact in this folder as a concrete example of turning a domain into an API contract.

## Included Artifact

- `example-output.md`: a payment-processing API with resource modeling, endpoint matrix, request and response payloads, status codes, and idempotency keys

## Adapt This Pattern

- start by identifying resources, identities, and relationships before writing endpoints
- show at least one happy path and one failure response for each critical workflow
- make authentication, idempotency, and error envelope decisions explicit in the contract
- include enough sample payload detail that backend and client teams can implement against the same shape
