---
name: plan-first
description: >-
  Plan-first implementation workflow for Portfolio_Flutter. Use when asked to
  plan before coding or follow a plan-clarify-finalize-Go workflow: writes a
  grounded plan in docs/agentic_plans/, collects Open Questions with recommended
  answers, finalizes on user confirmation, waits for explicit "Go" before
  editing code, and maintains a Live Progress Tracker for multi-phase plans.
---

# Plan-First (Portfolio Flutter) — Agentic Workflow

Use this skill when the user wants a **plan-first** approach:
**plan -> clarify -> finalize -> explicit Go -> implement**.

This applies to:
- New sections, screens, or project-page features
- `GoRouter` navigation or back-stack changes
- Image preloading, scroll/GPU performance, or asset refactors
- `PinterestSection` / `Dio` / URL-handling or `vercel.json` CSP changes
- Theme/token/responsive layout refactors or multi-file test suites

## Core rules (non-negotiable)

- **Do NOT start implementation** until the plan's **Open Questions** section is empty (explicitly marked **`None for Phase 1 implementation.`** or **`None for this phase.`**).
- Even after **Open Questions** is resolved and the plan is finalized, do **NOT** start coding until the user explicitly says **"Go"** (or equivalent).
- Every open question must include a concise `Recommended answer:` plus one-sentence `Reasoning:` grounded in repo evidence or `AGENTS.md`, unless there is genuinely no safe default (in which case state why).
- For plans with more than one implementation phase, keep the plan file live during implementation with a **Live Progress Tracker** section at the very end. Omit the tracker for simple single-phase plans unless requested.
- If implementation reveals a material surprise not found during planning, add a **Surprises & Discoveries** section immediately above the **Live Progress Tracker**. If it alters approved behavior, routes, CSP/security, public models/enums, or dependencies, update the plan, reopen **Open Questions**, and pause for user confirmation.
- Surface material design or capability gaps directly in the plan as either a recommended enabling decision or a precise open question—never bury them as passive caveats.

Treat "gap" broadly: missing module ownership boundaries, navigation/back-stack seams, `AppAssets` cache-key mismatches, URL validation gaps, missing `Dio` timeouts/error fallback states, testability hooks (`resetCacheForTest`, `avoidLoadingScreen`), or responsive/accessibility constraints.

## Optional review/planning scouts

Subagents are optional and should stay **read-only**, narrow, and bounded. Only spawn 1-3 `research` subagents via `invoke_subagent` when the user asks for parallel/delegated exploration or the feature spans independent areas (for example, `router.dart` + `navbar`, UI/theme + responsive layout, and `test/` coverage).

- Keep the main thread as the single owner of user communication and the plan file in `docs/agentic_plans/`.
- Require scouts to return distilled findings, relevant file paths, constraints, and risks—never competing plan drafts or code patches.
- Open and verify referenced files on the main thread before citing them in the plan.

## Workflow

### 1) Discover & ground the plan (read-only phase)

Run only the minimal commands needed to ground the plan in actual code:

- Read root `AGENTS.md` plus relevant files for the area (`pubspec.yaml`, `analysis_options.yaml`, `vercel.json`, `docs/enum_values_and_meaning.md`).
- Targeted search and file inspection:
  ```bash
  grep -rnE "<keyword>" lib test
  find lib test -maxdepth 4 -type f
  sed -n '1,150p' <file>
  ```
- Inspect relevant boundaries:
  - `lib/core/` (`assets/app_assets.dart`, `constants/app_colors.dart`, `constants/app_constants.dart`, `themes/`)
  - `lib/responsive/responsive.dart`
  - `lib/features/shared/` (`extension/router.dart`, `extension/theme_extension.dart`, `utils/`, `widgets/`)
  - Target feature under `lib/features/<feature>/`
  - `web/` (`index.html`, `spa_redirect.js`, `404.html`) and `vercel.json`
  - `test/helpers/` (`test_app.dart`, `mock_http.dart`), `test/unit/`, `test/routing/`, `test/widget_test.dart`

Capture in the plan:
- What already exists (screens, widgets, `ThemeProvider`, `GoRouter` routes, `AppAssets` entries, existing tests).
- Module ownership (`lib/core/` vs `lib/responsive/` vs `lib/features/shared/` vs specific `lib/features/<feature>/`), respecting `core`/`responsive` -> `features` boundary rules.
- Flutter Web & performance constraints: no `dart:io`/`Platform.*` in `lib/`, `NoTransitionPage` on Web, `CustomScrollView` + `SliverSectionScroller` preservation, `AppAssets` `cacheWidth` alignment with `ResizeImage`/`memCacheWidth`, controller/listener disposal, and `mounted` guards.
- Responsive & accessibility constraints: `Responsive` breakpoints (`390x844` mobile, `820x1180` tablet, `1440x900` desktop), bounded text layouts (`Expanded`/`Flexible`/`Wrap`), user text scaling preserved (no `TextScaler.noScaling`), tooltips/semantics, and hit targets.
- Security & network constraints: `http`/`https` URL allowlisting with non-empty host before `launchUrl`, `Dio` timeouts + error/retry UI, `vercel.json` CSP alignment without inline `<script>`.
- Explicit **in-scope** vs **non-goals / deferred** boundaries.
- Material capability gaps discovered during exploration, classified as:
  - non-negotiable for correctness
  - optional but strongly recommended
  - safe to defer

### 2) Create or update the plan file

Write to:

```text
docs/agentic_plans/YYYY-MM-DD_<short-subject>_plan.md
```

Follow the **Agent plan and review filenames** rules in root `AGENTS.md`:

- `YYYY-MM-DD` = local creation date.
- `<short-subject>` = meaningful lowercase ASCII kebab-case summary (2-6 words).
- If a separate plan already uses that filename, append `_02`, `_03`, etc. before `_plan.md` (`YYYY-MM-DD_<short-subject>_02_plan.md`). Never overwrite an existing historical plan.
- When updating an existing plan, preserve its filename and original creation date.
- An explicit user-provided path/filename takes precedence.

Helper snippet for a collision-safe plan filename:

```bash
PLAN_DATE=$(date +%F)
PLAN_DIR=docs/agentic_plans
PLAN_SUBJECT=project-filter-search # Replace with 2-6 word kebab-case subject.
mkdir -p "$PLAN_DIR"
PLAN_PATH="$PLAN_DIR/${PLAN_DATE}_${PLAN_SUBJECT}_plan.md"
PLAN_COUNT=2
while test -e "$PLAN_PATH"; do
  PLAN_PATH="$PLAN_DIR/${PLAN_DATE}_${PLAN_SUBJECT}_$(printf '%02d' "$PLAN_COUNT")_plan.md"
  PLAN_COUNT=$((PLAN_COUNT + 1))
done
echo "$PLAN_PATH"
```

Include `Date: YYYY-MM-DD` in the plan header.

### 3) Required plan structure

Include the following sections (omit or mark `None.` for sections genuinely not applicable, such as `Assets & Dependencies` if untouched, while keeping headings clear):

1. **Goal**
2. **Current State**
   - Existing screens, widgets, models/enums, `ThemeProvider`, `GoRouter` routes, `AppAssets`, and existing tests.
3. **Affected Modules & Files**
   - `lib/core/`, `lib/responsive/`, `lib/features/shared/`, `lib/features/<feature>/`, `web/`, `vercel.json`, `assets/`, `docs/`, `test/`
4. **UI / UX & Performance Scope**
   - Screens, widgets, and visual hierarchy
   - Theming & tokens (`lightmode`, `darkmode`, `context.colorScheme`, `context.textTheme`, `AppColors`, `AppConstants`)
   - Responsive behavior across mobile (`390x844`), tablet (`820x1180`), and desktop (`1440x900`)
   - Accessibility (preserve user text scaling, semantics/tooltips, `>= 48x48` touch targets where practical)
   - Scroll, GPU & image-cache performance (`SliverList` / `SliverSectionScroller`, avoiding redundant `RepaintBoundary`/`ClipRRect`, `cacheWidth`/`ResizeImage` parity)
5. **State, Routing & Lifecycle**
   - Local state vs `ThemeProvider` / shared state
   - `GoRouter` routes (`context.go` vs `context.push`, `Navbar` back behavior, `InitialLoadingScreen.avoidLoadingScreen` deep links)
   - Controller/listener disposal and async `mounted` guards
6. **Data, Network & Web Security (if applicable)**
   - Models/enums (`project_enums.dart` + `docs/enum_values_and_meaning.md` sync)
   - `Dio` timeouts, loading/error/retry states
   - URL scheme validation (`http`/`https` + non-empty host) and `vercel.json` CSP/security header updates
7. **Assets & Dependencies (if applicable)**
   - New or updated assets (prefer lossy `VP8` WebP, sized to display dimensions)
   - `AppAssets.criticalImages` vs `secondaryImages` placement and `cacheWidth`
   - Any `pubspec.yaml` changes with one-line Web bundle-size justification
8. **Implementation Plan**
   - Step-by-step phases (single phase or numbered multi-phase)
   - Exact file paths and concrete class/method names
9. **Testing & Verification Plan**
   - Unit tests (`test/unit/`), routing tests (`test/routing/`), widget/viewport tests (`test/helpers/test_app.dart` + `TestHttpOverrides`)
   - Static-cache cleanup (`resetAppTestState()`) and real font loading (`loadAppFontsForTest()`)
   - **Verification scope** subsection listing exact commands in sequential order:
     1. Focused tests: `flutter test test/<target>_test.dart`
     2. Full test suite: `flutter test`
     3. Format check: `dart format --output=none --set-exit-if-changed lib test`
     4. Analyzer: `flutter analyze`
     5. Web release build (`flutter build web --release`) only if requested/approved
10. **Non-Goals / Deferred Work**
11. **Capability Gaps / Suggested Enablers**
    - Missing seams, testability hooks, token/accessibility gaps, or data/route adjustments that materially improve correctness. Write `None identified.` if truly none.
12. **Open Questions**
    - 1-5 precise, blocking questions only
    - Each question includes `Recommended answer:` and `Reasoning:`
13. **Decisions (Confirmed)**
    - Leave empty until user answers
14. **Surprises & Discoveries**
    - Add only during implementation, and only if a material surprise occurs; place immediately above the tracker
15. **Live Progress Tracker**
    - Only for multi-phase plans; must be the final section

### 4) Style & correctness rules

- Keep the plan **concrete and grounded** in verified repo paths (for example, `lib/features/shared/extension/router.dart`, not "update routing").
- Respect `AGENTS.md` dependency boundaries (`lib/core/` and `lib/responsive/` must not add couplings to `lib/features/`, and no `dart:io` in `lib/`).
- Write absolute dates (`YYYY-MM-DD`) instead of relative words like "today" or "tomorrow".
- Do not invent new state-management frameworks, routing libraries, or dependencies unless explicitly proposed and justified in **Open Questions** / **Decisions (Confirmed)**.
- In **Open Questions**, `Recommended answer:` must select a concrete option (not summarize options neutrally), and `Reasoning:` must be one concise sentence tied to repo evidence, `AGENTS.md`, UX, or maintainability.
- Whenever **Open Questions** has questions, include this answer shorthand block:

```markdown
Answer shorthand:
- Write `accept recommendations` or `all recs` to approve every recommended answer.
- Write `Q2 rec` to approve the recommendation for question 2.
- Write `Q3 B` to choose option B for question 3.
- Write `all recs except Q3 B` to approve all recommendations except the listed override(s).
```

Example question:

```markdown
1. Should tapping a project card from `Home` keep `context.go` or push onto the stack?
   - A: Keep `context.go('/home/projects/$id')` from `Home` and `context.push` from `ProjectListScreen`
   - B: Use `context.push` everywhere
   - Recommended answer: A
   - Reasoning: Preserves `AGENTS.md` routing policy so `Navbar` back from a Home jump returns straight to `Home` without synthesizing `ProjectListScreen`.
```

- For multi-phase plans, **Live Progress Tracker** uses a Markdown checklist (no tables) with local timestamp + timezone on completed items and undated pending items:

```markdown
- [x] (2026-12-03 18:10 IST) Phase 1: Add unit tests and URL validation helper.
- [ ] Phase 2: Wire responsive filter UI and widget tests.
- [ ] Phase 3: Run sequential format, analyze, and full test verification (completed: X; remaining: Y).
```

- When **Surprises & Discoveries** is needed during implementation, keep entries concise:

```markdown
- Observation: <what was discovered>
  Evidence: <file, test, or runtime signal>
  Impact: <why it matters>
  Action: <plan adjustment or pause for confirmation>
```

### 5) Gate: pause for Open Questions

After writing the plan file:

- Tell the user the exact path to the plan file (`docs/agentic_plans/...`).
- Ask them to answer the **Open Questions** (either directly in the plan file or by replying in chat), noting the shorthand options (`all recs`, `all recs except Qn <choice>`).
- Highlight any recommended enabling changes in the handoff message so they are easy to review.
- Do **not** start coding.

### 6) After user answers: finalize the plan (still no coding)

When the user replies with answers or says they updated the plan:

1. Re-read the plan file.
2. Parse any shorthand (`accept recommendations`, `all recs`, `use recommended`, `Qn rec`, `Qn A/B/C`, `all recs except Qn ...`). If shorthand conflicts with a free-form answer, prefer the free-form answer and note the interpretation in **Decisions (Confirmed)**.
3. Move resolved items from **Open Questions** -> **Decisions (Confirmed)**.
4. Update affected plan sections to reflect confirmed decisions.
5. Set **Open Questions** to:
   ```markdown
   None for Phase 1 implementation.
   ```
   (or `None for this phase.`)
6. If the plan has multiple phases, ensure **Live Progress Tracker** is present at the very end.

If any ambiguity remains, add only the remaining blocking question(s) and repeat the Open Questions gate.

Once resolved, say:

> **"Plan finalized; ready for Go."**

Do **not** start coding in the same turn.

### 7) Gate: wait for explicit "Go" before coding

When the user replies with **"Go"** (or equivalent explicit approval to start):

1. Re-read the plan file.
2. Confirm **Open Questions** is empty (`None for ...`).
3. For multi-phase plans, confirm **Live Progress Tracker** exists at the end (add it if missing).
4. Implement according to the plan, updating **Live Progress Tracker** as each phase completes, when pausing, and before your final summary.
5. If a material surprise arises, record it in **Surprises & Discoveries** above the tracker; pause and reopen **Open Questions** if it changes approved scope, contracts, routes, CSP/security, or dependencies.
6. Run `flutter test`, `dart format --output=none --set-exit-if-changed lib test`, and `flutter analyze` sequentially before finishing, and use the `AGENTS.md` final response format (`Changed:`, `Validation:`, `Notes:`).

## Guardrails

- Do not weaken `AGENTS.md` rules, `core`/`responsive` -> `features` boundaries, or `vercel.json` CSP/security headers without an explicit decision.
- Do not hardcode secrets, PII, or unvalidated remote URLs.
- Do not start coding while questions remain, or before explicit **"Go"** after finalizing.
- Never extrapolate or fabricate file paths, symbols, or command output.

## Example prompts that should trigger this skill

- "Plan first, then add search filtering to the projects screen."
- "Before coding, write a plan for refactoring Pinterest caching and wait for confirmation."
- "Create an implementation plan for the new case-study layout in `AppPage`."
- "Design a multi-phase plan to optimize Web assets and image preloading."
