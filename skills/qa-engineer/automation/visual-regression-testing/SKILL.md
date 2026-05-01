---
name: visual-regression-testing
description: Capture and diff component/page screenshots with Playwright, Chromatic, Percy, or Lost Pixel to catch unintended UI changes across browsers, themes, and viewports. Use to lock down design-system components and critical pages.
source: self
date_added: 2026-04-30
---

# Visual Regression Testing

Pixel diffs catch CSS/asset regressions that DOM assertions miss — if you control flake from animation, fonts, and rendering variance.

## Stack Baseline (2026)

| Tool | Best for |
| --- | --- |
| Playwright `toHaveScreenshot()` | Self-hosted, free, multi-browser, masking, threshold per call |
| Chromatic | Storybook-driven, parallel cloud, UI review workflow, Figma integration |
| Percy (BrowserStack) | SaaS, multi-browser, responsive |
| Lost Pixel | Self-hosted OSS, Storybook + page captures |
| Applitools Eyes | AI "visual locator", layout-mode comparisons |
| Reg-suit | OSS, hostable on S3/GCS |

## Where to Apply

- Design system components (highest ROI — reused everywhere).
- Top 20 pages by traffic / revenue.
- Email templates (Litmus / Email-on-Acid).
- Print/export views (PDF rendering).

Do **not** use as a substitute for a11y/functional tests; pixel parity ≠ correctness.

## Determinism Checklist

- Lock fonts (self-host or wait for `document.fonts.ready`).
- Disable animations (`prefers-reduced-motion: reduce` + CSS override).
- Mask volatile regions (timestamps, avatars, ads) with locator masks.
- Pin browser version (Playwright bundles its own).
- Pin OS rendering: run on Linux containers in CI; macOS-only baselines drift.
- Wait for network idle + custom "app ready" signal.
- Use deterministic seeds for any random data.

## Playwright Example

```ts
test('Button primary', async ({ page }) => {
  await page.goto('/storybook/?path=/story/button--primary');
  await page.evaluate(() => document.fonts.ready);
  await expect(page).toHaveScreenshot('button-primary.png', {
    maxDiffPixelRatio: 0.001,
    mask: [page.locator('[data-testid=timestamp]')],
    animations: 'disabled',
  });
});
```

## Workflow

1. Author/update story or page.
2. Run locally; review diff in HTML report.
3. Commit baselines deliberately (PR title: "chore(visual): update Button baselines").
4. CI re-runs; fails on unreviewed diff.
5. Reviewer approves visual change in PR (Chromatic UI or attached diff images).

## Cross-Cutting Coverage

- Viewports: 360, 768, 1280, 1920 — a representative sample, not every breakpoint.
- Themes: light, dark, high-contrast.
- Locales: at minimum LTR + RTL + a long-string locale (de-DE, ja-JP).
- States: default, hover, focus, disabled, error, loading, empty, populated.

## Common Pitfalls

| Pitfall | Avoidance |
| --- | --- |
| Baselines built on macOS, CI is Linux | Generate baselines in CI |
| Tests flake on dynamic content | Mask or stub at app level |
| Hundreds of full-page snapshots | Component-level focus; pages only for layout regressions |
| Threshold cranked to 5% to stop flakes | Fix the source of flake; keep threshold tight |
| No review workflow | Use Chromatic/Percy review UI or PR-attached HTML report |

## References

- Playwright visual comparisons — https://playwright.dev/docs/test-snapshots
- Chromatic docs — https://www.chromatic.com/docs/
- Percy — https://percy.io/
- Lost Pixel — https://lost-pixel.com/
- Storybook 8 testing — https://storybook.js.org/docs/writing-tests
