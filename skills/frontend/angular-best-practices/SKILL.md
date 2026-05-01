---
name: angular-best-practices
description: "Expert Angular 20+ guidance: signals, zoneless change detection, standalone components, deferred loading, SSR with incremental hydration, accessibility, and testing. Use when writing, reviewing, or refactoring Angular code."
risk: safe
source: self
date_added: "2026-02-27"
---

# Angular Best Practices

Production-grade Angular (v20+) guide: signals + OnPush + zoneless, async waterfall elimination, bundle/render performance, SSR with incremental hydration, accessibility, and testing.

## Stack Baseline (2026)

| Component | Default | Notes |
| --- | --- | --- |
| Angular | 20.x (or current LTS) | Standalone-only by default; signals stable; `provideZonelessChangeDetection`; new control flow `@if` / `@for` / `@switch`; `@defer` for deferred loading. |
| TypeScript | 5.6+, `strict: true` | `noUncheckedIndexedAccess: true`. |
| Tooling | Angular CLI + esbuild + Vite-based dev server | `ng new` defaults; consider `@analogjs/platform` for Nuxt-style DX. |
| State | Signals + signal-based services; NgRx Signal Store for complex flows | Avoid classic `Store` + `Effects` for new code unless team skill aligns. |
| Forms | Reactive Forms with typed controls | Strict typing via `FormGroup<{ ... }>`. |
| HTTP | `HttpClient` + `provideHttpClient(withFetch())` | Fetch backend enables SSR streaming. |
| SSR | `provideClientHydration(withIncrementalHydration(), withEventReplay())` | Angular 19+ supports incremental + event replay. |
| Testing | Vitest (or Jest) + Angular Testing Library + Playwright | Karma is deprecated. |
| A11y | `@angular-eslint/template/accessibility` rules + Axe in tests | Enforce in CI. |

## When to Use

Reference these guidelines when:

- Writing new Angular components or pages.
- Implementing data fetching patterns.
- Reviewing code for performance, a11y, or SSR issues.
- Refactoring existing Angular code (NgModules -> standalone, Zone -> zoneless).
- Optimizing bundle size or load times.

---

## Rule Categories by Priority

| Priority | Category              | Impact     | Focus                           |
| -------- | --------------------- | ---------- | ------------------------------- |
| 1        | Change Detection      | CRITICAL   | Signals, OnPush, Zoneless       |
| 2        | Async Waterfalls      | CRITICAL   | RxJS patterns, SSR preloading   |
| 3        | Bundle Optimization   | CRITICAL   | Lazy loading, tree shaking      |
| 4        | Rendering Performance | HIGH       | @defer, trackBy, virtualization |
| 5        | Server-Side Rendering | HIGH       | Hydration, prerendering         |
| 6        | Template Optimization | MEDIUM     | Control flow, pipes             |
| 7        | State Management      | MEDIUM     | Signal patterns, selectors      |
| 8        | Memory Management     | LOW-MEDIUM | Cleanup, subscriptions          |
| 9        | Accessibility         | HIGH       | Semantics, ARIA, focus          |
| 10       | Testing               | HIGH       | Component, integration, E2E     |

---

## 1. Change Detection (CRITICAL)

### Use OnPush Change Detection

```typescript
// CORRECT - OnPush with Signals
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `<div>{{ count() }}</div>`,
})
export class CounterComponent {
  count = signal(0);
}

// WRONG - Default change detection
@Component({
  template: `<div>{{ count }}</div>`, // Checked every cycle
})
export class CounterComponent {
  count = 0;
}
```

### Prefer Signals Over Mutable Properties

```typescript
// CORRECT - Signals trigger precise updates
@Component({
  template: `
    <h1>{{ title() }}</h1>
    <p>Count: {{ count() }}</p>
  `,
})
export class DashboardComponent {
  title = signal("Dashboard");
  count = signal(0);
}

// WRONG - Mutable properties require zone.js checks
@Component({
  template: `
    <h1>{{ title }}</h1>
    <p>Count: {{ count }}</p>
  `,
})
export class DashboardComponent {
  title = "Dashboard";
  count = 0;
}
```

### Enable Zoneless for New Projects

```typescript
// main.ts - Zoneless Angular (v20+)
bootstrapApplication(AppComponent, {
  providers: [provideZonelessChangeDetection()],
});
```

**Benefits:**

- No zone.js patches on async APIs
- Smaller bundle (~15KB savings)
- Clean stack traces for debugging
- Better micro-frontend compatibility

---

## 2. Async Operations & Waterfalls (CRITICAL)

### Eliminate Sequential Data Fetching

```typescript
// WRONG - Nested subscriptions create waterfalls
this.route.params.subscribe((params) => {
  // 1. Wait for params
  this.userService.getUser(params.id).subscribe((user) => {
    // 2. Wait for user
    this.postsService.getPosts(user.id).subscribe((posts) => {
      // 3. Wait for posts
    });
  });
});

// CORRECT - Parallel execution with forkJoin
forkJoin({
  user: this.userService.getUser(id),
  posts: this.postsService.getPosts(id),
}).subscribe((data) => {
  // Fetched in parallel
});

// CORRECT - Flatten dependent calls with switchMap
this.route.params
  .pipe(
    map((p) => p.id),
    switchMap((id) => this.userService.getUser(id)),
  )
  .subscribe();
```

### Avoid Client-Side Waterfalls in SSR

```typescript
// CORRECT - Use resolvers or blocking hydration for critical data
export const route: Route = {
  path: "profile/:id",
  resolve: { data: profileResolver }, // Fetched on server before navigation
  component: ProfileComponent,
};

// WRONG - Component fetches data on init
class ProfileComponent implements OnInit {
  ngOnInit() {
    // Starts ONLY after JS loads and component renders
    this.http.get("/api/profile").subscribe();
  }
}
```

---

## 3. Bundle Optimization (CRITICAL)

### Lazy Load Routes

```typescript
// CORRECT - Lazy load feature routes
export const routes: Routes = [
  {
    path: "admin",
    loadChildren: () =>
      import("./admin/admin.routes").then((m) => m.ADMIN_ROUTES),
  },
  {
    path: "dashboard",
    loadComponent: () =>
      import("./dashboard/dashboard.component").then(
        (m) => m.DashboardComponent,
      ),
  },
];

// WRONG - Eager loading everything
import { AdminModule } from "./admin/admin.module";
export const routes: Routes = [
  { path: "admin", component: AdminComponent }, // In main bundle
];
```

### Use @defer for Heavy Components

```html
<!-- CORRECT - Heavy component loads on demand -->
@defer (on viewport) {
<app-analytics-chart [data]="data()" />
} @placeholder {
<div class="chart-skeleton"></div>
}

<!-- WRONG - Heavy component in initial bundle -->
<app-analytics-chart [data]="data()" />
```

### Avoid Barrel File Re-exports

```typescript
// WRONG - Imports entire barrel, breaks tree-shaking
import { Button, Modal, Table } from "@shared/components";

// CORRECT - Direct imports
import { Button } from "@shared/components/button/button.component";
import { Modal } from "@shared/components/modal/modal.component";
```

### Dynamic Import Third-Party Libraries

```typescript
// CORRECT - Load heavy library on demand
async loadChart() {
  const { Chart } = await import('chart.js');
  this.chart = new Chart(this.canvas, config);
}

// WRONG - Bundle Chart.js in main chunk
import { Chart } from 'chart.js';
```

---

## 4. Rendering Performance (HIGH)

### Always Use trackBy with @for

```html
<!-- CORRECT - Efficient DOM updates -->
@for (item of items(); track item.id) {
<app-item-card [item]="item" />
}

<!-- WRONG - Entire list re-renders on any change -->
@for (item of items(); track $index) {
<app-item-card [item]="item" />
}
```

### Use Virtual Scrolling for Large Lists

```typescript
import { CdkVirtualScrollViewport, CdkFixedSizeVirtualScroll } from '@angular/cdk/scrolling';

@Component({
  imports: [CdkVirtualScrollViewport, CdkFixedSizeVirtualScroll],
  template: `
    <cdk-virtual-scroll-viewport itemSize="50" class="viewport">
      <div *cdkVirtualFor="let item of items" class="item">
        {{ item.name }}
      </div>
    </cdk-virtual-scroll-viewport>
  `
})
```

### Prefer Pure Pipes Over Methods

```typescript
// CORRECT - Pure pipe, memoized
@Pipe({ name: 'filterActive', standalone: true, pure: true })
export class FilterActivePipe implements PipeTransform {
  transform(items: Item[]): Item[] {
    return items.filter(i => i.active);
  }
}

// Template
@for (item of items() | filterActive; track item.id) { ... }

// WRONG - Method called every change detection
@for (item of getActiveItems(); track item.id) { ... }
```

### Use computed() for Derived Data

```typescript
// CORRECT - Computed, cached until dependencies change
export class ProductStore {
  products = signal<Product[]>([]);
  filter = signal('');

  filteredProducts = computed(() => {
    const f = this.filter().toLowerCase();
    return this.products().filter(p =>
      p.name.toLowerCase().includes(f)
    );
  });
}

// WRONG - Recalculates every access
get filteredProducts() {
  return this.products.filter(p =>
    p.name.toLowerCase().includes(this.filter)
  );
}
```

---

## 5. Server-Side Rendering (HIGH)

### Configure Incremental Hydration

```typescript
// app.config.ts
import {
  provideClientHydration,
  withIncrementalHydration,
} from "@angular/platform-browser";

export const appConfig: ApplicationConfig = {
  providers: [
    provideClientHydration(withIncrementalHydration(), withEventReplay()),
  ],
};
```

### Defer Non-Critical Content

```html
<!-- Critical above-the-fold content -->
<app-header />
<app-hero />

<!-- Below-fold deferred with hydration triggers -->
@defer (hydrate on viewport) {
<app-product-grid />
} @defer (hydrate on interaction) {
<app-chat-widget />
}
```

### Use TransferState for SSR Data

```typescript
@Injectable({ providedIn: "root" })
export class DataService {
  private http = inject(HttpClient);
  private transferState = inject(TransferState);
  private platformId = inject(PLATFORM_ID);

  getData(key: string): Observable<Data> {
    const stateKey = makeStateKey<Data>(key);

    if (isPlatformBrowser(this.platformId)) {
      const cached = this.transferState.get(stateKey, null);
      if (cached) {
        this.transferState.remove(stateKey);
        return of(cached);
      }
    }

    return this.http.get<Data>(`/api/${key}`).pipe(
      tap((data) => {
        if (isPlatformServer(this.platformId)) {
          this.transferState.set(stateKey, data);
        }
      }),
    );
  }
}
```

---

## 6. Template Optimization (MEDIUM)

### Use New Control Flow Syntax

```html
<!-- CORRECT - New control flow (faster, smaller bundle) -->
@if (user()) {
<span>{{ user()!.name }}</span>
} @else {
<span>Guest</span>
} @for (item of items(); track item.id) {
<app-item [item]="item" />
} @empty {
<p>No items</p>
}

<!-- WRONG - Legacy structural directives -->
<span *ngIf="user; else guest">{{ user.name }}</span>
<ng-template #guest><span>Guest</span></ng-template>
```

### Avoid Complex Template Expressions

```typescript
// CORRECT - Precompute in component
class Component {
  items = signal<Item[]>([]);
  sortedItems = computed(() =>
    [...this.items()].sort((a, b) => a.name.localeCompare(b.name))
  );
}

// Template
@for (item of sortedItems(); track item.id) { ... }

// WRONG - Sorting in template every render
@for (item of items() | sort:'name'; track item.id) { ... }
```

---

## 7. State Management (MEDIUM)

### Use Selectors to Prevent Re-renders

```typescript
// CORRECT - Selective subscription
@Component({
  template: `<span>{{ userName() }}</span>`,
})
class HeaderComponent {
  private store = inject(Store);
  // Only re-renders when userName changes
  userName = this.store.selectSignal(selectUserName);
}

// WRONG - Subscribing to entire state
@Component({
  template: `<span>{{ state().user.name }}</span>`,
})
class HeaderComponent {
  private store = inject(Store);
  // Re-renders on ANY state change
  state = toSignal(this.store);
}
```

### Colocate State with Features

```typescript
// CORRECT - Feature-scoped store
@Injectable() // NOT providedIn: 'root'
export class ProductStore { ... }

@Component({
  providers: [ProductStore], // Scoped to component tree
})
export class ProductPageComponent {
  store = inject(ProductStore);
}

// WRONG - Everything in global store
@Injectable({ providedIn: 'root' })
export class GlobalStore {
  // Contains ALL app state - hard to tree-shake
}
```

---

## 8. Memory Management (LOW-MEDIUM)

### Use takeUntilDestroyed for Subscriptions

```typescript
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';

@Component({...})
export class DataComponent {
  private destroyRef = inject(DestroyRef);

  constructor() {
    this.data$.pipe(
      takeUntilDestroyed(this.destroyRef)
    ).subscribe(data => this.process(data));
  }
}

// WRONG - Manual subscription management
export class DataComponent implements OnDestroy {
  private subscription!: Subscription;

  ngOnInit() {
    this.subscription = this.data$.subscribe(...);
  }

  ngOnDestroy() {
    this.subscription.unsubscribe(); // Easy to forget
  }
}
```

### Prefer Signals Over Subscriptions

```typescript
// CORRECT - No subscription needed
@Component({
  template: `<div>{{ data().name }}</div>`,
})
export class Component {
  data = toSignal(this.service.data$, { initialValue: null });
}

// WRONG - Manual subscription
@Component({
  template: `<div>{{ data?.name }}</div>`,
})
export class Component implements OnInit, OnDestroy {
  data: Data | null = null;
  private sub!: Subscription;

  ngOnInit() {
    this.sub = this.service.data$.subscribe((d) => (this.data = d));
  }

  ngOnDestroy() {
    this.sub.unsubscribe();
  }
}
```

---

## Quick Reference Checklist

### New Component

- [ ] `changeDetection: ChangeDetectionStrategy.OnPush`
- [ ] `standalone: true`
- [ ] Signals for state (`signal()`, `input()`, `output()`)
- [ ] `inject()` for dependencies
- [ ] `@for` with `track` expression

### Performance Review

- [ ] No methods in templates (use pipes or computed)
- [ ] Large lists virtualized
- [ ] Heavy components deferred
- [ ] Routes lazy-loaded
- [ ] Third-party libs dynamically imported

### SSR Check

- [ ] Hydration configured
- [ ] Critical content renders first
- [ ] Non-critical content uses `@defer (hydrate on ...)`
- [ ] TransferState for server-fetched data

---

## 9. Accessibility (HIGH)

### Semantic HTML First, ARIA Second

```html
<!-- CORRECT - native semantics, keyboard + AT free -->
<button type="button" (click)="open.set(true)">Open dialog</button>

<!-- WRONG - <div> needs role, tabindex, key handlers -->
<div (click)="open.set(true)">Open dialog</div>
```

### Labels, Live Regions, Focus Management

```html
<!-- Inputs always paired with labels -->
<label [for]="emailId">Email</label>
<input [id]="emailId" type="email" formControlName="email" [attr.aria-invalid]="form.controls.email.invalid"
       aria-describedby="email-error" />
@if (form.controls.email.invalid && form.controls.email.touched) {
  <p id="email-error" role="alert">Enter a valid email.</p>
}

<!-- Async toasts in a polite live region -->
<div aria-live="polite" aria-atomic="true">{{ status() }}</div>
```

Use Angular CDK's `a11y` package for focus traps, focus monitors, and announcer:

```ts
import { LiveAnnouncer } from "@angular/cdk/a11y";

private announcer = inject(LiveAnnouncer);
this.announcer.announce("Saved successfully", "polite");
```

### Routing Focus

On route change, move focus to the page's heading or `main` so screen-reader users land in the right place. Use the Angular Router's `NavigationEnd` event with a `Router` `onSameUrlNavigation: 'reload'` policy as needed.

### Linting and CI

- Enable `@angular-eslint/template/accessibility-*` rules.
- Run Axe in component tests (`@axe-core/playwright` or `jest-axe`).
- Test keyboard nav explicitly (Tab order, Esc closes dialogs).
- Check color contrast (4.5:1 body, 3:1 large text - WCAG 2.2 AA).

---

## 10. Testing (HIGH)

### Tooling

| Tier | Tooling | Use for |
| --- | --- | --- |
| Unit | Vitest (or Jest) | Pure functions, signals, services |
| Component | Angular Testing Library + Vitest | Components, directives, pipes |
| Integration | TestBed + `provideHttpClientTesting()` | Multi-component flows with HTTP |
| E2E | Playwright | Critical user journeys |
| A11y | Axe in component + E2E | WCAG smoke check |

Karma + Jasmine still work, but Vitest is faster and aligns with the rest of the frontend ecosystem. Migrate when convenient.

### Test from the User's Perspective

```ts
import { render, screen } from "@testing-library/angular";
import userEvent from "@testing-library/user-event";
import { CounterComponent } from "./counter.component";

it("increments when the button is clicked", async () => {
  await render(CounterComponent, { componentInputs: { initialCount: 1 } });
  await userEvent.click(screen.getByRole("button", { name: /increment/i }));
  expect(screen.getByText("Count: 2")).toBeInTheDocument();
});
```

Prefer queries by role/label/text over CSS selectors or test IDs. Avoid asserting on internal signal references; assert on rendered output.

### Signals + Computed

```ts
it("computes filtered products", () => {
  const store = new ProductStore();
  store.products.set([{ id: "1", name: "Cup" }, { id: "2", name: "Mug" }]);
  store.filter.set("cup");
  expect(store.filteredProducts()).toEqual([{ id: "1", name: "Cup" }]);
});
```

### HTTP

Use `provideHttpClientTesting()` and `HttpTestingController` to assert requests + flush responses. Don't mock `fetch` directly.

### CI Gates

- Per PR: lint + type-check + unit + component + a11y smoke.
- Pre-merge / nightly: full E2E across browsers, visual snapshots.
- Coverage thresholds as smoke alarms (e.g., 80/80/75/80) - not the goal.

---

## Common Pitfalls (Cross-Cutting)

| Anti-pattern | Why it hurts | Fix |
| --- | --- | --- |
| Default change detection + mutable fields | Whole tree checks every cycle | OnPush + signals |
| Method in template (`{{ getTotal() }}`) | Runs every CD cycle | Pure pipe or `computed()` |
| Nested subscriptions for dependent calls | Sequential waterfalls | `switchMap` / `forkJoin` / `concatMap` |
| Eager-loading every feature module | Huge initial bundle | Lazy `loadChildren` / `loadComponent` |
| `track $index` in `@for` | Wrong DOM reuse | `track item.id` |
| Manual `subscribe` + `unsubscribe` in `ngOnDestroy` | Easy to leak | `takeUntilDestroyed(destroyRef)` or signals |
| `*ngIf` / `*ngFor` legacy syntax in new code | Larger bundle, slower compile | New `@if` / `@for` |
| Calling `inject()` outside an injection context | Throws at runtime | Inject in constructor or field initializer |
| Storing server data in a global store | Stale + manual sync | Cache with `httpResource` (Angular 20+) or signal-based service |
| Heavy work in `ngOnInit` blocking first render | Hurts LCP | Resolver, `@defer (on idle)`, or signal-based async load |
| Skipping SSR hydration setup | FOUC, double-render | `provideClientHydration(withIncrementalHydration(), withEventReplay())` |
| `<div (click)>` for actions | Not keyboard/AT accessible | `<button>` + handler |
| No focus management on route change | Screen-reader users get lost | Move focus to heading or `main` |

---

## Resources

- Angular docs: https://angular.dev/
- Angular Performance Guide: https://angular.dev/best-practices/performance
- Signals: https://angular.dev/guide/signals
- Zoneless: https://angular.dev/guide/zoneless
- Deferred loading (`@defer`): https://angular.dev/guide/templates/defer
- Server-side rendering: https://angular.dev/guide/ssr
- Incremental hydration: https://angular.dev/guide/incremental-hydration
- Angular CDK (a11y): https://material.angular.io/cdk/a11y/overview
- Angular ESLint: https://github.com/angular-eslint/angular-eslint
- Angular Testing Library: https://testing-library.com/docs/angular-testing-library/intro/
- NgRx Signal Store: https://ngrx.io/guide/signals/signal-store
- WCAG 2.2: https://www.w3.org/TR/WCAG22/
- web.dev (Web Vitals): https://web.dev/articles/vitals

## When to Use
This skill is applicable to execute the workflow or actions described in the overview.
