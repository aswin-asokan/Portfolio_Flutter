---
name: code-review
description: >-
  Evidence-based Flutter/Dart code review workflow for Portfolio_Flutter.
  Use when asked to review a diff, branch, PR, or the full repository to generate
  a structured review report enforcing AGENTS.md policies, Flutter Web compatibility,
  routing/back behavior, GPU/image-cache performance, URL/CSP security, theming/tokens,
  responsive layouts, and test hygiene.
---

# Code Review (Portfolio Flutter) — Skill

## Establish review scope

Prefer fewer, higher-impact findings over stylistic nitpicks.

Use the scope and base ref already supplied, including any named paths or concerns. Ask only for a missing decision that determines the file set (for example, an ambiguous base branch).

## Expected behaviour (severity rubric)

Explicitly include this rubric in the report so the team knows what "passing" means.

Classify each confirmed finding using the criteria below, the applicable `AGENTS.md` policy, and concrete impact. Group repeated instances with representative evidence. Leave discretionary style preferences and unrelated cleanup out of the report.

### Errors -> Must-fix (non-negotiable)

Treat as **Must-fix** when the issue is severe enough to block merging:

- **Security / privacy leaks**: committed secrets/credentials/PII, unvalidated remote URL schemes passed to `launchUrl` (allowing `javascript:` / `data:`), weakened/broken `vercel.json` CSP or security headers, or inline `<script>` additions breaking strict CSP.
- **Flutter Web platform breaks**: importing `dart:io` or calling `Platform.*` in `lib/` without conditional imports/guards.
- **Analyzer failures**: any errors reported by `flutter analyze` on touched or repository-wide Dart sources.
- **Boundary violations**: `lib/core/` or `lib/responsive/` adding new imports from `lib/features/` (especially non-`shared` feature modules).
- **Systemic runtime / navigation bugs**: broken `GoRouter` stacks (e.g., `Home` jump synthesizing `ProjectListScreen`, back navigation trapping the user, `InitialLoadingScreen` hanging), or uncaught crash paths in core flows.
- **Accessibility regressions**: disabling user text scaling (`TextScaler.noScaling` / `textScaleFactor: 1.0`) or layout constraints that clip/overlap essential content on standard viewports.

### Warnings -> Important-fix

Treat as **Important-fix** when the issue does not block compilation today, but creates significant maintainability, performance, or correctness risk:

- **Web scroll & GPU performance regressions**: reverting `Home` to eager `SingleChildScrollView` + `Column`, excessive `RepaintBoundary` layers, nested `ClipRRect`/`Clip.antiAlias` around dynamic lists, or nested scrollables inside cards.
- **Image cache & asset bloat**: `ResizeImage` / `cacheWidth` mismatches against `AppAssets` preload manifests, unresized network images on Web (`Image.network` without `cacheWidth` / `ResizeImage`), upscaling small assets, duplicating non-home assets in `criticalImages`, or oversized lossless `VP8L` WebP assets.
- **Lifecycle & async safety bugs**: undisposed `ScrollController`, `TextEditingController`, `AnimationController`, or `ImageStreamListener`; unguarded `setState` / controller calls after `await`, `Future.delayed`, or `addPostFrameCallback`.
- **Network & error-handling gaps**: `Dio` clients missing `connectTimeout` / `receiveTimeout`, silent failure swallowing on user-triggered actions, or missing retry/fallback states.
- **Token & theme drift**: new code scattering arbitrary inline `Color(0x...)`, `TextStyle(...)`, or magic numbers instead of `context.colorScheme`, `context.textTheme`, `AppColors`, and `AppConstants`.
- **Test hygiene & coverage gaps**: missing unit/widget tests for changed behavior, leaked static caches (`PinterestSection`, `AppSsList`, `InitialLoadingScreen.avoidLoadingScreen`, `SharedPreferences`) between tests, or globally silencing `RenderFlex overflowed` errors.
- **Unused dependencies / bundle bloat**: unused packages in `pubspec.yaml` or un-tree-shaken icon fonts shipped in `build/web/`.

### Notes -> Nice-to-have

Treat as **Nice-to-have** when the issue is primarily about readability, consistency, or minor polish with low immediate risk:

- Small readability, naming, or local helper extraction improvements.
- Documentation sync updates (for example, `docs/enum_values_and_meaning.md` or `AGENTS.md`).
- Optional extra edge-case tests with concrete regression value.

## Exception policy (do NOT report as Error/Warning if justified)

### Non-exemptable rules (never "Accepted exceptions")

Report these when confirmed in scope, even if a comment attempts to justify them (note pre-existing failures separately during diff reviews):

- Security/privacy leaks (secrets, unvalidated `launchUrl` schemes, unsafe CSP changes).
- `flutter analyze` errors.
- Flutter Web platform breaks (`dart:io` / `Platform.*` in `lib/`).
- `lib/core/` or `lib/responsive/` adding new imports from `lib/features/` (note `ThemeTransitionOverlay` currently imports `lib/features/shared/widgets/` as a pre-existing baseline).

### Exemptable findings (may be "Accepted exceptions")

Look for a valid inline rationale comment directly above the code, in `docs/design_choices/`, or in a documented review baseline under `docs/agentic_reviews/` explaining the constraint, trade-off, and revisit condition (for example, intentional brand hex colors, fixed mockup device frame geometry, or temporary `avoid_print` / `ignore` justifications). List valid deviations under **Accepted exceptions** with a pointer to the justification.

## Output report (mandatory path + naming)

Write the report to:

`docs/agentic_reviews/YYYY-MM-DD_<short-subject>_review.md`

Follow the filename rules in root `AGENTS.md`:

- `YYYY-MM-DD` = local report creation date.
- `<short-subject>` = lowercase ASCII kebab-case summary (2-6 words).
- If the file already exists for a separate review, append `_02`, `_03`, etc. before `_review.md` (`YYYY-MM-DD_<short-subject>_02_review.md`). Never overwrite a historical report.
- When updating an existing report, preserve its original filename and creation date. An explicit user-provided path takes precedence.

Helper snippet to pick a collision-safe filename:

```bash
REVIEW_DATE=$(date +%F)
REVIEW_DIR=docs/agentic_reviews
REVIEW_SUBJECT=home-scroll # Replace with the 2-6 word kebab-case subject.
mkdir -p "$REVIEW_DIR"
REVIEW_PATH="$REVIEW_DIR/${REVIEW_DATE}_${REVIEW_SUBJECT}_review.md"
REVIEW_COUNT=2
while test -e "$REVIEW_PATH"; do
  REVIEW_PATH="$REVIEW_DIR/${REVIEW_DATE}_${REVIEW_SUBJECT}_$(printf '%02d' "$REVIEW_COUNT")_review.md"
  REVIEW_COUNT=$((REVIEW_COUNT + 1))
done
echo "$REVIEW_PATH"
```

## Report structure (mandatory)

1) Header
   - Date
   - Scope (Full / Diff vs `<base-ref>`)
   - Branch / commit
   - Policy baseline (`AGENTS.md`, `analysis_options.yaml`, etc.)
   - Commands run
2) **Executive summary** (brief, scaled to the findings)
3) **Must-fix (non-negotiable)** (`None` when empty)
4) **Important-fix** (`None` when empty)
5) **Nice-to-have** (`None` when empty)
6) **Needs confirmation** (`None` when empty)
7) **Accepted exceptions** (`None` when empty; include justification pointers)
8) Appendix (optional): Evidence index / command outputs

Each finding entry must include:

- **Severity:** Must-fix / Important-fix / Nice-to-have
- **Label:** Error / Warning / Note
- **Title**
- **Why it matters** (1-3 concise bullets)
- **Evidence:** `file/path:line-range` (include a tiny snippet only if needed)
- **Scenario** (for complex async, state, navigation, caching, or security findings): actor/source, starting state, trigger, actual result, expected result. Omit for simple findings.
- **Recommendation:** specific and actionable
- **Policy reference:** which `AGENTS.md` section, lint, or convention it violates
- **Evidence status:** `Code-traced` / `Tool-confirmed` / `Code-traced + tool-confirmed`

## Optional review subagents

Subagents are optional and should only be used for **read-heavy** parallel evidence gathering when:

- The user explicitly asks for subagents / parallel review, **and**
- The review spans independent workstreams (for example, full-repo review split across `lib/core` + routing, UI/perf sections, and `web/` + `test/`).

Main-thread ownership (never delegate):

- Scope and base-ref confirmation
- Running `flutter analyze`, `dart format`, and `flutter test`
- Exception-policy and severity decisions
- Deduplicating findings and writing the final report in `docs/agentic_reviews/`

Subagent rules:

- Invoke at most 1-3 short-lived `research` subagents with non-overlapping scopes via `invoke_subagent`.
- Require each subagent to return: Findings, Relevant Files, Constraints, Risks/Unknowns, and Open Questions.
- Open and verify every cited file and line number on the main thread before including a finding in the report.

## Workflow (after scope is confirmed)

### 1) Establish policy baseline

- Read root `AGENTS.md`, `analysis_options.yaml`, `pubspec.yaml`, and `vercel.json` (if web/security files are in scope).
- Check `docs/enum_values_and_meaning.md` if project enums/data are touched.
- Record the enforced baseline in the report header.

### 2) Determine scope-specific file set

**Full review**
- Review `lib/`, `web/`, `test/`, `pubspec.yaml`, `analysis_options.yaml`, `vercel.json`, and `assets/` metadata as relevant.

**Diff review**
- For pending local edits, use `HEAD` as baseline and include staged, unstaged, and relevant untracked files (`git status --short`).
- For a branch comparison, resolve `<base-ref>` locally first (exact local branch, then `origin/<base>`).
- If neither ref exists locally, **stop before reviewing/reporting** and ask the user whether to fetch `git fetch origin <base>:refs/remotes/origin/<base>`. Do not silently downgrade a missing-ref diff review into an unattributed full review.
- Compute changed files with merge-base semantics:
  ```bash
  git diff --name-only --merge-base <base-ref> HEAD
  ```
  Fallback if `--merge-base` is unsupported:
  ```bash
  BASE_SHA=$(git merge-base <base-ref> HEAD)
  git diff --name-only "$BASE_SHA"..HEAD
  ```
- Attribute every candidate as `introduced`, `worsened`, `pre-existing`, or `unknown`. Report introduced/worsened issues as findings; summarize relevant pre-existing issues in a brief baseline note unless they block validation.

### 3) Run static checks and tests sequentially

Run only authorized checks, one at a time (never concurrently in the same worktree):

```bash
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter test
```

- For small diff reviews, scoped `flutter test test/<relevant>_test.dart` is acceptable if full `flutter test` is unnecessary, but record the exact scope run.
- Report a confirmed `flutter analyze` failure introduced by the change as **Must-fix**. Identify pre-existing failures separately.
- Never extrapolate or fabricate results for checks that did not run.

### 4) High-signal inconsistency scans (`grep`)

Use targeted searches to locate candidates; every match is a **candidate**, never a finding by itself.

**Web platform boundaries**
```bash
grep -rnE "dart:io|\bPlatform\." lib
```

**Logging & secrets**
```bash
grep -rnE "\bprint\(|\bdebugPrint\(|dart:developer" lib
grep -rnEi "(token|password|secret|api_key|apiKey|authorization|bearer)" lib web vercel.json
```

**Network, URL launch, & CSP**
```bash
grep -rnE "launchUrl\(|Dio\(|cors-anywhere" lib web vercel.json
```

**Scroll, GPU layers, & image cache**
```bash
grep -rnE "SingleChildScrollView|RepaintBoundary|ClipRRect|Clip\.antiAlias|ResizeImage|cacheWidth|memCacheWidth|Image\.network|FilterQuality\.high" lib
```

**Lifecycle & async safety**
```bash
grep -rnE "AnimationController|TextEditingController|ScrollController|ImageStreamListener|Future\.delayed|addPostFrameCallback" lib
```

**Tokens, theming, & accessibility**
```bash
grep -rnE "Color\(0x|TextStyle\(|TextScaler\.noScaling|textScaleFactor" lib
```

**Boundary & import hygiene**
```bash
grep -rnE "package:portfolio/features/" lib/core lib/responsive
grep -rnE "import '\.\./" lib test
```

**Test hygiene**
```bash
grep -rnE "avoidLoadingScreen|overflowed|HttpOverrides|resetCacheForTest" test
```

### 5) Contextual verification gate

Before promoting any candidate to a finding:

1. Read the full enclosing widget/method and relevant callers/imports; never judge from a single `grep` line.
2. For image caching, compare `AppAssets` preload `cacheWidth` directly against the render site's `cacheWidth` / `ResizeImage` / `memCacheWidth`.
3. For routing/navigation, trace `router.dart` (`context.go` vs `context.push` and `Navbar` back behavior).
4. For diff reviews, verify `introduced` vs `pre-existing` attribution from the diff and merge base.
5. Assign an evidence status (`Code-traced`, `Tool-confirmed`, or `Code-traced + tool-confirmed`) and refresh exact file paths and line numbers before writing the report.
6. Put unresolved candidates under **Needs confirmation** with the missing evidence and smallest check to resolve them.

### 6) Apply exception policy and write the report

- Move policy-permitted, justified deviations into **Accepted exceptions** with pointers.
- Write the single final report to `docs/agentic_reviews/YYYY-MM-DD_<short-subject>_review.md` using the mandatory structure.

## Guardrails

- Do not modify source code during a review unless the user explicitly asks you to apply fixes.
- Redact any secrets or PII if discovered; never echo raw sensitive values into the report.
- Only cite file paths, line numbers, symbols, and command outputs directly observed in this session.
