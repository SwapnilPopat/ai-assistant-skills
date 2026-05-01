---
name: api-security-testing
description: Run API security testing aligned to OWASP API Security Top 10 (2023) - auth/authz fuzzing, BOLA/BFLA, mass assignment, injection, rate-limit/DoS, SSRF, with ZAP / Schemathesis / 42Crunch / Burp. Use to harden APIs before exposure or audit.
source: self
date_added: 2026-04-30
---

# API Security Testing

Functional QA proves the API does what it should. Security testing proves it doesn't do what it shouldn't — especially for **authenticated, malicious, or privileged callers**.

## Stack Baseline (2026)

| Layer | Tool |
| --- | --- |
| DAST baseline | OWASP ZAP 2.16 (`zap-api-scan`) |
| Spec-aware fuzz | Schemathesis (`--checks all`), 42Crunch Audit/Conformance |
| Auth/authz matrix | Custom suite (RestAssured/pytest), Burp Authorize, AuthMatrix |
| Manual deep-dive | Burp Suite 2026, Caido |
| Secrets/headers | gitleaks, trufflehog, securityheaders.com checks |
| Runtime | Salt Security / Noname / Traceable, WAF logs |

## OWASP API Security Top 10 (2023) — What to Test

| ID | Risk | Test approach |
| --- | --- | --- |
| API1 | Broken Object Level Authorization (BOLA) | Two users; user A's tokens hit user B's IDs across every object endpoint |
| API2 | Broken Authentication | Token expiry/replay/refresh, no-token, wrong-aud, JWT alg=none, weak passwords |
| API3 | Broken Object Property Level (BOPLA / mass assignment) | POST/PUT extra fields (`isAdmin`, `userId`) and verify rejection |
| API4 | Unrestricted Resource Consumption | Large payloads, deep nesting, unbounded `limit`, regex DoS |
| API5 | Broken Function Level Authz (BFLA) | Non-admin hits admin endpoints; method confusion (GET vs DELETE) |
| API6 | Unrestricted Access to Sensitive Business Flows | Bot traffic to coupons, signups, password resets — check throttles |
| API7 | Server Side Request Forgery | URL fields → internal IPs, cloud metadata (169.254.169.254) |
| API8 | Security Misconfiguration | Verbose errors, missing security headers, CORS `*` with credentials, debug endpoints |
| API9 | Improper Inventory Management | Old `/v1` shadowed by `/v2`, staging endpoints exposed |
| API10 | Unsafe Consumption of APIs | Trusting upstream JSON, SSRF chained with downstreams |

## Required Suites

1. **Auth/authz matrix** — for every endpoint × {anon, user A, user B, admin, expired, revoked, wrong scope}, assert exact status (401/403/404 by policy) and **no data leakage in body**.
2. **Spec-driven fuzz** — `schemathesis run --checks all --auth …` against staging; gate on new findings.
3. **DAST baseline** — `zap-api-scan.py -t openapi.json -f openapi -r zap.html` in nightly CI; budget medium findings.
4. **Mass-assignment probe** — augment each request with `admin:true`, `roleId:1`, `tenantId:other`; assert no escalation.
5. **Rate-limit & abuse** — k6 burst against login, password-reset, OTP endpoints; verify 429 + lockout.
6. **JWT pitfalls** — alg `none`, alg-confusion (RS→HS), expired, wrong issuer, no `kid`, kid path traversal.
7. **CORS/headers** — `Access-Control-Allow-Origin` not `*` with credentials; HSTS, CSP for browser-served APIs, `Cache-Control: no-store` for sensitive data.

## CI Integration

- PR: Spectral security ruleset, secret scan, schema lint.
- Merge: Schemathesis fuzz on changed paths, ZAP baseline.
- Nightly: full ZAP active scan in staging, auth matrix, DAST trend.
- Release: pen-test sign-off for T1; 42Crunch Audit ≥ 85.

## Common Pitfalls

| Pitfall | Avoidance |
| --- | --- |
| Tested only as anonymous | Authenticated DAST + multi-tenant matrix |
| BOLA not tested | Cross-user ID swapping in every test |
| JWT trusted blindly | Verify alg, iss, aud, exp, kid pinning |
| Errors leak stack traces | Problem+JSON only; assert in tests |
| Rate limits not tested | Burst tests + lockout assertions |
| Specs missing security schemes | Spectral rule fails build |

## Output

- Suite report with finding severity, OWASP API mapping, repro steps, owner.
- CI dashboard: open findings by severity, age, SLA.
- Pen-test memo for tier-1 launches.

## References

- OWASP API Security Top 10 (2023) — https://owasp.org/API-Security/
- OWASP ZAP API scan — https://www.zaproxy.org/docs/docker/api-scan/
- 42Crunch — https://42crunch.com/
- Schemathesis — https://schemathesis.readthedocs.io/
- NIST SP 800-204 series (API security)
