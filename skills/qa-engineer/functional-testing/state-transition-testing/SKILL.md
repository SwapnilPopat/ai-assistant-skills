---
name: state-transition-testing
description: Model stateful behavior as a state machine, derive 0/1-switch coverage tests, and validate invalid transitions. Use for workflows, wizards, payment lifecycles, order/subscription state, auth sessions, and protocol handlers.
source: self
date_added: 2026-05-01
---

# State Transition Testing

If behavior depends on **history**, you must test the machine — not just the inputs. State transition testing makes the machine explicit and derives coverage levels (state, transition, N-switch) so you can prove what's covered.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Spec | ISTQB CTFL 4.0 §4.2.5, ISO/IEC/IEEE 29119-4 |
| Modeling | Mermaid `stateDiagram-v2`, PlantUML, XState 5, SCXML |
| Implementation | XState 5 (TS), Stateless 5 (.NET), Spring StateMachine, Camunda BPMN/DMN |
| Test derivation | XState model-based test generation, GraphWalker, Modbat |
| Coverage levels | 0-switch (every transition), 1-switch (every pair), Chow's W-method (full conformance) |

## When to Use

- Order, subscription, refund, KYC, claim, ticket — anything with a lifecycle.
- Authentication sessions (anonymous → authenticated → MFA → expired → refreshed).
- Protocol handlers (TCP, OAuth, WebSocket).
- UI wizards, multi-step forms, video player states.
- Anything where "you can't do X right now" matters.

## Method

1. **Identify states** (named, mutually exclusive). Avoid composite states unless using hierarchy explicitly.
2. **List events/triggers** that cause transitions.
3. **Draw the diagram** with transitions labeled `event [guard] / action`.
4. **List all events × all states** in a table; mark valid transitions and target states; mark **invalid** ones explicitly.
5. **Pick coverage level**:
   - **0-switch (transition coverage)**: every valid transition exercised at least once.
   - **1-switch**: every valid pair of consecutive transitions exercised.
   - **N-switch / W-method**: full conformance check (use for protocols/regulated logic).
6. **Generate a path set** that achieves the coverage; minimize using Eulerian / Chinese postman.
7. **Add invalid-transition tests**: each invalid event in each state must be rejected predictably.
8. **Re-derive** when the diagram changes (model is the source of truth, not the test list).

## Worked Example — Order lifecycle

```mermaid
stateDiagram-v2
  [*] --> Draft
  Draft --> Submitted: submit
  Submitted --> Paid: payment_succeeded
  Submitted --> Cancelled: cancel
  Paid --> Shipped: ship
  Paid --> Refunded: refund
  Shipped --> Delivered: deliver
  Shipped --> Refunded: refund
  Delivered --> Refunded: refund [within 30d]
  Cancelled --> [*]
  Refunded --> [*]
```

State × event matrix (V = valid, X = invalid → expect 409):

| state \ event | submit | payment_succeeded | ship | deliver | refund | cancel |
| --- | :-: | :-: | :-: | :-: | :-: | :-: |
| Draft | V→Submitted | X | X | X | X | X |
| Submitted | X | V→Paid | X | X | X | V→Cancelled |
| Paid | X | X | V→Shipped | X | V→Refunded | X |
| Shipped | X | X | X | V→Delivered | V→Refunded | X |
| Delivered | X | X | X | X | V→Refunded | X |
| Cancelled | X | X | X | X | X | X |
| Refunded | X | X | X | X | X | X |

0-switch path set (≤ 4 paths covers all valid transitions):

1. `Draft → Submitted → Paid → Shipped → Delivered → Refunded`
2. `Draft → Submitted → Cancelled`
3. `Draft → Submitted → Paid → Refunded`
4. `Draft → Submitted → Paid → Shipped → Refunded`

Invalid transitions: 1 test per X cell (or per event-from-state class).

## Code

```ts
// XState 5 model-based testing
import { setup } from 'xstate';
import { createTestModel } from '@xstate/test';

const machine = setup({/* ... */}).createMachine({
  id: 'order',
  initial: 'Draft',
  states: {
    Draft:     { on: { submit: 'Submitted' } },
    Submitted: { on: { payment_succeeded: 'Paid', cancel: 'Cancelled' } },
    Paid:      { on: { ship: 'Shipped', refund: 'Refunded' } },
    Shipped:   { on: { deliver: 'Delivered', refund: 'Refunded' } },
    Delivered: { on: { refund: 'Refunded' } },
    Cancelled: { type: 'final' },
    Refunded:  { type: 'final' },
  },
});

const model = createTestModel(machine);
for (const path of model.getShortestPaths()) {
  test(path.description, async () => {
    await path.test({ /* execute via API client */ });
  });
}
```

## Coverage Reporting

```
Coverage: 0-switch  10/10 transitions  ✅
          1-switch  18/24 pairs        ⚠ missing: Paid→Refunded→[*] continued, ...
Invalid transitions covered: 22/22  ✅
```

## Common Pitfalls

| Pitfall | Fix |
| --- | --- |
| Hidden composite states ("Paid + Pending Capture") | Make them explicit or use hierarchical states |
| Guards not tested ("refund within 30d") | Add tests for guard true and false sides |
| Ignoring invalid events | Each invalid event×state must be rejected; assert error code |
| One mega path "test everything" | Split per coverage level; failures localize |
| Diagram drifts from code | Generate diagram from code (XState/Stateless) or vice versa |
| State exposed only via UI | Add API endpoints for state inspection in tests |
| Concurrency-driven transitions untested | Race two events; assert one wins, the other rejected |

## Output Format

```
Machine: order  states=7 events=6 valid_transitions=10 invalid_cells=22
Coverage:
  0-switch: 10/10
  1-switch: 24/24
Invalid: 22/22 → all return 409 Conflict with code state.invalid_transition
Tests: 4 happy paths + 22 invalid + 4 guard-edges
```

## References

- ISTQB CTFL 4.0 — State Transition Testing
- Chow, *Testing Software Design Modeled by Finite-State Machines*
- XState v5 docs: <https://stately.ai/docs>
- Stately Studio (visual modeling + tests): <https://stately.ai/>
- GraphWalker: <https://graphwalker.github.io/>
