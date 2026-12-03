# Portfolio Flutter — Overall Performance & Security Review

**Review Date:** 2026-12-03  
**Scope:** Static analysis of `lib/`, `web/`, `assets/`, `pubspec.yaml`, `vercel.json`, and existing `build/web/` artifacts (Flutter Web application; no `android/` or `ios/` native targets exist in the repository).

---

## Executive Summary

| Area | Overall Status | Highest-Impact Findings |
| :--- | :--- | :--- |
| **Runtime / Scroll Performance (Mobile Web)** | **Needs Attention (High Impact)** | Non-virtualized `SingleChildScrollView` + `Column` in `Home`, 10+ `RepaintBoundary` GPU layers, 50 MB `imageCache` cap causing eviction thrashing, unresized network images in `Projects` & `PinterestSection`, `ResizeImage` preload cache-key mismatches, and heavy `ClipRRect`/`Clip.antiAlias` nesting. |
| **Load / Bundle Performance** | **Needs Attention (Medium–High Impact)** | 58 MB `build/web/` output (`18 MB` assets including an un-tree-shaken `8.5 MB` `MaterialSymbolsSharp.ttf`, several `500 KB–978 KB` lossless `VP8L` WebP images, `3.0 MB` `main.dart.js`, and unused `pubspec.yaml` dependencies). |
| **Web & Application Security** | **Low–Moderate Risk** | First-party CORS proxy (`cors-anywhere-azure.vercel.app`, repo outside this workspace) needs server-side SSRF/allowlist & CORS origin checks (unverified here), unvalidated remote URL schemes passed to `launchUrl`, missing HTTP security headers / CSP in `vercel.json` and `web/index.html`, and inline redirect scripts. No hardcoded secrets or sensitive client-side storage were found. |

---

## Part 1: Scroll & Runtime Performance Analysis

### 1.1 Why Scrolling to the Bottom Lags (Especially on iOS Safari & Android Phones)

#### P1 (High) — Eager Full-Page Rendering & Excessive `RepaintBoundary` Layers
* **Where:** [lib/features/home/home.dart](../../lib/features/home/home.dart#L77-L249)
* **What happens:**
  * `Home` renders the entire page inside `SingleChildScrollView` + `Column`. Unlike `CustomScrollView` + `SliverList` (with a lazy delegate), `SingleChildScrollView` builds, lays out, and keeps every section mounted simultaneously—even sections far offscreen.
  * Every section (`HeroSection`, `AboutMe`, `TechIUse`, `Experience`, `Projects`, `Education`, `PinterestSection`, `ContactMe`, `Footer`) plus the floating `Navbar` is wrapped in `RepaintBoundary`.
  * On Flutter Web (CanvasKit/Skwasm), each `RepaintBoundary` allocates an offscreen GPU compositing surface/texture. On mobile browsers—especially **iOS Safari (WebKit)** with strict WebGL texture/memory limits and mid-range **Android** GPUs with lower fill-rate—holding ~10 large offscreen textures at once causes texture thrashing and slow compositing as the user scrolls down.
  * Below `768px` / `1024px`, all sections stack vertically into a much taller page, magnifying the cost of zero offscreen culling.

#### P1 (High) — 50 MB `imageCache` Cap + Unresized Web Network Images = Cache Thrashing
* **Where:**
  * [lib/main.dart](../../lib/main.dart#L18-L19) (`maximumSize = 100`, `maximumSizeBytes = 50 << 20`)
  * [lib/core/themes/theme_transition_overlay.dart](../../lib/core/themes/theme_transition_overlay.dart#L118-L129)
  * [lib/features/projects/screens/projects.dart](../../lib/features/projects/screens/projects.dart#L208-L222), [lines 351-366](../../lib/features/projects/screens/projects.dart#L351-L366)
  * [lib/features/pinterest/screens/pinterest_section.dart](../../lib/features/pinterest/screens/pinterest_section.dart#L647-L760)
* **What happens:**
  * `maximumSizeBytes` limits decoded RGBA bitmap memory (`width × height × 4` bytes) to **50 MB**.
  * `ThemeTransitionOverlay` keeps two offstage `Image.asset` widgets (`theme_loading_light.webp` and `theme_loading_dark.webp`, `cacheWidth: 800`, ~3.1 MB combined) permanently pinned in cache.
  * `Projects` eagerly builds all **8** featured projects (`featuredProjects`) in a horizontal `SingleChildScrollView`. On Web (`kIsWeb`), `Image.network(app.bannerPath)` omits `cacheWidth` (unlike native `CachedNetworkImage`, which sets `memCacheWidth: 800`).
  * `PinterestSection` eagerly builds up to **10** pins (`_pins.take(10)`) across 3 columns inside a nested `SingleChildScrollView`. On Web (`kIsWeb`), `_buildPinCard` calls `Image.network(...)` with **no `cacheWidth` or `cacheHeight`** (and native `CachedNetworkImage` also omits `memCacheWidth`). Even though each pin renders in a ~65–90 px wide column, the full-resolution Pinterest image is decoded into RGBA memory.
  * Together, these unresized images quickly exceed the 50 MB `imageCache` ceiling, evicting previously decoded assets (including bottom-section images like `map.webp` and `mace.webp`/`gpc.webp`), causing synchronous/CPU re-decoding and WebGL texture re-uploads while scrolling.

#### P1 (High) — Section-Specific Bottlenecks (Education, Pinterest, Location)

1. **Education ([education.dart](../../lib/features/education/screens/education.dart), [edu_card.dart](../../lib/features/education/widgets/edu_card.dart))**
   * **Preload cache-key mismatch + upscaling:** [app_assets.dart](../../lib/core/assets/app_assets.dart#L31-L32) preloads `mace.webp` and `gpc.webp` without `cacheWidth` (`AssetImage`), while [edu_card.dart](../../lib/features/education/widgets/edu_card.dart#L52-L62) renders them with `cacheWidth: 400` (`ResizeImage`). Because the provider keys differ, preloaded images are not reused and are decoded twice. Moreover, both assets are natively `375x250`, so `cacheWidth: 400` upscales them during decode.
   * **Expensive sampling & layout:** `EduCard` uses `filterQuality: FilterQuality.high` inside a `ClipRRect`, switching to full-width `BoxFit.cover` on screens `<= 540px`. Desktop/tablet layouts also wrap the row in `IntrinsicHeight` ([education.dart](../../lib/features/education/screens/education.dart#L80)), forcing an extra layout pass.

2. **Pinterest ([pinterest_section.dart](../../lib/features/pinterest/screens/pinterest_section.dart))**
   * **10 full-res network images + nested clipping:** Outer `Container(clipBehavior: Clip.antiAlias)` ([line 121](../../lib/features/pinterest/screens/pinterest_section.dart#L121)) → inner mockup `Container(clipBehavior: Clip.antiAlias)` with `BoxShadow(blurRadius: 20)` ([lines 424-431](../../lib/features/pinterest/screens/pinterest_section.dart#L424-L431)) → `ClipRRect` ([line 434](../../lib/features/pinterest/screens/pinterest_section.dart#L434)) → 10 pin cards each with `clipBehavior: Clip.antiAlias` ([line 743](../../lib/features/pinterest/screens/pinterest_section.dart#L743)). Anti-aliased rounded clipping on 10+ dynamic image nodes is costly on mobile WebGL/CanvasKit.
   * **Desktop `pin_img.webp` cache-key mismatch:** `secondaryImages` preloads `pin_img.webp` (`1143x866`, 770.1 KB `VP8L`) with `cacheWidth: 800` ([app_assets.dart](../../lib/core/assets/app_assets.dart#L33)), but [pinterest_section.dart](../../lib/features/pinterest/screens/pinterest_section.dart#L263) passes `cacheWidth: kIsWeb ? null : 800` with `filterQuality: FilterQuality.high`, causing a cache miss on Web desktop and decoding the full `1143x866` (~3.96 MB RGBA) bitmap.

3. **Location / Contact ([contact_me.dart](../../lib/features/contact/screens/contact_me.dart))**
   * **Heavy lossless map image (`assets/images/maps/map.webp`):** `map.webp` is **807.4 KB** (`874x500` lossless `VP8L` WebP) rendered inside a `ClipRRect` ([contact_me.dart](../../lib/features/contact/screens/contact_me.dart#L199-L208)). On mobile, `_ConnectMapCard` renders it full-width (`height: 205`). When evicted from the 50 MB `imageCache` by `Projects`/`PinterestSection` above it, re-decoding an 807 KB lossless WebP on mobile CPU causes noticeable scroll hitching right at the bottom of the page.

#### P2 (Medium) — Additional `ResizeImage` Mismatches & Redundant Preloads
* **About icons ([app_assets.dart](../../lib/core/assets/app_assets.dart#L20-L23) vs [about_me.dart](../../lib/features/about/screens/about_me.dart#L29-L76)):** `focus.webp`, `hobbies.webp`, `fuel.webp`, and `personality.webp` are all `100x100` natively and preloaded without `cacheWidth`, but `AboutMe` requests `cacheWidth: 400` with `filterQuality: FilterQuality.high`—missing the preloaded cache and upscaling `100x100` icons by 4× in each dimension (16× pixel count).
* **Duplicate preload entry:** `assets/images/others/projects_hero.webp` appears in both `criticalImages` ([app_assets.dart:18](../../lib/core/assets/app_assets.dart#L18)) and `secondaryImages` ([app_assets.dart:35](../../lib/core/assets/app_assets.dart#L35)), blocking initial load for an asset not shown on `/home`.

#### P2 (Medium) — Continuous 60/120 Hz Shimmer Repaints While Images Load
* **Where:** [lib/features/shared/widgets/shimmer_placeholder.dart](../../lib/features/shared/widgets/shimmer_placeholder.dart#L28-L75), [projects.dart](../../lib/features/projects/screens/projects.dart#L365)
* **What happens:** `ShimmerPlaceholder` runs `_controller.repeat()` (1500 ms loop) continuously. On slower mobile networks (or if any project banner stalls/fails), multiple `ShimmerPlaceholder` instances repaint gradients every vsync frame (up to 120 Hz on Apple ProMotion devices), competing with scroll compositing.

#### P3 (Low–Medium) — Minor Leaks & Secondary-Page Perf Issues
* **`TextEditingController` leak:** [share_builder.dart](../../lib/features/app_page/widgets/share_builder.dart#L13) creates `copyController` inside `dialogBuilder` without disposing it on dialog close.
* **`ImageStreamListener` not removed:** [app_ss_list.dart](../../lib/features/app_page/widgets/app_ss_list.dart#L95-L120) attaches `ImageStreamListener` per screenshot without storing/removing the listener in `dispose()`, and on Web `NetworkImage` / `Image.network` in [app_screenshot_card.dart](../../lib/features/app_page/widgets/app_screenshot_card.dart#L67) has no `cacheWidth`.
* **`toast.dart` unguarded post-delay controller call:** [toast.dart](../../lib/features/shared/widgets/toast.dart#L59-L61) calls `_controller.reverse()` inside `Future.delayed` without checking `if (!mounted) return;`.

---

### 1.2 Bundle Size, Assets & Initial Load Performance

Measured directly from the repository `assets/` and `build/web/` directory:

* **Total `build/web/` size:** **58 MB**
  * `build/web/canvaskit/`: **37 MB**
  * `build/web/assets/`: **18 MB**
  * `build/web/main.dart.js`: **3.0 MB**
* **Un-tree-shaken Icon Font (`8.5 MB`):**
  * `build/web/assets/packages/material_symbols_icons/lib/fonts/MaterialSymbolsSharp.ttf` is **8.5 MB** (not tree-shaken), compared to `MaterialSymbolsOutlined.ttf` (**141 KB**) and `MaterialSymbolsRounded.ttf` (**5.1 KB**). Including an 8.5 MB font in the web assets directory significantly bloats deployed assets and risks huge font downloads if referenced.
* **Oversized Lossless WebP (`VP8L`) Assets:**
  Many photographic/illustration assets are stored as lossless `VP8L` WebPs instead of lossy `VP8` (quality ~80–85) and/or larger than displayed dimensions:
  * `assets/images/others/projects_hero.webp` — **978.1 KB** (`1299x866`, `VP8L`) *(also preloaded in `criticalImages` on `/` even though it belongs to `/home/projects`)*
  * `assets/images/maps/map.webp` — **807.4 KB** (`874x500`, `VP8L`)
  * `assets/images/pinterest/pin_img.webp` — **770.1 KB** (`1143x866`, `VP8L`)
  * `assets/images/others/theme_loading_dark.webp` — **664.0 KB** (`1420x866`, `VP8L`)
  * `assets/images/others/theme_loading_light.webp` — **640.3 KB** (`1420x866`, `VP8L`)
  * `assets/images/others/loading_image.webp` — **553.2 KB** (`1420x866`, `VP8L`)
  * `assets/images/hero/hero_img_dark.webp` — **523.4 KB** (`1201x866`, `VP8X`)
  * `assets/images/hero/hero_img_light.webp` — **487.1 KB** (`1201x866`, `VP8L`)
* **Fonts (`1.9 MB`):** `assets/fonts/` includes `BalsamiqSans` (4 files, ~1.47 MB), `ComicRelief` (2 files, 170 KB), `PixelifySans` (4 static weights, ~201 KB), plus an unused `PixelifySans-VariableFont_wght.ttf` (**77 KB**) not declared in `pubspec.yaml`.
* **Blocking Initial Preload ([initial_loading_screen.dart](../../lib/features/loading/initial_loading_screen.dart#L81-L103)):**
  Blocks rendering `Home` sequentially (`for ... await precacheImage(...)`) across all 13 `criticalImages` (including `projects_hero.webp` and both `theme_loading_*.webp` files), plus a hardcoded `400ms` delay before transitioning. Sequential `await` prevents parallel browser downloads.
* **Unused Dependencies in `pubspec.yaml`:**
  `flutter_map`, `latlong2`, `svg_flutter`, `loading_animation_widget`, `share_plus`, and `web` are listed in [pubspec.yaml](../../pubspec.yaml#L43-L51) with zero imports in `lib/` or `test/`. `flutter_map` also bundles `AttributionLayerInfoIcons.ttf` into `build/web/assets/FontManifest.json`.

---

## Part 2: Security Analysis

### 2.1 Findings Summary

| Severity | Finding | Location |
| :--- | :--- | :--- |
| **Medium** | Remote `pin.link` passed to `launchUrl` without URL/scheme allowlist validation | [pinterest_section.dart](../../lib/features/pinterest/screens/pinterest_section.dart#L92-L98) |
| **Medium** | Missing HTTP security headers & Content Security Policy (CSP) | [vercel.json](../../vercel.json), [web/index.html](../../web/index.html) |
| **Low–Medium** | First-party CORS/image proxy (`cors-anywhere-azure.vercel.app`): missing `Dio` timeouts client-side; server-side SSRF/domain allowlist & CORS scoping unverified (external repo) | [pinterest_section.dart](../../lib/features/pinterest/screens/pinterest_section.dart#L46-L63), [line 747](../../lib/features/pinterest/screens/pinterest_section.dart#L747) |
| **Low–Medium** | Inline `<script>` SPA redirect handlers hinder strict CSP; `404.html` redundant on Vercel | [web/index.html](../../web/index.html#L42-L51), [web/404.html](../../web/404.html#L17-L26) |
| **Low** | Mutable `dev` branch GitHub Raw URL fallback & unauthenticated Firebase Storage asset URLs | [app_model.dart](../../lib/features/app_page/models/app_model.dart#L79), [experience.dart](../../lib/features/experience/screens/experience.dart#L59) |
| **Low** | Unused dependencies expanding supply-chain surface & `flutter.js.map` shipped in `build/web/` | [pubspec.yaml](../../pubspec.yaml), `build/web/` |
| **Info** | Uncaught async exceptions in `void` URL launchers | [footer.dart](../../lib/features/footer/screens/footer.dart#L17), [experience.dart](../../lib/features/experience/screens/experience.dart#L117), [app_button.dart](../../lib/features/app_page/widgets/app_button.dart#L15) |

---

### 2.2 Detailed Security Findings

#### 1. First-Party CORS/Image Proxy & Unvalidated Remote Links (Medium / Low–Medium)
* **Where:** [lib/features/pinterest/screens/pinterest_section.dart](../../lib/features/pinterest/screens/pinterest_section.dart#L46-L98), [line 747](../../lib/features/pinterest/screens/pinterest_section.dart#L747)
* **Details:**
  * `PinterestSection` requests JSON from `https://cors-anywhere-azure.vercel.app/api/pinterest` and proxies every pin image on Web through `https://cors-anywhere-azure.vercel.app/api/image?url=...`.
  * **First-party boundary note:** This proxy is maintained by the site owner (outside this workspace, so its server-side implementation was not directly audited here). Because it is first-party, third-party supply-chain trust risk does not apply—however, `/api/image?url=...` accepts an arbitrary `url` query parameter, so the proxy itself should enforce a strict destination host allowlist (e.g., `i.pinimg.com` / Pinterest CDN domains only, blocking private/metadata IPs to prevent SSRF), cap response size/MIME type (`image/*`), and restrict `Access-Control-Allow-Origin` to the portfolio domain(s).
  * **Unvalidated URL scheme (`_launchPin`):** `pin.link` from the remote JSON is parsed and passed directly to `launchUrl(url, mode: LaunchMode.externalApplication)` without verifying `url.scheme == 'https' || url.scheme == 'http'` or checking the host. Adding defensive scheme/host validation on the client ensures upstream feed changes or MITM/response tampering cannot forward unsafe schemes to `url_launcher`.
  * **Missing timeouts/bounds:** `Dio()` is instantiated with default options (no `connectTimeout` / `receiveTimeout`), allowing stalled connections to hang indefinitely.

#### 2. Missing Security Headers & Content Security Policy (Medium)
* **Where:** [vercel.json](../../vercel.json), [web/index.html](../../web/index.html)
* **Details:**
  * `vercel.json` only sets `"cleanUrls": true` and a rewrite to `/index.html`. No response headers are configured for:
    * `Content-Security-Policy` (restricting `script-src`, `connect-src`, `img-src`, `frame-ancestors`, `base-uri`, `object-src`)
    * `Strict-Transport-Security` (HSTS)
    * `X-Content-Type-Options: nosniff`
    * `Referrer-Policy: strict-origin-when-cross-origin`
    * `Permissions-Policy` (disabling unused browser APIs like geolocation, camera, microphone)
    * `X-Frame-Options: DENY` / `frame-ancestors 'none'` (clickjacking protection)
  * `web/index.html` also omits CSP / `referrer` meta tags.

#### 3. Inline Redirect Scripts & Redundant GitHub Pages Workaround (Low–Medium)
* **Where:** [web/index.html](../../web/index.html#L42-L51), [web/404.html](../../web/404.html#L17-L26)
* **Details:**
  * Both files contain inline `<script type="text/javascript">` blocks from `spa-github-pages` that rewrite `window.location` / `window.history.replaceState` from query strings (`?/...`).
  * Inline scripts block adopting a strict `script-src 'self'` CSP unless nonces/hashes or `'unsafe-inline'` are used.
  * Because `vercel.json` already handles SPA routing natively via server-side rewrites, keeping the `spa-github-pages` query-string rewrite adds unnecessary DOM/URL manipulation unless GitHub Pages deployment is actively required.

#### 4. Mutable Branch Asset Fallback & Public Cloud Storage Links (Low)
* **Where:** [lib/features/app_page/models/app_model.dart](../../lib/features/app_page/models/app_model.dart#L77-L82), [lib/features/hero/widgets/hero_left.dart](../../lib/features/hero/widgets/hero_left.dart#L18), [lib/features/experience/screens/experience.dart](../../lib/features/experience/screens/experience.dart#L59), [line 79](../../lib/features/experience/screens/experience.dart#L79)
* **Details:**
  * `AppModel._resolvePath` falls back to `https://raw.githubusercontent.com/aswin-asokan/Portfolio_Flutter/dev`. Any commit pushed to `dev` immediately changes assets loaded in production without a build/release gate.
  * Resume PDF, internship files, and project media use public `firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/...?alt=media` URLs. Public read access is expected for portfolio media, but Firebase Storage rules should be verified server-side to ensure directory listing (`allow list: if false;`) and writes (`allow write: if false;`) are locked down.

#### 5. Good Security Baseline Practices Already Present
* **No secrets in source:** No API keys, OAuth secrets, private tokens, or credentials were found in `lib/` or `web/`.
* **Minimal local storage:** `SharedPreferences` only persists `'theme_preference'` (`'light'` / `'dark'`) in [theme_provider.dart](../../lib/core/themes/theme_provider.dart#L14-L42).
* **No cleartext HTTP:** All external URLs in `lib/` and `web/` use `https://` (or `mailto:` for email launch).
* **Encoded share parameters:** [share_app.dart](../../lib/features/app_page/widgets/share_app.dart#L5-L20) uses `Uri.encodeComponent` when constructing share intents.

---

## Part 3: Prioritized Recommendations

### High Priority (Immediate Impact on Mobile Scroll Lag & Security)
1. **Replace `SingleChildScrollView` + `Column` in `Home` with `CustomScrollView` + `SliverList.builder` (or `SliverList.separated`)** so offscreen sections (`Education`, `PinterestSection`, `ContactMe`, `Footer`) are lazily built/laid out and culled when out of view, and remove redundant `RepaintBoundary` wrappers around every static section.
2. **Add `cacheWidth` to all Web network & asset images sized to their display width:**
   * `PinterestSection` pin cards: decode at ~`250–300` px width (on both Web `Image.network` and native `CachedNetworkImage`), instead of full resolution.
   * `Projects` (`projects.dart`) & `ProjectListScreen` (`project_list_screen.dart`): pass `cacheWidth: 500`–`600` to `Image.network` on Web matching card dimensions (`250px` wide × DPR).
   * Fix `ResizeImage` cache-key mismatches in [app_assets.dart](../../lib/core/assets/app_assets.dart) vs [edu_card.dart](../../lib/features/education/widgets/edu_card.dart) (`mace.webp`/`gpc.webp`), [about_me.dart](../../lib/features/about/screens/about_me.dart) (`100x100` icons should not use `cacheWidth: 400`), and [pinterest_section.dart](../../lib/features/pinterest/screens/pinterest_section.dart#L263) (`pin_img.webp` on Web).
3. **Re-encode oversized lossless `VP8L` WebP assets as lossy WebP (q=80–85) and right-size dimensions:**
   * `map.webp` (807 KB → target < 80–120 KB), `pin_img.webp` (770 KB), `projects_hero.webp` (978 KB), `theme_loading_*.webp` (640–664 KB), `loading_image.webp` (553 KB), `hero_img_*.webp` (487–523 KB).
   * Remove `projects_hero.webp` from `criticalImages` in `app_assets.dart` (it isn't on `/home`) and parallelize preload batches (`Future.wait`).
4. **Harden `PinterestSection` & its first-party proxy (`cors-anywhere-azure.vercel.app`):**
   * Verify that the `/api/image` endpoint allowlists only expected Pinterest image hostnames (preventing open proxy / SSRF abuse), enforces `image/*` content types & size limits, and scopes CORS `Access-Control-Allow-Origin` to your site origin(s) (and optionally supports `?w=` resizing to offload mobile image decoding).
   * Validate `pin.link` (`Uri.tryParse` with `scheme == 'https' || scheme == 'http'`) before calling `launchUrl`.
   * Add `connectTimeout` and `receiveTimeout` to `Dio`.
5. **Add HTTP security headers in `vercel.json`:**
   * Configure `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, `X-Frame-Options: DENY`, `Permissions-Policy`, `Strict-Transport-Security`, and a `Content-Security-Policy` tailored to Flutter Web (`wasm-unsafe-eval` for CanvasKit/Skwasm, explicit `connect-src` / `img-src` origins).

### Medium Priority
6. **Investigate and eliminate the `8.5 MB` `MaterialSymbolsSharp.ttf` in `build/web/assets/`** (ensure icon tree-shaking is enabled during `flutter build web` and verify no dependency or flag is keeping `Sharp` unshaken).
7. **Reduce nested clipping/shadows in `PinterestSection` & `EduCard`:** Replace `FilterQuality.high` with `FilterQuality.medium` (or default `low`), avoid nesting `Clip.antiAlias` + `ClipRRect` around every pin card where a single outer clip or `BoxDecoration` suffices, and replace `IntrinsicHeight` in `Education` where possible.
8. **Remove unused dependencies from `pubspec.yaml`** (`flutter_map`, `latlong2`, `svg_flutter`, `loading_animation_widget`, `share_plus`, `web`) and delete unused `assets/fonts/PixelifySans-VariableFont_wght.ttf`.
9. **Remove `spa-github-pages` inline script if deploying exclusively on Vercel** (or move it to an external hashed script if GitHub Pages support is still required).

### Low Priority / Code Hygiene
10. **Fix minor lifecycle/error bugs:** Check `mounted` before `_controller.reverse()` in `toast.dart`, dispose `TextEditingController` in `share_builder.dart`, remove `ImageStreamListener` in `app_ss_list.dart`, and replace uncaught `throw Exception` in `async void` URL launchers (`footer.dart`, `experience.dart`, `app_button.dart`) with guarded error handling.
11. **Pin `AppModel._resolvePath` to a release tag or commit SHA** instead of the mutable `dev` branch.
