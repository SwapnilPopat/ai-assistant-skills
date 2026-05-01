---
name: gesture-patterns
description: Design discoverable, accessible gestures for touch and pointer with proper hit targets, conflict resolution, and non-gesture alternatives (2026).
source: Apple HIG, Material 3, WCAG 2.2, W3C Pointer Events
---
# Gesture Patterns
Gestures are accelerators, never the only path — every action must also be reachable by tap, key, and assistive tech.

## When to Use
- Designing swipe-to-action lists, drawers, carousels, or canvas surfaces.
- Specifying touch targets and hit-slop in a design system.
- Resolving scroll-vs-swipe or tap-vs-long-press conflicts.
- Adding accessible alternatives for switch / voice / keyboard control.
- Bridging hover-only patterns to touch.

## Stack Baseline (2026)
| Concern | Tool / Standard |
|---|---|
| Web input model | W3C Pointer Events Level 3 (unify mouse/touch/pen) |
| Touch target sizes | iOS HIG 44×44pt, Material 48×48dp, WCAG 2.2 SC 2.5.8 (24×24 CSS px min) |
| Gesture libs (web) | use-gesture (React), Framer Motion drag, Hammer.js (legacy) |
| Native | iOS UIGestureRecognizer, Android GestureDetector / Compose `pointerInput` |
| Accessibility | WCAG 2.2 SC 2.5.1 (Pointer Gestures), SC 2.5.7 (Dragging Movements), Switch Control, VoiceOver Rotor |
| Hover detection | CSS `@media (hover: hover) and (pointer: fine)` |

## Prerequisites
- Audit of every gesture in the product with its non-gesture twin.
- Pointer Events used (not legacy `touchstart`/`mousedown`) for unified handling.
- Hit-target tokens in the design system.

## Instructions
1. **Use Pointer Events, not touch/mouse split.** One handler covers all input types and handles pen/stylus correctly.
   ```ts
   el.addEventListener('pointerdown', onDown);
   el.addEventListener('pointermove', onMove);
   el.addEventListener('pointerup', onUp);
   el.setPointerCapture(e.pointerId); // keep events on element during drag
   ```
2. **Honor minimum hit targets.** 44×44pt (iOS), 48×48dp (Material), 24×24 CSS px (WCAG 2.2 SC 2.5.8). Use padding or `::before` hit-slop, not `transform: scale`. Adjacent targets need ≥ 8px gap.
3. **Provide a non-gesture alternative for every gesture (SC 2.5.1).** Swipe-to-delete also exposes an explicit Delete button via long-press menu or row-end action; pinch-zoom pairs with `+` / `−` controls.
4. **Provide a non-dragging alternative for every drag (SC 2.5.7).** Slider has `±` buttons and arrow-key support; reorder list has "Move up/down" in a menu and keyboard `Space + Arrow`.
5. **Set thresholds to avoid accidental triggers.**
   - Tap vs drag: movement < 8px within 250ms = tap.
   - Long-press: 500ms hold, < 8px movement.
   - Swipe: > 50px or > 0.3 px/ms velocity in primary axis.
   - Direction lock: lock to dominant axis after first 10px to disambiguate scroll vs horizontal swipe.
6. **Resolve conflicts with `touch-action`.** Tell the browser what you handle; everything else stays native (scroll, pinch-zoom, back-swipe).
   ```css
   .horizontal-carousel { touch-action: pan-y; }   /* we handle horizontal */
   .canvas { touch-action: none; }                  /* we handle all */
   ```
   Never block system gestures (iOS edge-back, Android nav).
7. **Bridge hover-only patterns to touch.** Tooltips/menus that appear on `:hover` must also open on focus and on tap. Detect capability:
   ```css
   @media (hover: none) {
     .tooltip-trigger:focus-visible + .tooltip { display: block; }
   }
   ```
8. **Always provide gesture feedback.** Show start (highlight), progress (rubber-band, snap-point hints), commit (haptic + visual), and cancel (return-to-rest animation). Reduced-motion: keep the state change, drop the spring.
9. **Discoverability.** First-run coachmark or persistent affordance (chevron, peek). Never hide a critical action behind an undocumented gesture.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Swipe-only delete with no button | Fails SC 2.5.1; invisible to keyboard / SR users | Add explicit action in row menu |
| Hover-only tooltip | Inaccessible on touch and keyboard | Open on focus + tap; SC 1.4.13 |
| Touch targets < 24 CSS px | SC 2.5.8 violation; mis-taps | Use padding / hit-slop |
| Listening to `touchstart` only | Misses pen, broken on hybrid devices | Use Pointer Events |
| Blocking page scroll inside a draggable | Users trapped, can't scroll past component | Use `touch-action: pan-y` and direction lock |
| Custom back-swipe overriding system gesture | Conflicts with iOS/Android nav | Reserve screen-edge zones |
| 200ms long-press threshold | Triggers on accidental holds | 500ms minimum |

## Output Format
Produce a **gesture spec** per surface: gesture name, trigger threshold (distance/time/velocity), `touch-action` value, visual feedback states, haptic, non-gesture alternative, keyboard equivalent, ARIA role, telemetry event.

## Authoritative References
- https://developer.mozilla.org/en-US/docs/Web/API/Pointer_events
- https://developer.mozilla.org/en-US/docs/Web/CSS/touch-action
- https://www.w3.org/WAI/WCAG22/Understanding/pointer-gestures.html
- https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements.html
- https://developer.apple.com/design/human-interface-guidelines/gestures
- https://m3.material.io/foundations/interaction/gestures
- https://use-gesture.netlify.app/
