---
name: state-machine
description: Model UI behavior as statecharts (hierarchical, parallel, history) with XState 5 actors to eliminate impossible states and replace boolean soup (2026).
source: Harel statecharts, XState 5, Stately Studio
---
# State Machine
Replace `isLoading && !isError && data` boolean soup with explicit, finite states — and visualize them with the team.

## When to Use
- Modeling any UI with > 3 distinct modes (forms, wizards, auth, players, editors).
- Eliminating bug classes like "loading + error simultaneously" or stuck spinners.
- Coordinating side effects (fetch, navigation, analytics) cleanly.
- Aligning design and engineering on a single source of truth.
- Refactoring tangled `useState` / `useEffect` into deterministic logic.

## Stack Baseline (2026)
| Concern | Tool / Standard |
|---|---|
| Theory | Harel statecharts (hierarchical, parallel, history) — beyond plain FSM |
| Library | XState 5 actor model (`createMachine`, `setup`, `createActor`) |
| Visualization & collab | Stately Studio (live sync, simulate, generate tests) |
| Framework bindings | `@xstate/react` (`useMachine`, `useSelector`), Vue, Svelte |
| Testing | `@xstate/test` model-based testing |
| Diagrams | Stately, Mermaid `stateDiagram-v2` |

## Prerequisites
- The UI's intended states enumerated (idle, loading, success, error, empty, partial).
- Side effects identified (fetch, navigate, log, toast).
- Team alignment that boolean flags will be replaced by states.

## Instructions
1. **Enumerate states explicitly.** For any async surface, the canonical set is `idle | loading | success | error | empty`. Avoid combining concerns — split into orthogonal regions if the UI has independent dimensions (e.g., `auth` × `network`).
2. **Use statecharts, not flat FSMs.** Take advantage of:
   - **Hierarchical** states: `editing.pristine`, `editing.dirty`, `editing.invalid` share a parent.
   - **Parallel** regions: `connection: online|offline` runs alongside `editor: idle|saving`.
   - **History** states: returning to a wizard step restores its sub-state.
   - **Final** states + `onDone` for completion.
3. **Author with XState 5 `setup` for typed safety.**
   ```ts
   import { setup, assign, fromPromise } from 'xstate';

   const fetchUser = fromPromise(({ input }: { input: { id: string } }) =>
     fetch(`/api/users/${input.id}`).then(r => {
       if (!r.ok) throw new Error(String(r.status));
       return r.json();
     })
   );

   export const userMachine = setup({
     types: {} as {
       context: { id: string; user: User | null; error: string | null; retries: number };
       events: { type: 'FETCH' } | { type: 'RETRY' } | { type: 'CANCEL' };
     },
     actors: { fetchUser },
     guards: { canRetry: ({ context }) => context.retries < 3 },
   }).createMachine({
     id: 'user',
     initial: 'idle',
     context: { id: '', user: null, error: null, retries: 0 },
     states: {
       idle:    { on: { FETCH: 'loading' } },
       loading: {
         invoke: {
           src: 'fetchUser',
           input: ({ context }) => ({ id: context.id }),
           onDone:   { target: 'success', actions: assign({ user: ({ event }) => event.output }) },
           onError:  { target: 'error',   actions: assign({ error: ({ event }) => String(event.error) }) },
         },
         on: { CANCEL: 'idle' },
       },
       success: { on: { FETCH: 'loading' } },
       error: {
         on: {
           RETRY: { guard: 'canRetry', target: 'loading',
                    actions: assign({ retries: ({ context }) => context.retries + 1 }) },
         },
       },
     },
   });
   ```
4. **Side effects belong in `actions` and `invoke`, not React effects.** Toasts, navigation, analytics, fetches — declare them in the machine. The view becomes a pure projection of state.
5. **Replace boolean flags.** Anti-pattern: `useState` for `isLoading`, `isError`, `data`, `retrying`. Pattern: one `state.value` from the machine; the view renders by `state.matches('loading')`.
6. **Wire to React.**
   ```tsx
   const [state, send] = useMachine(userMachine, { input: { id } });
   if (state.matches('loading')) return <Skeleton />;
   if (state.matches('error'))   return <Retry onRetry={() => send({ type: 'RETRY' })} />;
   return <Profile user={state.context.user!} />;
   ```
7. **Visualize and simulate in Stately Studio.** Sync the machine, walk transitions with stakeholders, generate test paths via `@xstate/test`. Designers and engineers read the same diagram.
8. **Diagram in docs with Mermaid** for source-controlled reference:
   ```mermaid
   stateDiagram-v2
     [*] --> idle
     idle --> loading: FETCH
     loading --> success: onDone
     loading --> error: onError
     error --> loading: RETRY [canRetry]
     success --> loading: FETCH
   ```
9. **Test by paths, not implementations.** Generate test cases from the machine to cover every transition; assert UI projections per state, not internal flags.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Booleans for `isLoading`, `isError`, `isSuccess` | 8 combos; impossible states leak (loading + error) | One state machine, mutually exclusive states |
| Side effects in components (`useEffect`) | Race conditions, double-fetch, stale closures | `invoke` / `entry` actions in machine |
| Flat FSM for nested behavior | State explosion (Cartesian product) | Hierarchical + parallel regions |
| No final / no exit from `error` | Dead-end UX | Every state has at least one outgoing transition |
| Mutating context outside `assign` | Breaks immutability and devtools | Always `assign(...)` |
| Modeling at the wrong granularity | One mega-machine; unmaintainable | One machine per concern; compose via actors |
| Not visualizing | Design and eng diverge | Use Stately Studio or Mermaid in PR |

## Output Format
Deliver a **statechart spec**: Mermaid (or Stately link) diagram, state table (state → UI projection → entry/exit actions → allowed events), context shape, guards, invoked actors, and a test path matrix derived from the chart.

## Authoritative References
- https://stately.ai/docs
- https://stately.ai/docs/xstate
- https://statecharts.dev/
- https://www.sciencedirect.com/science/article/pii/0167642387900359 (Harel, Statecharts)
- https://react.dev/learn/scaling-up-with-reducer-and-context
- https://mermaid.js.org/syntax/stateDiagram.html
