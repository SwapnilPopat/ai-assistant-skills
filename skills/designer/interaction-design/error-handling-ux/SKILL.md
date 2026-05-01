---
name: error-handling-ux
description: Design error prevention, validation, recovery, and offline experiences with accessible messaging and zero data loss (2026).
source: Nielsen Norman Group, WCAG 2.2, WAI-ARIA APG
---
# Error Handling UX
The best error message is the one the user never sees: prevent, then recover, then forgive.

## When to Use
- Designing form validation, destructive actions, or multi-step flows.
- Specifying network/API failure behavior (4xx vs 5xx, offline, timeout).
- Auditing copy tone or accessibility of existing error states.
- Defining auto-save / data-loss prevention strategy.
- Mapping error severity to UI affordance (inline, toast, modal, page).

## Stack Baseline (2026)
| Concern | Tool / Standard |
|---|---|
| Live announcements | ARIA `role="alert"`, `aria-live="assertive"`, `aria-live="polite"` |
| Field validation | Constraint Validation API, `aria-invalid`, `aria-describedby` |
| Offline / sync | Service Worker, Background Sync, IndexedDB queue |
| Retry semantics | Exponential backoff w/ jitter, idempotency keys |
| Accessibility | WCAG 2.2 SC 3.3.1 (Error Identification), 3.3.3 (Suggestion), 3.3.4 (Prevention), 3.3.7 (Redundant Entry) |
| Copy guidance | Plain-language, no blame, action-oriented |

## Prerequisites
- Mapped failure modes per surface (validation, network, permission, conflict, server).
- Logging/observability so designed errors map to real events.
- Content style guide entry for error tone.

## Instructions
1. **Apply the hierarchy: prevent → recover → forgive.**
   - *Prevent*: constrained inputs (date picker over free text), smart defaults, disable destructive actions until safe, confirmation only for irreversible actions.
   - *Recover*: never destroy user input; offer one-tap retry; auto-retry transient (5xx, network) with backoff + jitter and an idempotency key.
   - *Forgive*: undo windows (5–10s) instead of "Are you sure?"; soft-delete with restore.
2. **Time validation correctly.** Validate **on blur** for novel input (email, password). After the first error, switch that field to **on-change** so the user sees the error clear in real time. Never validate on every keystroke from the start — it punishes users mid-typing.
3. **Write the message: What + Why + Next.** Three sentences max, second-person, no codes.
   - ❌ "Error 422: validation_failed"
   - ✅ "We couldn't save your address. The ZIP code must be 5 digits. Update it and try again."
4. **Wire ARIA correctly for screen readers.**
   ```html
   <label for="email">Work email</label>
   <input id="email" type="email" required
          aria-invalid="true" aria-describedby="email-err" />
   <p id="email-err" role="alert">
     Enter a valid email address, like name@company.com.
   </p>
   ```
   Form-submit summary uses `role="alert"` once, then focus the first invalid field.
5. **Differentiate severity → affordance.**
   | Severity | Example | Surface |
   |---|---|---|
   | Info | "Draft saved" | `aria-live="polite"` toast |
   | Warning | "Leaving discards changes" | Inline banner |
   | Error (recoverable) | Field validation | Inline + `role="alert"` |
   | Error (blocking) | Payment declined | Modal w/ next steps |
   | Critical (system) | 5xx outage | Full-page w/ status link |
6. **Map HTTP class to UX.**
   | Class | Cause | Pattern |
   |---|---|---|
   | 400 / 422 | Bad input | Inline field error, focus first invalid |
   | 401 / 403 | Auth/permission | Explain access + recovery path (re-login, request access) |
   | 404 | Missing resource | Empty-state w/ search/back, never raw stack |
   | 409 | Conflict | Show diff, let user choose merge / overwrite |
   | 429 | Rate limit | Show retry-after, disable submit until then |
   | 5xx | Server | Auto-retry 2x w/ backoff, then user-initiated retry + status link |
   | Network offline | No connection | Queue mutation locally, banner "You're offline — we'll sync" |
7. **Prevent data loss.** Auto-save drafts every 5–10s to local storage; warn on unload only when there are unsaved changes; persist form state across 401 → re-auth → return; restore queued mutations on reconnect via Background Sync.
8. **Offline pattern.** Detect with `navigator.onLine` + heartbeat; switch UI to read-only or queued-write mode; surface a persistent banner with sync status; reconcile conflicts on reconnect.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Validating on every keystroke from first character | Users see errors before they finish typing | Validate on blur, then on-change after first error |
| Clearing the form on submit failure | Forces re-entry; SC 3.3.7 violation | Preserve all input; mark only invalid fields |
| Color-only error indication | Fails SC 1.4.1; invisible to colorblind users | Add icon + text + `aria-invalid` |
| Generic "Something went wrong" | No path forward; erodes trust | Name the cause and the next action |
| Confirm dialog for every delete | Habituation, training users to click "OK" | Soft-delete + undo toast |
| `aria-live` on toasts containing errors | Often too quiet; missed by AT users | Use `role="alert"` for blocking errors |
| Auto-retrying non-idempotent POSTs | Duplicate orders/charges | Require idempotency key before retry |

## Output Format
Produce an **error matrix**: rows = failure modes, columns = trigger, detection point, message (What/Why/Next), severity, surface, ARIA wiring, retry strategy, telemetry event. Include offline and conflict flows.

## Authoritative References
- https://www.nngroup.com/articles/error-message-guidelines/
- https://www.w3.org/WAI/WCAG22/Understanding/error-identification.html
- https://www.w3.org/WAI/ARIA/apg/patterns/alert/
- https://developer.mozilla.org/en-US/docs/Web/API/Background_Sync_API
- https://developer.mozilla.org/en-US/docs/Web/HTML/Constraint_validation
- https://www.refactoringui.com/
