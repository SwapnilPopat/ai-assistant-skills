---
name: frontend-accessibility
description: Build accessible web UIs that meet WCAG 2.2 AA using semantic HTML, ARIA only when needed, keyboard support, focus management, and accessible patterns for forms, modals, and live regions. Use when authoring or reviewing UI components and pages.
source: self
date_added: 2026-04-30
---

# Frontend Accessibility

Author UIs that work for users of assistive tech, keyboards, and varied abilities. Accessibility is a build-time concern, not a remediation pass. Pair with [qa-engineer/accessibility-testing](../../qa-engineer/accessibility-testing/) for verification.

## When to Use

- Building or reviewing any UI component or page.
- Adopting a design system or evaluating component libraries.
- Preparing for WCAG 2.2 AA / EAA / Section 508 / ADA compliance.
- Triaging issues raised by axe, screen-reader users, or audits.

## Foundations

1. **Semantic HTML first.** Use `<button>`, `<a>`, `<label>`, `<nav>`, `<main>`, `<dialog>`, `<form>`, `<table>` for what they are. ARIA is a patch, not a substitute.
2. **One reachable name** per interactive element (visible text, `aria-label`, `aria-labelledby` — pick one).
3. **Keyboard parity.** Every interaction available with a mouse must be possible with keyboard alone, in a logical order, with a visible focus indicator.
4. **Visible focus.** Never `outline: none` without an equivalent (`:focus-visible` styling that meets contrast).
5. **Color is not the only signal.** Convey state with text, icon, or shape too.
6. **Respect user preferences.** `prefers-reduced-motion`, `prefers-color-scheme`, `prefers-contrast`, OS text-size, zoom to 200%.
7. **Don't trap focus** outside of intentional modals/menus; always provide an escape (`Esc`).

## WCAG 2.2 AA Quick-Reference

| Area | Requirement |
| --- | --- |
| Contrast | Text 4.5:1 (3:1 large); UI components and graphical info 3:1 |
| Touch targets | 24x24 CSS px minimum (2.5.8) |
| Focus appearance | Not obscured (2.4.11), perceivable (2.4.13) |
| Drag operations | Provide a single-pointer alternative (2.5.7) |
| Consistent help | Help links/contact in consistent location (3.2.6) |
| Authentication | No cognitive function tests like puzzles unless alternative provided (3.3.8) |
| Redundant entry | Don't ask for info already provided in the same flow (3.3.7) |

## Component Patterns (use proven recipes)

| Pattern | Use |
| --- | --- |
| Modal/dialog | Native `<dialog>` with `showModal()` or **WAI-ARIA Authoring Practices** modal; trap focus, restore on close, label via `aria-labelledby` |
| Menu/dropdown | Disclosure (`<button aria-expanded>`) for simple; `role="menu"` only for app-style menus with arrow-key nav |
| Combobox / autocomplete | APG combobox 1.2 pattern; `aria-controls`, `aria-activedescendant` |
| Tabs | APG tabs pattern; arrow keys move, `Tab` exits |
| Tree / grid | Use only when content truly is one; otherwise prefer simpler patterns |
| Tooltip | `aria-describedby`; keyboard-triggerable on focus; dismissable with `Esc` (1.4.13) |
| Toast / live region | `role="status"` (polite) or `role="alert"` (assertive) — sparingly |
| Forms | `<label for>` association; group with `<fieldset><legend>`; errors via `aria-invalid` + `aria-describedby` linking the message |
| Skip link | First focusable element jumping to `#main-content` |

Use a vetted headless library (Radix UI, React Aria, Reach UI, Headless UI) instead of hand-rolling these.

## Forms

- Every input has a visible, programmatically-associated label.
- Required fields marked in text, not just color/asterisk.
- Inline errors: `aria-invalid="true"` on the field + `aria-describedby` pointing at the error message; focus the first error on submit.
- Auto-complete attributes (`autocomplete="email"`, `"new-password"`) for known fields.
- Don't disable the submit button on validation errors — let users submit and read the error.
- Use the right `inputmode` and `type` (`type="email"`, `inputmode="numeric"`).

## Images, Icons, Media

- Meaningful images: descriptive `alt`. Decorative: `alt=""` (empty, not missing).
- Icon-only buttons: `aria-label` describing the action.
- Complex images (charts): short `alt` + long description nearby or via `aria-describedby`.
- Video: captions (required), audio description (when info is visual-only), transcripts.
- Autoplay off; if on, muted and pause-able.

## Color & Motion

- Verify contrast at component design time (Stark, axe DevTools, Chrome DevTools).
- Don't rely on hover-only affordances on touch devices.
- Wrap non-essential animation in `@media (prefers-reduced-motion: reduce)` — disable parallax, autoplay, large transitions.

## Internationalization Basics

- `<html lang="...">` set; update on locale switch.
- `dir="rtl"` for RTL languages with logical CSS properties (`margin-inline-start`).
- Don't concatenate translated strings; use ICU MessageFormat or framework i18n with placeholders.

## Tooling

- **axe-core** (axe DevTools, `@axe-core/react`, Playwright/Cypress integration) in dev and CI.
- **Lighthouse** accessibility category as a smoke test (not sufficient alone).
- **Storybook** with `@storybook/addon-a11y` for component-level checks.
- **Manual screen-reader testing**: NVDA + Firefox/Chrome (Windows), VoiceOver + Safari (macOS/iOS), TalkBack (Android).
- **Keyboard-only walkthrough** of every flow.

## Anti-Patterns

- `<div onClick>` instead of `<button>`.
- `role="button"` on a div without keyboard handling and focusability.
- `aria-label` on elements that already have visible text (creates double announcements).
- `tabindex` greater than 0.
- Custom dropdowns/modals built without keyboard support.
- Placeholder used as the only label.
- Hiding focus outlines globally without replacement.
- Using ARIA to "fix" inaccessible markup instead of fixing the markup.
- Carousels with auto-advance, no pause control, no labels.

## Quality Gates

- Linting: `eslint-plugin-jsx-a11y` (or framework equivalent) clean.
- Automated: axe scan in CI on every page/template; zero violations on critical rules; `serious` and above must be triaged.
- Storybook a11y addon green for all components.
- Manual: keyboard-only and screen-reader smoke test for new flows; documented in PR.
- Design handoff includes: contrast verified, focus order, ARIA notes, motion considerations.
- VPAT / accessibility statement updated when scope changes.

## References

- WCAG 2.2: https://www.w3.org/TR/WCAG22/
- WAI-ARIA Authoring Practices (APG): https://www.w3.org/WAI/ARIA/apg/
- MDN Accessibility: https://developer.mozilla.org/en-US/docs/Web/Accessibility
- Inclusive Components (Heydon Pickering)
- Deque University, A11y Project checklist
