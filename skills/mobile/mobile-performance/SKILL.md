---
name: mobile-performance
description: Performance engineering for mobile apps across Android, iOS, Flutter, and React Native. Use when measuring or improving startup time, frame rate, jank, memory, battery, network, and app size on real devices.
source: self
---

# Mobile Performance

Cross-platform mobile performance playbook. Use alongside framework-specific skills for tool-specific details.

## When to Use

- Diagnosing slow startup, jank, ANRs/hangs, OOM crashes, or battery drain
- Setting performance budgets for a new mobile app or major release
- Reviewing PRs that affect lists, animations, image loading, or background work
- Establishing CI performance gates and regression detection

## Core Budgets (Mid-Range Devices)

- **Cold start (TTID):** < 1.5s on Android mid-range, < 1.0s on iPhone 12-class
- **Cold start (TTFD / fully drawn):** < 2.5s on Android, < 2.0s on iOS
- **Warm start:** < 600ms
- **Frame budget:** 16.6ms (60Hz) / 8.3ms (120Hz); jank-free p95
- **Scroll FPS p95:** ≥ 58 on 60Hz, ≥ 110 on 120Hz
- **App size (download):** target < 50MB; hard cap depends on segment
- **Memory steady state:** under 30% of device RAM on mid-range
- **Battery:** < 2% drain per hour of active use; near-zero in background

Tune budgets to your audience — emerging-market devices need stricter limits.

## Measure First (Tools)

- **Android:** Android Studio Profiler, Perfetto/systrace, Macrobenchmark, Baseline Profiles, Firebase Performance, Play Console vitals
- **iOS:** Instruments (Time Profiler, Allocations, Leaks, Hangs, Animation Hitches, Network), MetricKit, Xcode Organizer
- **Flutter:** DevTools (Performance, CPU, Memory, Widget Inspector); always profile in `--profile` builds, never debug
- **React Native:** Flipper / React Native DevTools, Hermes sampling profiler, Systrace, Xcode Instruments
- **Network:** Charles/Proxyman/mitmproxy for real-device capture; correlate with server traces

Rule: never optimize without a measurement before and after, on a representative device.

## Startup Performance

- Measure TTID and TTFD; report TTFD explicitly (`reportFullyDrawn()` on Android, signposts on iOS).
- Defer everything non-critical out of `Application.onCreate` / `application(_:didFinishLaunching...)`.
- Lazy-init analytics, crash reporters (after install), feature flags, and non-essential SDKs.
- Avoid synchronous disk or network I/O on the main thread during startup.
- Android: ship a Baseline Profile; consider a Startup Profile for high-traffic flows.
- iOS: minimize dynamic library count; prefer static linking for shared modules; keep `+load` and static initializers out.
- Audit every third-party SDK for cold-start cost — many add 100-500ms each.

## Rendering & Scrolling

- Keep frame work below the budget; the GPU thread and CPU thread both matter.
- Use virtualized lists (`LazyColumn`, `List`, `ListView.builder`, `FlashList`/`FlatList`) with stable keys and content types.
- Avoid expensive work in item builders: no JSON parsing, no synchronous I/O, no large object allocation.
- Cache layout-affecting computations; do not measure or layout repeatedly.
- Image pipeline: request correctly sized images, decode off the main thread, use a memory + disk cache.
- Animate transform/opacity instead of size/layout properties when possible.
- Use `RepaintBoundary` (Flutter), `drawingGroup()` (SwiftUI), or layer-backed views (UIKit) to isolate expensive subtrees.

## Memory

- Watch for retain cycles: closures capturing self/this, observers not removed, listeners not detached.
- Use weak references for delegates/callbacks where appropriate (`weak var` in Swift, `WeakReference` in Kotlin).
- Bitmap memory dominates on Android — downsample images to display size, recycle when possible.
- iOS: profile with Allocations + Leaks; watch dirty memory and resident size, not just leaks.
- Handle low-memory warnings (`onTrimMemory`, `didReceiveMemoryWarning`) by dropping caches.

## Network Performance

- HTTP/2 or HTTP/3 with connection reuse; coalesce parallel requests behind a single client with sane pool sizes.
- Compress requests/responses (gzip/brotli); prefer compact formats (Protobuf, MessagePack) for high-volume APIs.
- Cache aggressively with ETag / `If-Modified-Since` / `Cache-Control`; respect server hints.
- Prefetch above-the-fold data while the splash/login is showing.
- Avoid waterfalls: parallelize independent requests; use GraphQL or BFF endpoints to reduce round trips.
- Implement timeouts, retries with exponential backoff + jitter, and circuit breakers for flaky endpoints.

## Battery & Background

- Coalesce background work; do not wake the device for trivial tasks.
- Use platform schedulers (WorkManager, BGTaskScheduler) instead of custom timers/alarms.
- Restrict location updates to the lowest accuracy and frequency that meets the use case.
- Pause animations, video, and polling when the app backgrounds or the screen turns off.
- Profile battery via Android Battery Historian and Xcode Energy Log; treat sustained high CPU as a bug.

## App Size

- Android: ship App Bundle, enable R8 full mode + resource shrinking, remove unused resources, audit with APK Analyzer.
- iOS: enable App Thinning, use asset catalogs, on-demand resources for large assets, strip unused symbols.
- Flutter: `--obfuscate --split-debug-info`, deferred components, audit with `--analyze-size`.
- React Native: enable Hermes, ProGuard/R8 on Android, dead-code elimination on JS bundle, split bundles by route.
- Audit fonts, illustrations, and lottie/JSON assets — they often dominate.

## CI & Regression Gates

- Run Macrobenchmark (Android) and a comparable XCUITest performance suite (iOS) on each PR or nightly.
- Track p50/p90/p99 startup, TTFD, and key-flow durations as time series; alert on regressions.
- Gate app size with a budget check; fail the build on > X% increase without an exception.
- Capture release-build profiles on real devices (or device farms like Firebase Test Lab, AWS Device Farm).
- In production, monitor: cold start, ANRs/hangs, crash-free users, network error rate, slow frames.

## Anti-Patterns

- Optimizing without a profile, or measuring in debug builds
- Heavy work inside `build`/composition functions, or inside list item renderers
- Loading full-resolution images into thumbnail-sized views
- Polling APIs from the foreground at fixed intervals instead of using push or sockets
- Adding SDKs that auto-init on startup without measuring their cost
- Keeping animations or video running while backgrounded
- Treating release builds as "good enough" without enabling shrinking/obfuscation
- Tracking only crashes — ignoring ANRs, hangs, and slow frames

## Review Checklist

- [ ] Performance budgets are documented and tracked per release
- [ ] Startup work is minimal; non-essential SDKs are lazy-initialized
- [ ] Lists are virtualized with stable keys; item builders are cheap
- [ ] Images are correctly sized, cached, and decoded off the main thread
- [ ] Network calls are pooled, compressed, cached, and have timeouts/retries
- [ ] Background work uses platform schedulers and respects OS budgets
- [ ] App size is shrunk, audited, and gated in CI
- [ ] Production telemetry covers startup, frames, ANRs/hangs, crashes, and battery
