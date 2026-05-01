---
name: feedback-patterns
description: Design accessible system feedback (immediate, transient, persistent, critical) with optimistic UI and undo windows for 2026 web and mobile.
source: Nielsen Norman Group, WAI-ARIA APG, Material 3, Apple HIG
---
# Feedback Patterns
Every user action deserves a response within 100ms — feedback closes the loop between intent and outcome.

## When to Use
- Picking the right surface (inline, toast, banner, modal) for an event.
- Designing optimistic UI with rollback for mutations.
- Specifying ARIA live region politeness for dynamic content.
- Defining undo windows and toast timing for a design system.
- Coordinating multi-channel feedback (visual + haptic + audio).

## Stack Baseline (2026)
| Concern | Tool / Standard |
|---|---|
| Live announcements | `role="status"`, `role="alert"`, `aria-live="polite"`/`"assertive"` |
| Toast / snackbar | Radix Toast, sonner, Material 3 Snackbar |
| Optimistic mutations | TanStack Query 5, RSC actions, SWR |
| Haptics | `navigator.vibrate` (Android web), iOS UIImpactFeedbackGenerator |
| Motion | Framer Motion 11+, CSS Animations Level 2 |
| Accessibility | WCAG 2.2 SC 4.1.3 (Status Messages), SC 2.2.1 (Timing) |

## Prerequisites
- Toast/notification component with queue + dedupe.
- Mutation layer that supports optimistic update + rollback.
- Tokenized timings for feedback durations.

## Instructions
1. **Match feedback tier to consequence.**
   | Tier | Latency | Surface | Use for |
   |---|---|---|---|
   | Immediate | < 100ms | State change on element | Hover, focus, press |
   | Transient | 3–5s | Toast / snackbar | "Saved", "Copied", "Sent" |
   | Short-term | until next action | Inline message | Form success, list update |
   | Persistent | until dismissed | Banner | Outage, billing, beta notice |
   | Critical | blocks flow | Modal / alert dialog | Destructive confirm, payment failure |
2. **Always acknowledge within 100ms** — even if the real result is async. Examples: button enters `:active` immediately; like icon fills before the network round-trip; row appears in list optimistically.
3. **Implement optimistic UI with rollback.** TanStack Query 5:
   ```ts
   useMutation({
     mutationFn: toggleLike,
     onMutate: async (id) => {
       await qc.cancelQueries({ queryKey: ['post', id] });
       const prev = qc.getQueryData(['post', id]);
       qc.setQueryData(['post', id], (p) => ({ ...p, liked: !p.liked }));
       return { prev };
     },
     onError: (_e, id, ctx) => qc.setQueryData(['post', id], ctx.prev),
     onSettled: (_d, _e, id) => qc.invalidateQueries({ queryKey: ['post', id] }),
   });
   ```
4. **Wire ARIA live regions correctly.** Pick politeness by interruption cost:
   ```html
   <!-- Non-urgent: "Draft saved" -->
   <div role="status" aria-live="polite" aria-atomic="true" class="sr-only">
     Draft saved at 3:42 PM
   </div>
   <!-- Urgent: validation failure or system error -->
   <div role="alert">Payment declined. Try a different card.</div>
   ```
   The live region must exist in the DOM **before** content is injected, otherwise SR users miss it.
5. **Replace "Are you sure?" with undo.** For reversible actions, act immediately + show a toast with `Undo` for 5–10s. Reserve modal confirmation for irreversible, high-stakes actions (delete account, send money).
   ```tsx
   toast("Email moved to Trash", {
     action: { label: "Undo", onClick: () => restore(id) },
     duration: 8000,
   });
   ```
6. **Toast queue rules.** Max 1 toast visible at a time on mobile, ≤ 3 on desktop; deduplicate by message+id; pause auto-dismiss on hover/focus (SC 2.2.1); never auto-dismiss errors.
7. **Multi-channel feedback (mobile-first).** Pair visual with haptic for important success (light impact) or error (warning notification). Sound is opt-in only — respect system mute. Never use audio as the only feedback channel.
8. **Accessible non-color cues.** Success/warning/error must include icon + text + ARIA role, not color alone. Provide focus-visible ring on every interactive element.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Toast as the only signal of success | Easily missed; not announced if `aria-live` missing | Pair with inline state change |
| `aria-live` region added *after* the message | SR doesn't announce late-mounted regions | Mount empty live region at app shell |
| Auto-dismissing error toasts | Users miss critical info; SC 2.2.1 risk | Errors persist until dismissed |
| Optimistic UI without rollback | Stale UI lies to user when request fails | Snapshot + revert in `onError` |
| Modal confirm for low-risk actions | Habituation, friction, lost productivity | Undo toast pattern |
| Color-only success/error | Fails 1.4.1 Use of Color | Icon + text + role |
| Stacking 5+ toasts | Overwhelms, blocks UI | Cap queue + dedupe |

## Output Format
Deliver a **feedback matrix**: action → expected latency → surface → ARIA role → duration → undo strategy → haptic/sound → telemetry. Include a state diagram for optimistic mutations (idle → optimistic → confirmed | rolled-back).

## Authoritative References
- https://www.nngroup.com/articles/response-times-3-important-limits/
- https://www.w3.org/WAI/WCAG22/Understanding/status-messages.html
- https://www.w3.org/WAI/ARIA/apg/patterns/alert/
- https://m3.material.io/components/snackbar/overview
- https://developer.apple.com/design/human-interface-guidelines/feedback
- https://tanstack.com/query/latest/docs/framework/react/guides/optimistic-updates
- https://www.refactoringui.com/
