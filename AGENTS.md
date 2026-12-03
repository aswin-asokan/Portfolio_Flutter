# AGENTS.md — Portfolio Flutter

Project rules and working agreements for `Portfolio_Flutter`, a single-package Flutter Web portfolio application deployed on Vercel.

## 1) Scope, doc routing, and artifact naming

- Keep this root file compact; if a subdirectory later needs specialized rules, add a nested `AGENTS.md` near the code it governs.
- Conflict priority: system/developer rules > nearest nested `AGENTS.md` > root `AGENTS.md` > user preferences.
- Open only the smallest relevant doc for the task:
  - `pubspec.yaml` & `analysis_options.yaml`: SDK constraints, dependencies, assets/fonts, and lint rules.
  - `docs/enum_values_and_meaning.md`: reference for `TechStack`, `Tools`, `Skills`, and `AppInfoLink` enums in `lib/features/app_page/models/project_enums.dart`.
  - `docs/agentic_reviews/`: prior code, performance, security, and testing review baselines.
  - `vercel.json` & `web/index.html`: CSP, HTTP security headers, and SPA rewrite configuration.
- Update `docs/enum_values_and_meaning.md` whenever enum values in `project_enums.dart` change, and update `AGENTS.md` only when repo structure, tooling, or conventions change.

### Agent plan and review filenames

- New plans: `docs/agentic_plans/YYYY-MM-DD_<short-subject>_plan.md`
- New reviews: `docs/agentic_reviews/YYYY-MM-DD_<short-subject>_review.md`
- Use the local creation date and a lowercase ASCII kebab-case subject (2–6 words describing the scope).
- Never overwrite an existing artifact for a separate run; insert `_02`, `_03`, etc. before the type suffix (for example, `2026-12-03_home-scroll_02_review.md`).
- When updating an existing artifact, preserve its original filename and creation date. An explicit user-provided path takes precedence.

## 2) Working style

- Lead with the conclusion; keep responses concise unless detail is requested.
- Prefer the smallest correct diff. Do not mass-reformat, rename, move, or refactor unrelated code.
- For non-trivial edits, state: goal, likely files, and key constraints.
- Ask only when missing requirements block safe progress; otherwise proceed with safe assumptions and state them.
- Match nearby project patterns before introducing abstractions; remove dead or commented-out code instead of keeping it.
- Keep widgets and helpers focused; prefer private `_build...()` helper methods locally before extracting new shared widgets, and promote to `lib/features/shared/widgets/` only when reused across features.
- Call out regression risks for routing (`GoRouter`), web CSP/security headers (`vercel.json`), asset preloading/image cache behavior, theming, or responsive layouts.

## 3) Terminal command policy

- Permission is task-scoped unless the user explicitly grants session-wide approval.
- Ask before destructive commands, network-fetching commands, dependency additions/upgrades, release builds (`flutter build web`), or long-running operations.
- Authorization to implement source-code changes includes authorization to run `flutter analyze`, formatting checks, and targeted `flutter test` verification; do not ask separate permission for those checks.
- Do not run `flutter analyze`, `flutter test`, or `flutter build` concurrently in the same worktree (they share `.dart_tool/` and `build/`).
- Never fabricate, extrapolate, or summarize command output that was not directly observed.

## 4) Commands and linting

Use Flutter/Dart CLI commands directly (single-package project):

- Analyze: `flutter analyze`
- Format check: `dart format --output=none --set-exit-if-changed lib test`
- Format apply: `dart format lib test` (or target only touched files to avoid unrelated churn)
- Tests (all): `flutter test`
- Tests (targeted): `flutter test test/unit/` or `flutter test test/<path>_test.dart`
- Web build (when requested/approved): `flutter build web --release`

Rules:

- Linting baseline is `package:flutter_lints/flutter.yaml` in `analysis_options.yaml` (`build/**` and `web/**` are excluded).
- Avoid adding `// ignore:` or `// ignore_for_file:` suppressions unless strictly justified inline.
- Fix analyzer warnings and errors in touched files before completing work.

## 5) Repo structure and boundaries

```text
lib/
  main.dart                 # Bootstrap, channelBuffers, path URL strategy, imageCache caps, ThemeProvider
  core/
    assets/                 # AppAssets preload lists (criticalImages, secondaryImages)
    constants/              # AppColors, AppConstants (shared visual & spacing tokens)
    themes/                 # lightmode, darkmode, ThemeProvider, ThemeTransitionOverlay
  responsive/               # Responsive widget and viewport breakpoint/padding helpers
  features/
    loading/                # InitialLoadingScreen (critical asset precaching)
    home/                   # Home (CustomScrollView + SliverList + SliverSectionScroller)
    navbar/                 # Floating navigation bar & back button handling
    hero/                   # Hero section
    about/                  # AboutMe & TechIUse
    experience/             # Experience timeline
    projects/               # Featured Projects section & ProjectListScreen
    education/              # Education cards
    pinterest/              # PinterestSection (Dio feed + CORS proxy + cached images)
    contact/                # ContactMe & map card
    footer/                 # Footer links
    app_page/               # AppPage detail view, models, project_list data, share dialog
    shared/
      extension/            # GoRouter configuration (router.dart), BuildContext theme extension
      utils/                # SliverSectionScroller
      widgets/              # Reusable UI widgets (buttons, corner highlights, shimmer, toast, etc.)
web/                        # index.html, spa_redirect.js, 404.html, icons, manifest
assets/                     # images/ (WebP/PNG), fonts/ (BalsamiqSans, ComicRelief, PixelifySans), icons/
test/
  helpers/                  # test_app.dart (font loader, viewports, state reset), mock_http.dart
  unit/                     # Deterministic unit & data validation tests
  routing/                  # GoRouter navigation & back-stack regression tests
  widget_test.dart          # App smoke & widget tests
vercel.json                 # Vercel cleanUrls, SPA rewrites, CSP, and HTTP security headers
```

Boundary rules:

- `lib/core/` (`assets/`, `constants/`, `themes/`) and `lib/responsive/` must not import feature modules under `lib/features/`. (Existing `ThemeTransitionOverlay` imports `lib/features/shared/widgets/`; do not add new `core -> features` couplings.)
- Feature packages under `lib/features/` should avoid cross-feature circular dependencies; place cross-feature helpers, extensions, and widgets under `lib/features/shared/`.
- Use package imports (`package:portfolio/...`) across `lib/` and `test/` (except relative imports within `test/helpers/` if already local).
- Keep `pubspec.yaml` lean: never leave unused packages in `dependencies`, and justify any new dependency with a one-line rationale considering Web bundle size and font tree-shaking.

## 6) Web platform, routing, and performance

- **Flutter Web compatibility**: Never import `dart:io` or reference `Platform.*` inside `lib/`. Use `kIsWeb` and `defaultTargetPlatform` (from `package:flutter/foundation.dart`) or conditional imports. (`dart:io` `HttpOverrides` is permitted only in VM `test/` files.)
- **Routing & Back behavior** (`lib/features/shared/extension/router.dart`):
  - Use `_buildRoutePage` (`NoTransitionPage` on `kIsWeb`, `MaterialPage` elsewhere) to avoid duplicate pop animations with browser back gestures.
  - Keep `/home/projects/:id` decoupled from `ProjectListScreen` so direct jumps from `Home` (`context.go`) do not synthesize an unvisited `ProjectListScreen` underneath.
  - Drill-downs from `ProjectListScreen` use `context.push(...)` so `Navbar` back returns to `ProjectListScreen` with filter/scroll intact; direct links from `Home` use `context.go(...)` so back returns to `Home`.
  - Deep links directly to sub-routes must bypass the splash delay via `InitialLoadingScreen.avoidLoadingScreen`.
- **Scroll & GPU performance**:
  - `Home` uses `CustomScrollView` + `SliverList` + `SliverSectionScroller`. Do not revert `Home` to an eager `SingleChildScrollView` + `Column`, and do not nest redundant scrollables inside cards.
  - Avoid wrapping every widget in `RepaintBoundary` or deeply nesting `ClipRRect` / `Clip.antiAlias` over dynamic image lists; WebGL/CanvasKit texture memory is constrained on mobile Safari/Android.
- **Image cache & assets**:
  - `lib/main.dart` caps `PaintingBinding.instance.imageCache` (`maximumSize = 100`, `maximumSizeBytes = 50 << 20`).
  - Keep `cacheWidth` in `AppAssets.criticalImages` / `secondaryImages` aligned with the `cacheWidth` / `ResizeImage` / `memCacheWidth` used at render sites so preloaded bitmaps hit the cache instead of double-decoding or upscaling.
  - Always bound decoded dimensions (`cacheWidth` / `ResizeImage` on Web, `memCacheWidth` / `maxWidth` on `CachedNetworkImage`) for remote or large images.
  - Prefer lossy WebP (`VP8`) over oversized lossless `VP8L` for photographic/illustrative assets, and keep `AppAssets.criticalImages` limited to assets needed for initial `/home` first paint.
- **Lifecycle & async safety**:
  - Always dispose `ScrollController`, `TextEditingController`, `AnimationController`, and remove `ImageStreamListener`s in `dispose()` (or immediately after closing dialogs).
  - Guard `setState`, `context`, and controller calls after `await`, `Future.delayed`, or `addPostFrameCallback` with `if (!mounted) return;`.

## 7) UI, theming, responsive, and accessibility

- Use `package:material_ui/material_ui.dart` consistently with existing code.
- Theme via `lightmode` / `darkmode`, `context.colorScheme`, `context.textTheme` (`lib/features/shared/extension/theme_extension.dart`), `AppColors`, and `AppConstants`.
- Reuse existing tokens in `AppColors` and `AppConstants` for new UI work; do not scatter new arbitrary inline hex `Color(0x...)` or repeated magic spacing/radius constants when shared tokens apply or belong in `AppColors` / `AppConstants`.
- Build responsive layouts with `Responsive` breakpoints (`Responsive.isMobile`, `isSmallTablet`, `isTablet`, `isDesktop`, `isDesktopLarge`, `Responsive.padding`) and flexible text/row constraints (`Expanded`, `Flexible`, `Wrap`) so text wraps cleanly without `RenderFlex` overflow across mobile (`390x844`), tablet (`820x1180`), and desktop (`1440x900`).
- Preserve user text scaling (never force `TextScaler.noScaling` or `textScaleFactor: 1.0`). Ensure interactive controls provide tooltips/semantics and adequate hit targets (`>= 48x48` logical px on mobile/touch layouts where practical).

## 8) Security, network, and logging

- Never commit API keys, tokens, credentials, or PII.
- Validate every external or feed-supplied URL before passing to `launchUrl` or an image proxy: allow only `https`/`http` schemes with a non-empty `host`, rejecting `javascript:`, `data:`, and malformed URIs.
- Configure explicit `connectTimeout` and `receiveTimeout` on all `Dio` clients. Handle network/launch failures with visible fallback/retry UI or guarded error handling; never silently swallow failures on user-triggered actions.
- Keep `vercel.json` HTTP security headers and `Content-Security-Policy` aligned whenever adding external domains (fonts, images, APIs). Avoid inline `<script>` blocks in `web/index.html` or `web/404.html` that would weaken CSP.
- Never use `print()` in `lib/`. Use `debugPrint()` sparingly for non-sensitive diagnostics only, and never log secrets, tokens, or raw sensitive payloads.

## 9) Testing and validation

- Organize tests under `test/`:
  - `test/unit/`: fast, deterministic tests for models, URL validation, project data integrity, and providers (`ThemeProvider`).
  - `test/routing/`: `GoRouter` stack, deep-link, and back-navigation regression tests.
  - `test/helpers/`: shared `test_app.dart` (`loadAppFontsForTest`, `resetAppTestState`, `setTestViewport`, `pumpTestWidget`) and URL-routed `mock_http.dart` (`TestHttpOverrides`).
  - `test/widget_test.dart` (and widget/routing tests): test real behavior across viewports.
- Always call `resetAppTestState()` (or reset static caches like `PinterestSection.resetCacheForTest()`, `AppSsList.clearCacheForTest()`, `InitialLoadingScreen.avoidLoadingScreen`, and `SharedPreferences.setMockInitialValues`) between tests so static state never leaks across test cases.
- Use `loadAppFontsForTest()` for widget layout tests so measurements use bundled fonts instead of Ahem fallback.
- Never globally silence `RenderFlex overflowed` errors in `FlutterError.onError`.
- After every code change, run `flutter analyze` and relevant `flutter test` checks sequentially, and confirm all pass before finishing. State explicitly any checks that were not run.

## 10) Final response format

For implementation tasks, end with:

- Changed:
- Validation:
- Notes: (omit or keep brief if there are no caveats, exceptions, or follow-ups)
