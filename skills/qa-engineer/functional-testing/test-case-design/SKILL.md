---
name: test-case-design
description: Author clear, deterministic, value-delivering test cases — title, preconditions, steps, expected results, oracle, data, traceability. Use when writing manual or automated test cases that other engineers will run, review, or audit.
source: self
date_added: 2026-05-01
---

# Test Case Design

A test case is a contract: same inputs → same expected outcome → same evidence. This skill defines the anatomy, naming, and quality bar so test cases are runnable, reviewable, and auditable.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Standards | ISTQB CTFL 4.0, ISO/IEC/IEEE 29119-3 (test documentation), IEEE 829 (legacy) |
| Management | Xray (Jira), TestRail, Polarion, Zephyr Scale, qTest |
| Automation framework | Vitest / JUnit 5 / pytest / Playwright with parameterization |
| BDD | Gherkin (Cucumber), Specmatic |
| Traceability | Requirements ↔ tests ↔ defects via Jira/Polarion; ALM links |

## When to Use

- Designing a regulator-visible regression suite.
- Standardizing a polyglot QA org.
- Creating acceptance criteria sized as test cases.
- Reviewing PR-time tests for quality, not just presence.

## Anatomy of a Good Test Case

| Field | Purpose |
| --- | --- |
| ID | Stable handle for traceability (`TC-CKT-0142`) |
| Title | What is being verified, in user language. **Behavior, not implementation.** |
| Linked requirement / risk | `REQ-PAY-7`, `RISK-PAY-double-charge` |
| Preconditions | World state before the test (account, data, feature flag) |
| Inputs / data | Concrete values; pin defaults; reference fixtures |
| Steps | Imperative, atomic, observable (1 action per step) |
| Expected results | Observable, falsifiable (exact text, status code, state) |
| Oracle | How we know the outcome is correct (spec, prior version, ground truth) |
| Postconditions | State after — used by next case or to clean up |
| Data cleanup | What must be reset and how |
| Tags | `@smoke @regression @critical @flaky-quarantine` |
| Owner | Team / individual responsible |

## Naming Convention

Pattern: `<Subject>_<Behavior>_<Context>_<Expected>`

- Good: `Refund_OnPaidOrder_Within30Days_Succeeds`
- Bad: `test1`, `payments work`

## Quality Heuristics ("FIRST + AAA")

- **F**ast — runs in seconds (or as fast as layer allows).
- **I**solated — no shared mutable state, runs alone or in any order.
- **R**epeatable — same result every run; no random/time leaks.
- **S**elf-validating — pass/fail without human inspection.
- **T**imely — written near the code/feature it covers.

For body: **Arrange → Act → Assert**, exactly one Act per case (or document the multi-act rationale).

## Example

```
ID:        TC-CKT-0142
Title:     Refund on paid order within 30 days succeeds and reverses balance
Linked:    REQ-PAY-7, RISK-double-refund
Pre:       account 'std-merchant'; order 'O-1' in state Paid; created < 30d ago; balance += 4200
Inputs:    order=O-1; reason='customer request'
Steps:
  1. POST /orders/O-1/refunds  body={reason:'customer request'}
  2. GET  /orders/O-1
  3. GET  /accounts/std-merchant/balance
Expected:
  1. 201 Created; body.id starts 're_'; body.amount=4200
  2. 200 OK; body.state='Refunded'
  3. 200 OK; body.balance equals balance_before_step_0
Oracle:    refund spec v3.4 §2.1; ledger invariant L-7
Post:      order O-1 in Refunded
Cleanup:   none (test creates own order)
Tags:      @critical @smoke @payments
Owner:     @payments-guild
```

Automated form (Playwright API):

```ts
test('refund on paid order within 30 days succeeds @critical @payments', async ({ apiClient }) => {
  // Arrange
  const order = await apiClient.orders.create({ amount: 4200 });
  await apiClient.orders.markPaid(order.id);
  const before = (await apiClient.accounts.balance('std-merchant')).balance;

  // Act
  const refund = await apiClient.orders.refund(order.id, { reason: 'customer request' });

  // Assert
  expect(refund.id).toMatch(/^re_/);
  expect(refund.amount).toBe(4200);
  const fresh = await apiClient.orders.get(order.id);
  expect(fresh.state).toBe('Refunded');
  const after = (await apiClient.accounts.balance('std-merchant')).balance;
  expect(after).toBe(before);
});
```

## PR Review Checklist

- [ ] Title describes user-visible behavior, not implementation
- [ ] One Act; multiple assertions only if they're aspects of the same outcome
- [ ] No magic literals — derive expected from spec or compute
- [ ] No `sleep`; uses auto-wait / poll
- [ ] Test owns its data (creates + cleans)
- [ ] Tags align with suite layer & criticality
- [ ] Linked requirement / risk
- [ ] Failure message points at the offending field

## Common Pitfalls

| Pitfall | Fix |
| --- | --- |
| Steps mixed with assertions | Separate AAA blocks |
| Expected = "works correctly" | Expected must be observable and exact |
| Asserting only HTTP 200 | Assert body, side effects, and state |
| Coupled tests via shared user/order | Per-test data factories |
| Using DB seed to create state UI tests need | Drive setup via API; DB seed only for read-only fixtures |
| Brittle expected text from i18n | Assert by `data-testid`/role, not localized string (or pin locale) |
| Reusing IDs across tests | Generate UUIDs / use factory naming with run-id |
| No cleanup, environment rots | Either own data or drop schema/redis on schedule |

## Output Format

Test cases live where they're executed (code repo for automation; ALM for manual). Manual cases get a 1-page Markdown per case with the fields above; automated cases live next to the code with the same logical fields encoded as `describe`/`test` + comments.

## References

- ISO/IEC/IEEE 29119-3 — Test documentation
- ISTQB CTFL 4.0
- Roy Osherove — *The Art of Unit Testing* (FIRST/AAA)
- Cucumber/Gherkin Reference: <https://cucumber.io/docs/gherkin/reference/>
- Specmatic (executable contracts): <https://specmatic.io/>
