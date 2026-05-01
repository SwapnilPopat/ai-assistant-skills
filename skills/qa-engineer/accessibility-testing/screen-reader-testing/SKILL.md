---
name: screen-reader-testing
description: Test web and native UI with NVDA, JAWS, VoiceOver, and TalkBack — covering reading, forms, live regions, and composite widgets. Use when validating ARIA, dynamic UI, and AT-specific bugs.
source: self
date_added: 2026-05-01
---

# Screen Reader Testing

A repeatable session protocol and bug-recipe library for validating that screen readers announce **what users need to know, when they need to know it** — not more, not less.

## Stack Baseline (2026)

| Reader | Platform | Browser | Notes |
| --- | --- | --- | --- |
| **NVDA 2025.x** | Windows | Firefox + Chrome | De-facto OSS standard; required for enterprise |
| **JAWS 2025** | Windows | Chrome | Most-used commercial; check `aria-pressed`, `details`/`summary` |
| **VoiceOver** | macOS 15 / iOS 18 | Safari | Default on Apple; rotor & gestures matter |
| **TalkBack** | Android 15 | Chrome | Linear navigation + swipe; explore-by-touch |
| **Narrator** | Windows 11 24H2 | Edge | Bundled; not enterprise default |

| Tooling |  |
| --- | --- |
| Recording | OBS / Camtasia + system audio |
| Capture transcript | NVDA "Speech Viewer", JAWS "Speech History" |
| Automation aids | Guidepup (Node, NVDA + VoiceOver), AssistiveCloud, BrowserStack AT cloud |

## When to Use

- Verifying a new ARIA pattern or custom widget.
- Triaging "screen reader doesn't announce X" bugs.
- Pre-release evidence for VPAT/ACR (per AT smoke matrix).
- Validating live regions, toasts, dialogs, and async UI.

## Session Setup

1. Set the reader's verbosity to **default** (not "all"). Real users don't run on max.
2. Speech rate ~ 350 wpm to mimic experienced users (slow down only when investigating a specific announcement).
3. Capture the speech history for evidence.
4. Disable browser auto-translate; pin browser language to UI language.

## Core Test Recipes

### 1. Page reading

- `H` (NVDA/JAWS) / VO+Cmd+H — heading navigation. Expect logical h1→h2→h3 outline.
- `D` (NVDA/JAWS) / VO+U "Landmarks" — banner, navigation, main, complementary, contentinfo.
- `K` — links list. Each link has unique, meaningful text (no "click here").
- `F` — form fields list. Each has a label.
- Read the title bar — page `<title>` should describe the page (2.4.2).

### 2. Forms

- Tab to each control. Reader announces **label + role + state + required + description + error**.
- Submit invalid form — error summary at top, errors associated via `aria-describedby`, focus moves to first invalid field (3.3.1, 3.3.3).
- Required fields announced as "required" (use HTML `required`, not just `*`).

### 3. Dynamic content / live regions

- `aria-live="polite"` for non-urgent (toasts, validation).
- `aria-live="assertive"` only for true urgency (errors blocking submit). Test that NVDA and JAWS actually announce — they often miss the **first** mutation if the live region is added at runtime.
- Render the `aria-live` container at page load; only mutate its text.

### 4. Dialogs

- On open: focus moves into dialog; reader announces role + accessible name + (often) first content.
- Tab cycles within dialog only.
- Esc closes; focus returns to trigger.
- VoiceOver iOS: dialog should have `aria-modal="true"` so swipe is constrained.

### 5. Composite widgets (APG patterns)

Walk the APG keyboard table and confirm announcements:

- **Combobox**: collapsed/expanded state, current option ("United States, 1 of 200, selected").
- **Tabs**: "Tab, Settings, selected, 2 of 4".
- **Tree**: "Node, expanded, level 2, 3 of 8".
- **Grid**: row/column position; column header re-announced when crossing columns.

### 6. Tables

- `T` cycles tables. Headers (`<th scope>`) announced when entering cells.
- For complex tables use `headers`/`id` association.

### 7. Images / icons

- Meaningful `<img>` has `alt` describing **purpose**.
- Decorative images use `alt=""` (empty, not missing).
- Icon buttons have `aria-label`; visually hidden text is OK (`<span class="sr-only">`).

## Mobile (TalkBack / VoiceOver iOS)

- Swipe right/left navigates linearly; double-tap activates.
- Custom touch widgets need `accessibilityLabel`, `accessibilityRole`, `accessibilityState` (RN/Flutter/SwiftUI/Compose all expose these).
- Do not block the system rotor / explore-by-touch.

## Automation Sample (Guidepup + NVDA)

```ts
import { nvda } from '@guidepup/guidepup';
import { test, expect } from '@playwright/test';

test('combobox announces state changes', async ({ page }) => {
  await nvda.start();
  await page.goto('/signup');
  await page.getByLabel('Country').focus();
  await nvda.press('Down');
  await nvda.press('Down');
  const phrases = await nvda.spokenPhraseLog();
  expect(phrases.join(' ')).toContain('Germany');
  expect(phrases.join(' ')).toContain('expanded');
  await nvda.stop();
});
```

## Common Pitfalls

| Pitfall | Fix |
| --- | --- |
| Live region created at runtime — first message lost | Render container at load; mutate text only |
| `aria-live="assertive"` everywhere | Reserve for true urgency; default to `polite` |
| Toast disappears before reader finishes | Persist until announced or user-dismissed |
| Custom button without state announcement | Add `aria-pressed` / `aria-expanded` and update on toggle |
| Visually hidden text using `display: none` | Use `.sr-only` (clip + position absolute); `display:none` removes from AT |
| Reading order broken by CSS `order` / grid placement | Match DOM order to reading order; CSS only for visual |
| Skipping JAWS testing | JAWS still ~50% of enterprise users; behavior diverges from NVDA |
| Ignoring TalkBack | Android share is dominant globally; swipe-only flow exposes traps |

## Output Format

```
Reader: NVDA 2025.1 / Firefox 130
Page: /checkout
Headings: h1 → h2 → h2 ✅
Landmarks: banner, main, contentinfo ✅
Forms: 6/6 fields labeled; required announced; errors associated ✅
Dialogs: confirm-order: focus ✅, trap ✅, esc ✅
Live regions: order-status (polite) — announced on first change ✅
Custom widgets:
  - PaymentMethod tablist (APG): keys ✅, position-in-set ✅
Issues:
  1. [Critical] Address autocomplete options not announced (combobox missing aria-activedescendant)
  2. [Moderate] "Place order" lacks pressed state during loading
```

## References

- WAI — Designing for Web Accessibility: <https://www.w3.org/WAI/tips/>
- ARIA Authoring Practices Guide: <https://www.w3.org/WAI/ARIA/apg/>
- WebAIM Screen Reader Survey (annual): <https://webaim.org/projects/screenreadersurvey/>
- NVDA User Guide: <https://www.nvaccess.org/files/nvda/documentation/userGuide.html>
- Guidepup: <https://www.guidepup.dev/>
- Apple Accessibility (VoiceOver gestures): <https://support.apple.com/guide/iphone/voiceover-gestures-iph3e2e2329/ios>
