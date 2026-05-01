---
name: micro-interaction-spec
description: Specify micro-interactions with Saffer's trigger/rules/feedback/loop framework, performance budget, and accessible motion (2026).
source: Dan Saffer (Microinteractions), Material 3, Apple HIG, WCAG 2.2
---
# Micro-Interaction Spec
Micro-interactions are the personality of the product — each one is a contract between trigger, rule, and feedback that ships with measurable budgets.

## When to Use
- Documenting a single interaction (toggle, like, pull-to-refresh, copy button) for engineering hand-off.
- Adding a micro-interaction to a design system.
- Auditing inconsistent motion across components.
- Prototyping behavior in Figma, Framer, or Rive before code.
- Defining acceptance criteria for QA.

## Stack Baseline (2026)
| Concern | Tool / Standard |
|---|---|
| Framework | Dan Saffer's Trigger → Rules → Feedback → Loops & Modes |
| Web motion | Framer Motion 11+, Motion One, CSS Animations Level 2, View Transitions API |
| Vector / character | Lottie (dotLottie 1.0), Rive |
| Prototyping | Figma (Smart Animate, Variables), Framer, Rive, ProtoPie |
| Tokens | Duration + easing as CSS custom properties / design tokens |
| Accessibility | `prefers-reduced-motion`, WCAG 2.2 SC 2.3.3 |
| Perf budget | GPU-only props (`transform`, `opacity`, `filter`); ≤ 16ms/frame |

## Prerequisites
- Motion tokens published in the design system.
- A spec template stored alongside component docs.
- Performance budget agreed with engineering.

## Instructions
1. **Define the Trigger.** Manual (`click`, `hover`, `focus`, `pointerdown`, `swipe`) or system (`network response`, `timer`, `threshold reached`). Include the event name and the conditions under which it fires.
2. **Define the Rules.** What is and isn't allowed: state preconditions, guards, idempotency, what happens on repeat trigger mid-animation (queue, restart, ignore, reverse). Include error branches.
3. **Define the Feedback.** Per channel:
   - Visual: properties (`transform`, `opacity`, color token), keyframes, easing, duration.
   - Motion: entrance/active/exit phases.
   - Audio: optional, opt-in only.
   - Haptic: light / medium / warning impact, mobile only.
   - Screen reader: live region politeness, announcement text.
4. **Define Loops & Modes.** First-time vs repeat (e.g., onboarding coach mark fires once); state-dependent variations (dark mode, RTL, reduced motion); idle/active/disabled mode behaviors.
5. **Author the spec from a template.**
   ```md
   ## Like Button
   **Trigger**: `pointerup` on button (PointerEvent.isPrimary)
   **Rules**: only when authenticated; debounce 300ms; optimistic toggle; rollback on 4xx/5xx
   **Feedback**:
     - Visual: heart scale 1 → 1.2 → 1 over 200ms `cubic-bezier(0.4,0,0.2,1)`; fill color → `--color-accent`
     - Particles: 6 hearts, stagger 20ms, fade out 400ms (skip if reduced-motion)
     - Haptic: `light` impact on iOS; `navigator.vibrate(10)` on Android
     - SR: `<span role="status">Liked</span>` (polite)
   **Loops/Modes**: first-ever like adds confetti once; in dark mode use `--color-accent-on-dark`; reduced-motion → fill only, no scale or particles
   **Perf budget**: ≤ 1 paint, ≤ 16ms/frame, GPU-only
   ```
6. **Implement on GPU-only properties.** Animate `transform`, `opacity`, `filter`. Reserve `will-change` for the duration of the animation, then clear:
   ```ts
   el.style.willChange = 'transform';
   el.addEventListener('animationend', () => (el.style.willChange = ''), { once: true });
   ```
7. **Prototype before code.** Build behavior in Figma (Smart Animate + Variables), Rive (state machine + listeners), or Framer to validate timing with stakeholders. Export tokens, not pixel values.
8. **Reduced-motion variant is mandatory.** Strip movement; keep state change (color, opacity). Document the variant in the same spec — never as an afterthought.
9. **QA checklist per spec.** Trigger fires correctly, rules guard expected cases, feedback timings within budget, reduced-motion variant verified, SR announcement heard, no jank on mid-tier mobile.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Spec without rules section | Edge cases (rapid re-trigger, error branch) hit production | Always include guards & error path |
| Animating layout properties | Jank, dropped frames | Restrict to transform/opacity/filter |
| Per-component magic numbers | Inconsistent feel, drift | Reference motion tokens |
| No reduced-motion variant | SC 2.3.3 risk; vestibular harm | Specify a static-state alternative |
| Decorative-only motion | Distracts, inflates bundle | Tie every motion to a UX purpose |
| Audio without opt-in | Annoys; fails in muted contexts | Default off; respect system mute |
| Lottie/Rive files > 100KB on critical path | Slows TTI | Lazy load, dotLottie compression |

## Output Format
Produce a **micro-interaction spec card** per interaction with sections: Trigger, Rules, Feedback (visual/motion/audio/haptic/SR), Loops & Modes, Reduced-motion variant, Perf budget, QA checklist, telemetry event.

## Authoritative References
- https://www.oreilly.com/library/view/microinteractions/9781449338145/ (Saffer)
- https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_animations
- https://developer.mozilla.org/en-US/docs/Web/API/View_Transitions_API
- https://m3.material.io/styles/motion/overview
- https://developer.apple.com/design/human-interface-guidelines/motion
- https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html
- https://rive.app/docs/
