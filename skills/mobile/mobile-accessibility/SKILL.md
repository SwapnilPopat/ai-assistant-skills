---
name: mobile-accessibility
description: Mobile accessibility engineering for Android (TalkBack), iOS (VoiceOver), Flutter, and React Native, covering WCAG 2.2 AA, platform a11y APIs, dynamic type, contrast, gestures, and testing. Use when designing, building, reviewing, or auditing accessibility on mobile.
source: self
---

# Mobile Accessibility

Practical, platform-aware accessibility for mobile apps. Targets WCAG 2.2 AA plus platform-specific best practices.

## When to Use

- Designing or reviewing UI on iOS, Android, Flutter, or React Native
- Auditing an existing app for a11y compliance or App Store/Play Store policy issues
- Building forms, lists, media players, or custom controls that need a11y semantics
- Setting up automated and manual a11y testing in CI

## Standards

- **WCAG 2.2 AA** as the baseline; aim for AAA on critical flows where feasible.
- **Apple Human Interface Guidelines — Accessibility** (iOS).
- **Android Accessibility Guidelines** and Material 3 a11y guidance.
- **EN 301 549** and regional regulations (ADA, EAA, AODA) where applicable.

## Universal Rules

1. Every actionable element has a clear, localized accessible name and a meaningful role.
2. Touch targets are at least 44x44pt (iOS) / 48x48dp (Android); spacing prevents accidental taps.
3. Color is never the sole carrier of meaning; pair with icon, text, or shape.
4. Text contrast meets 4.5:1 (normal) / 3:1 (large) against its background; non-text UI meets 3:1.
5. Respect user text size (Dynamic Type / Font scale) up to at least 200%; layouts must not clip or break.
6. Respect Reduce Motion, Reduce Transparency, Bold Text, and Increase Contrast settings.
7. All gestures have a non-gesture alternative (button, menu, or rotor/custom action).
8. State changes (loading, error, success) are announced to screen readers.

## Platform: iOS (VoiceOver)

- Use semantic SwiftUI modifiers: `.accessibilityLabel`, `.accessibilityHint`, `.accessibilityValue`, `.accessibilityAddTraits`.
- Group related elements with `.accessibilityElement(children: .combine)` to avoid noisy navigation.
- Provide `.accessibilityCustomActions` for swipe-only or long-press-only behaviors.
- Use `.accessibilityRotor` to expose lists of like items (headings, links, posts) to the rotor.
- Announce dynamic changes with `AccessibilityNotification.Announcement(...).post()` or `UIAccessibility.post(notification:argument:)`.
- Support Dynamic Type with `.font(.body)` (not fixed point sizes); test at AX5 size.
- Honor `@Environment(\.accessibilityReduceMotion)` and `\.accessibilityReduceTransparency`.
- Make custom controls focusable and provide `accessibilityTraits` (`.button`, `.header`, `.adjustable`).
- Test with VoiceOver, Voice Control, Switch Control, and Full Keyboard Access.

## Platform: Android (TalkBack)

- Compose: use `Modifier.semantics { ... }` with `contentDescription`, `role`, `stateDescription`, `liveRegion`.
- Provide `contentDescription = null` for purely decorative images; never leave it unset.
- Merge descendants with `Modifier.semantics(mergeDescendants = true) { }` for compound widgets.
- Provide custom actions via `customActions` semantics for swipe/long-press-only behaviors.
- Honor system font scale (`fontScale`) — use `sp` for text, `dp` for layout; test at 200% scale.
- Respect Reduce Animations (`Settings.Global.ANIMATOR_DURATION_SCALE`) and provide reduced motion variants.
- Ensure focus order matches visual order; use `Modifier.focusProperties` if needed.
- Run Accessibility Scanner on every screen; fix all critical and serious findings.
- Test with TalkBack, Switch Access, Voice Access, and external keyboard.

## Platform: Flutter

- Wrap interactive widgets with `Semantics(label:, hint:, button: true, ...)`; or rely on widgets that already provide semantics (`ElevatedButton`, `IconButton`).
- Use `ExcludeSemantics` and `MergeSemantics` deliberately to control the tree TalkBack/VoiceOver sees.
- Provide `tooltip:` on icon-only buttons; ensure it doubles as the a11y label where appropriate.
- Honor `MediaQuery.textScalerOf(context)` for type scaling; avoid hard-coded font sizes.
- Honor `MediaQuery.disableAnimations` and `MediaQuery.boldTextOverride`.
- Test with the Flutter `accessibility` and `golden_toolkit` packages plus the platform screen readers.

## Platform: React Native

- Use `accessible`, `accessibilityLabel`, `accessibilityHint`, `accessibilityRole`, `accessibilityState`, `accessibilityValue`.
- Use `accessibilityActions` + `onAccessibilityAction` for custom screen-reader actions.
- Announce changes with `AccessibilityInfo.announceForAccessibility(...)` and listen to `AccessibilityInfo` events (`reduceMotionChanged`, `screenReaderChanged`).
- Use `PixelRatio.getFontScale()` and respect it; avoid `allowFontScaling={false}`.
- Ensure focus order with `accessibilityElementsHidden` (iOS) and `importantForAccessibility` (Android).
- Test with TalkBack, VoiceOver, and the platform a11y inspectors — not just `react-native-a11y` lint.

## Forms & Inputs

- Every input has a visible label associated with the field; the screen reader reads label + value + state.
- Show errors textually, not just by color; announce them when they appear.
- Use the correct keyboard type, autocomplete, and content type hints (`textContentType`, `autofillHints`).
- Group related inputs (address, name) with semantic containers; provide a logical focus order.
- Avoid placeholder-only labels — they disappear on input and confuse screen readers.

## Media

- Provide captions and transcripts for video; audio descriptions where dialogue is insufficient.
- Pause autoplay video when Reduce Motion is enabled; do not autoplay with sound.
- Provide a non-animated thumbnail and let users opt into motion.
- For audio-only content, expose playback controls with proper roles and states.

## Testing

- **Manual:** run every release through TalkBack and VoiceOver on a real device. Navigate end-to-end without looking.
- **Automated:**
  - Android: Espresso + AccessibilityChecks, Accessibility Scanner, Compose `assertHasClickAction()`/`assertContentDescription()`.
  - iOS: XCUITest with `XCTAttachment` snapshots; the Accessibility Inspector audit; XCUIElement queries by label.
  - Flutter: `expect(semantics, includesNodeWith(label: ...))`; golden tests across text scales.
  - React Native: `@testing-library/react-native` with role/label queries; `axe`-style linting with caveats.
- **CI gates:** at minimum, run an a11y check on key screens and fail builds on critical issues.
- **Audit:** quarterly full audit by someone outside the feature team; track findings to closure.

## Anti-Patterns

- Icon-only buttons without `accessibilityLabel` / `contentDescription`
- Placeholder text used as the only label
- Color-only error/success indication
- Disabling font scaling (`allowFontScaling={false}`, fixed-point fonts)
- Custom gestures with no alternative path
- Toast/snackbar that flashes too briefly for screen-reader users to hear
- Modal dialogs that do not trap focus
- Treating Lighthouse/lint results as proof of a11y — they catch < 30% of issues

## Review Checklist

- [ ] All interactive elements have localized accessible names and correct roles
- [ ] Touch targets meet platform minimums (44pt iOS / 48dp Android)
- [ ] Contrast verified against WCAG AA on all states (default, hover/pressed, disabled)
- [ ] Layout supports 200% text scale without clipping or overlap
- [ ] Reduce Motion, Reduce Transparency, and Bold Text are honored
- [ ] Every gesture has a non-gesture alternative
- [ ] Dynamic content changes are announced
- [ ] Manually tested with the platform screen reader on at least one real device per platform
