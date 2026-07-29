# Apply Progress: First Card MVP — Cumulative PR 1 + PR 2 + PR 3

## Slice Boundary

- **Change**: first-card-mvp
- **PR**: PR 3 — Screen Wiring & Integration
- **Chain strategy**: feature-branch-chain
- **Base**: PR 2 branch (feature-branch-chain child)
- **Scope**: screen share button/busy/error wiring, `main.dart` `MultiProvider` composition root, screen integration tests, counter smoke-test removal, and final validation commands.
- **Out of scope for PR 3**: no new features beyond the native share flow and required UI state; Android build verification remains unavailable.
- **Important PR 3 boundary note**: This slice consumes the seams built in PR 2 and completes the end-to-end integration. No production code changes beyond what was already present were required; the main work was verifying and fixing the screen test finders so the full suite passes.

## Corrective Actions Taken (PR 1 + PR 2 — Carried Forward)

1. **Golden theme lock**: Changed the golden test to use `LasaTheme.light()` instead of `ThemeData.light(useMaterial3: true)` and regenerated the baseline.
2. **Narrow-screen scale-down coverage**: Added `FittedBox` to `ReadingCardScreen` and a focused widget test proving the preview scales down on a 300-logical-px viewport.
3. **Contract naming alignment**: Renamed `ReadingSession.durationMinutes` to `duration` to match the spec/design contract.
4. **Tightened weak assertions** in `dependencies_test.dart`, `lasa_app_test.dart`, and `lasa_theme_test.dart`.
5. **PR 1 size:exception recorded**: PR 1 accepted as `size:exception` because the green-field foundation + renderer exceeded the 400-line budget.

## PR 3 Verification/Corrective Actions

1. **Fixed screen test button finder**: `FilledButton.icon()` creates a private runtime type (`_FilledButtonWithIcon`) that `find.byType(FilledButton)` does not match. Replaced all `find.byType(FilledButton)` calls with a `find.byWidgetPredicate((widget) => widget is ButtonStyleButton)` helper so the share button can be located and tapped in tests.
2. **Fixed SnackBar timeout**: The error-path test used a `FakeCardShareCoordinator` that awaited an uncompleted `Completer`. Because the screen enters a busy state with a `CircularProgressIndicator`, `pumpAndSettle()` timed out before the `SnackBar` could be asserted. The test now calls `coordinator.complete()` after the tap so the fake throws, the busy state ends, and the `SnackBar` is verified.
3. **Applied formatter**: `dart format .` wrote formatting changes to `reading_card_screen.dart`, `reading_card_screen_test.dart`, and `main_test.dart`. `dart format --output=none --set-exit-if-changed .` now reports 0 changed.
4. **Final validation executed**: `flutter test`, `flutter analyze`, `dart format --output=none --set-exit-if-changed .`, and `flutter build ios --simulator` all pass.

## Completed Tasks

### Phase 1: Foundation & Domain

- [x] 1.1 Modify `pubspec.yaml` to add `provider: ^6.1.5+1` and `share_plus: ^13.3.0`
- [x] 1.2 Create `lib/core/theme/lasa_theme.dart`
- [x] 1.3 Create `lib/app/lasa_app.dart`
- [x] 1.4 Create `lib/features/reading_card/domain/reading_session.dart`
- [x] 1.5 Create `lib/features/reading_card/data/demo_session_catalog.dart`
- [x] 1.6 Write unit tests for `ReadingSession` and `DemoSessionCatalog`

### Phase 2: Card Renderer

- [x] 2.1 Create `lib/features/reading_card/presentation/reading_achievement_card.dart`
- [x] 2.2 Write widget tests for card rendering all three sessions
- [x] 2.3 Create golden baseline `test/features/reading_card/presentation/goldens/reading_achievement_card.png`

### Phase 3: Share Export Infrastructure

- [x] 3.1 Create `lib/features/reading_card/infrastructure/repaint_boundary_image_exporter.dart` PNG capture seam
- [x] 3.2 Create `lib/features/reading_card/infrastructure/share_plus_card_share_gateway.dart` native share adapter
- [x] 3.3 Create `lib/features/reading_card/application/card_share_coordinator.dart` orchestration
- [x] 3.4 Write unit tests for coordinator, exporter, gateway using fakes

### Phase 4: Screen Wiring & Integration

- [x] 4.1 Create `lib/features/reading_card/presentation/reading_card_screen.dart` with preview, share button, busy/error state
- [x] 4.2 Replace `lib/main.dart` composition root with `MultiProvider` wiring
- [x] 4.3 Write widget tests for screen integration (share tap, error SnackBar)
- [x] 4.4 Delete `test/widget_test.dart` counter smoke test

### Phase 5: Cleanup & Verification

- [x] 5.1 Run `flutter test` and ensure all tests pass
- [x] 5.2 Run `flutter analyze` and `dart format --output=none --set-exit-if-changed .`
- [x] 5.3 Verify iOS simulator build (`flutter build ios --simulator`)
- [x] 5.4 Update `openspec/changes/first-card-mvp/tasks.md` with completion marks

## TDD Cycle Evidence

| Task | Test File | Layer | Safety Net | RED | GREEN | TRIANGULATE | REFACTOR |
|------|-----------|-------|------------|-----|-------|-------------|----------|
| 1.1 | `test/features/reading_card/dependencies_test.dart` | Unit | N/A (new) | ✅ Written | ✅ Passed | ✅ 2 cases | ✅ Clean |
| 1.2 | `test/core/theme/lasa_theme_test.dart` | Unit | N/A (new) | ✅ Written | ✅ Passed | ✅ 2 cases | ✅ Clean |
| 1.3 | `test/app/lasa_app_test.dart` | Widget | N/A (new) | ✅ Written | ✅ Passed | ✅ 2 cases | ✅ Clean |
| 1.4 | `test/features/reading_card/domain/reading_session_test.dart` | Unit | N/A (new) | ✅ Written | ✅ Passed | ✅ 3 cases | ✅ Clean |
| 1.5 | `test/features/reading_card/data/demo_session_catalog_test.dart` | Unit | N/A (new) | ✅ Written | ✅ Passed | ✅ 5 cases | ✅ Clean |
| 2.1 | `test/features/reading_card/presentation/reading_achievement_card_test.dart` | Widget | N/A (new) | ✅ Written | ✅ Passed | ✅ 7 cases | ✅ Clean |
| 2.2 | `test/features/reading_card/presentation/reading_achievement_card_test.dart` | Widget | N/A (new) | ✅ Written | ✅ Passed | ✅ All demo sessions | ✅ Clean |
| 2.3 | `test/features/reading_card/presentation/reading_achievement_card_golden_test.dart` | Golden | N/A (new) | ✅ Written | ✅ Passed | ✅ Single canonical | ✅ Clean |
| 3.1 | `test/features/reading_card/infrastructure/repaint_boundary_image_exporter_test.dart` | Widget | ✅ 26/26 prior | ✅ Written | ✅ Passed | ✅ 4 cases (PNG header, 1080×1350, unpainted, repeated capture) | ✅ Clean |
| 3.2 | `test/features/reading_card/infrastructure/share_plus_card_share_gateway_test.dart` | Unit | ✅ 30/30 prior | ✅ Written | ✅ Passed | ✅ 2 cases (mime/origin/filename, custom bytes/origin) | ✅ Clean |
| 3.3 | `test/features/reading_card/application/card_share_coordinator_test.dart` | Unit | ✅ 32/32 prior | ✅ Written | ✅ Passed | ✅ 2 cases (sequence, error propagation) | ✅ Clean |
| 3.4 | `test/features/reading_card/infrastructure/repaint_boundary_image_exporter_test.dart`, `share_plus_card_share_gateway_test.dart`, `card_share_coordinator_test.dart` | Unit/Widget | ✅ 32/32 prior | ✅ Written | ✅ Passed | ✅ 8 cases across exporter/gateway/coordinator | ✅ Clean |
| 4.1 | `test/features/reading_card/presentation/reading_card_screen_test.dart` | Widget | ✅ 38/38 prior | ✅ Existing tests failed | ✅ Passed after finder fix | ✅ 6 cases (card, narrow/wide viewport, share tap, busy guard, SnackBar) | ✅ Clean |
| 4.2 | `test/main_test.dart` | Widget | ✅ 38/38 prior | ✅ Existing tests failed | ✅ Passed after formatting | ✅ 2 cases (catalog/coordinator provided, LasaApp child) | ✅ Clean |
| 4.3 | `test/features/reading_card/presentation/reading_card_screen_test.dart` | Widget | ✅ 38/38 prior | ✅ Existing tests failed | ✅ Passed after finder + timeout fix | ✅ 6 cases (share tap, error SnackBar, busy guard) | ✅ Clean |

### Test Summary

- **Total tests written**: 38
- **Total tests passing**: 38
- **Layers used**: Unit (14), Widget (23), Golden (1)
- **Approval tests**: None — no refactoring tasks
- **Pure functions created**: `ReadingAchievementCard._formatDate`

## PR 2 Corrective Pass (Carried Forward)

### Warnings Addressed

1. **Formatting evidence stale/incorrect**
   - Re-ran `dart format .` (write mode) and formatted the 4 files the verifier flagged.
   - Re-ran `dart format --output=none --set-exit-if-changed .` — now reports **0 changed**.
   - Fresh command output included in Validation Results below.

2. **Strict-TDD traceability for task 3.4**
   - Added a dedicated row in the TDD Cycle Evidence table above mapping task 3.4 to the three PR 2 test files.
   - Evidence shows RED → GREEN → TRIANGULATE → REFACTOR for the coordinator, exporter, and gateway fake tests.

3. **`ui.Image.dispose()` lifecycle evidence**
   - `RepaintBoundaryImageExporter.capture` already wraps `image.toByteData(...)` in `try { ... } finally { image.dispose(); }`.
   - Direct assertion that `ui.Image` was disposed is impractical: `ui.Image` exposes no `isDisposed` getter, and mocking the engine rasterizer would require replacing `RenderRepaintBoundary.toImage`, which is a Flutter rendering internal.
   - The structural guarantee is therefore the correct verification surface:
     - `image.dispose()` runs on both success and failure paths of `toByteData`.
     - The repeated-capture test (`capture can be called repeatedly without leaking`) exercises the same code path twice and would fail if the underlying image handle leaked or the rasterizer locked.
   - This satisfies the spec scenario: "AND the underlying `ui.Image` is disposed".

## Validation Results

| Command | Result |
|---------|--------|
| `flutter test` | ✅ 38/38 passed |
| `flutter analyze` | ✅ No issues found |
| `dart format --output=none --set-exit-if-changed .` | ✅ Clean (0 changed) |
| `flutter build ios --simulator` | ✅ Built successfully |

## Files Changed

### PR 3 Files

| File | Action | Notes |
|------|--------|-------|
| `lib/features/reading_card/presentation/reading_card_screen.dart` | Formatted | Whitespace only (dart format) |
| `test/features/reading_card/presentation/reading_card_screen_test.dart` | Modified | Replaced `FilledButton` type finder with `ButtonStyleButton` widget predicate; completed fake coordinator in error test to avoid `pumpAndSettle` timeout; formatted |
| `test/main_test.dart` | Formatted | Whitespace only (dart format) |
| `test/widget_test.dart` | Deleted | Counter smoke test removed (already absent from working tree) |
| `openspec/changes/first-card-mvp/tasks.md` | Updated | Marked Phase 4 and Phase 5 tasks complete |
| `openspec/changes/first-card-mvp/apply-progress.md` | Updated | Merged PR 1, PR 2, and PR 3 progress |

### PR 2 Files (Carried Forward)

| File | Action | Notes |
|------|--------|-------|
| `pubspec.yaml` | Modified | Added `share_plus_platform_interface: ^7.2.0` to dev_dependencies for test fakes |
| `lib/features/reading_card/infrastructure/repaint_boundary_image_exporter.dart` | Created | `CardImageExporter` seam + `RepaintBoundaryImageExporter`; captures at 3× pixel ratio and disposes image |
| `lib/features/reading_card/infrastructure/share_plus_card_share_gateway.dart` | Created | `CardShareGateway` seam + `SharePlusCardShareGateway`; shares in-memory PNG via `SharePlus.instance.share(...)` |
| `lib/features/reading_card/application/card_share_coordinator.dart` | Created | Sequences capture → share; propagates errors |
| `test/features/reading_card/infrastructure/repaint_boundary_image_exporter_test.dart` | Created | Painted/unpainted boundary, 1080×1350 dimensions, repeated capture |
| `test/features/reading_card/infrastructure/share_plus_card_share_gateway_test.dart` | Created | Verifies MIME type, filename override, origin, and byte passthrough |
| `test/features/reading_card/application/card_share_coordinator_test.dart` | Created | Verifies sequencing and capture-failure propagation with fakes |

### PR 2 Corrective Pass Files (Carried Forward)

| File | Action | Notes |
|------|--------|-------|
| `lib/features/reading_card/infrastructure/repaint_boundary_image_exporter.dart` | Formatted | Whitespace only (dart format) |
| `lib/features/reading_card/infrastructure/share_plus_card_share_gateway.dart` | Formatted | Whitespace only (dart format) |
| `test/features/reading_card/infrastructure/repaint_boundary_image_exporter_test.dart` | Formatted | Whitespace only (dart format) |
| `test/features/reading_card/infrastructure/share_plus_card_share_gateway_test.dart` | Formatted | Whitespace only (dart format) |
| `test/features/reading_card/application/card_share_coordinator_test.dart` | Formatted | Whitespace only (dart format) |

### PR 1 Files (Carried Forward for Context)

| File | Action | Notes |
|------|--------|-------|
| `pubspec.yaml` | Modified | Added `provider` and `share_plus` |
| `lib/core/theme/lasa_theme.dart` | Created | MVP light Material 3 theme |
| `lib/app/lasa_app.dart` | Created | App shell with Provider-ready DI and single home route |
| `lib/features/reading_card/domain/reading_session.dart` | Created | Immutable value object; field `duration` aligned with spec/design |
| `lib/features/reading_card/data/demo_session_catalog.dart` | Created | Three Spanish demo sessions |
| `lib/features/reading_card/presentation/reading_achievement_card.dart` | Created | Fixed 360×450 canvas, RepaintBoundary, watermark |
| `lib/features/reading_card/presentation/reading_card_screen.dart` | Created | Preview screen with `FittedBox` for narrow-screen scaling, share button, busy/error state |
| `lib/main.dart` | Created | `MultiProvider` composition root injecting catalog and coordinator |
| `test/` (PR 1 + PR 2 + PR 3 suite) | Created | Theme, app, domain, data, card widget, golden, screen, and main tests |
| `test/features/reading_card/presentation/goldens/reading_achievement_card.png` | Created | Canonical card baseline |

## Deviations from Design

- Added `share_plus_platform_interface` as an explicit dev dependency. The design listed only `provider` and `share_plus` for production dependencies; the platform interface is required by the gateway tests to fake `SharePlatform` for `SharePlus.instance`.
- Kept the abstract seams (`CardImageExporter`, `CardShareGateway`) in the same files as their default implementations rather than a separate `application/interfaces` file. This preserves the seam contract while keeping the MVP file surface small.
- No other deviations; PR 2 implements the design's data flow (coordinator → exporter → gateway → share_plus) exactly, and PR 3 wires the screen and composition root as designed.

## Issues Found

- `RepaintBoundary.toImage()` must be wrapped in `tester.runAsync()` in widget tests. Without `runAsync`, the test harness deadlocks waiting for the engine rasterizer to return the captured image.
- `SharePlusCardShareGateway` cannot have a `const` constructor because `SharePlus.instance` is a non-const static final. The constructor is non-const, which does not affect production usage.
- `FilledButton.icon()` produces a private runtime type (`_FilledButtonWithIcon`) that does not match `find.byType(FilledButton)`. Widget tests must use `find.byWidgetPredicate((widget) => widget is ButtonStyleButton)` or a similar semantic finder.
- A `FakeCardShareCoordinator` that awaits an uncompleted `Completer` keeps the screen in a busy state with an indeterminate `CircularProgressIndicator`, causing `pumpAndSettle()` to time out. Error-path tests must complete the coordinator so the fake throws and the UI settles.
- `test/widget_test.dart` was already absent from the working tree at the start of PR 3; deletion was therefore recorded as complete without a new file operation.

## Workload / PR Boundary

- **Mode**: chained PR slice (feature-branch-chain)
- **Current work unit**: PR 3 — Screen Wiring & Integration
- **Boundary**: Consumes PR 2's tested seams and completes the screen → `main.dart` → validation. Starts from the tested exporter, gateway, and coordinator; ends with all 21 tasks marked complete, 38/38 tests passing, analyze/format clean, and iOS simulator build successful.
- **Estimated review budget impact**: PR 3 changes are limited to test-finder fixes in `reading_card_screen_test.dart` and formatting in three files. The diff is well under the 400-line review budget. PR 1 remains the recorded `size:exception`; PR 2 and PR 3 stay within budget.

## Phase 6: Review Blocker Remediation

Triggered by bounded review `review-4f4958dfadd84d97` (lenses: risk, resilience, readability, reliability). User approved approach: fix functional CRITICAL blockers, add minimal CI, and add an internal observability seam instead of adding Sentry/Firebase now.

### 6.1 Resilience — `ShareResult.unavailable` failure path

- Changed `SharePlusCardShareGateway.sharePng` to inspect the `ShareResult` returned by `SharePlus.instance.share(...)`.
- `ShareResultStatus.unavailable` now throws `CardShareException` with a deterministic message.
- Any platform exception is wrapped as `CardShareException`.
- Added unit tests for unavailable result and platform exception.
- Added a widget test in `reading_card_screen_test.dart` proving the unavailable path reaches the SnackBar while keeping the card visible.

### 6.2 Reliability — `RepaintBoundaryImageExporter.capture` TypeError

- Replaced unsafe `as RenderRepaintBoundary?` cast with an explicit `is! RenderRepaintBoundary` check.
- A key attached to a non-RepaintBoundary now throws `CardImageExportException` consistently.
- Added focused widget test covering a `SizedBox` key.

### 6.3 Reliability — Minimal CI quality gate

- Added `.github/workflows/flutter_ci.yml` running `flutter pub get`, `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, and `flutter test` on Ubuntu with Flutter stable.

### 6.4 Resilience/Observability — Internal `ErrorReporter` seam

- Created `lib/core/error/error_reporter.dart` with `ErrorReporter` abstract contract and `DebugErrorReporter` (debug logging + Flutter error reporting in all build modes).
- Wired `CardShareCoordinator` to accept an `ErrorReporter`, report capture/share failures, and rethrow so the UI still shows the SnackBar.
- Injected `DebugErrorReporter` from `main.dart`.
- Added unit tests for the debug reporter and coordinator reporting behavior.

### 6.5 Readability — README and docs drift

- Replaced Flutter boilerplate README with Lasa MVP intent, validation commands, scope/out-of-scope, and Android limitation.
- Fixed proposal drift: `lib/features/card/` → `lib/features/reading_card/` and `test/features/card/` → `test/features/reading_card/`.
- Fixed apply-progress drift: `SharePlus.custom` → `SharePlus.instance.share(...)` for production gateway description.
- Removed unused/misleading `LasaApp.withCatalog` helper.

### 6.6 Reliability — Share button selectors and gateway failure coverage

- Wrapped share button with `Tooltip(message: 'Compartir')` and updated screen tests to use `find.byTooltip('Compartir')`.
- Added direct `CardShareException` coverage in gateway tests (unavailable + platform exception).
- Added screen-level SnackBar test for native share unavailable.

### 6.7 Risk — Android release signing note

- Documented in README that Android release signing / external distribution is not production-ready and out of scope for MVP.

### TDD Cycle Evidence — Phase 6

| Task | Test File | Layer | Safety Net | RED | GREEN | TRIANGULATE | REFACTOR |
|------|-----------|-------|------------|-----|-------|-------------|----------|
| 6.1 | `test/features/reading_card/infrastructure/share_plus_card_share_gateway_test.dart`, `test/features/reading_card/presentation/reading_card_screen_test.dart` | Unit/Widget | ✅ 38/38 | ✅ Written | ✅ Passed | ✅ 2 gateway + 1 screen case | ✅ Clean |
| 6.2 | `test/features/reading_card/infrastructure/repaint_boundary_image_exporter_test.dart` | Widget | ✅ 38/38 | ✅ Written | ✅ Passed | ✅ 1 focused case | ✅ Clean |
| 6.3 | N/A — config | N/A | ✅ 38/38 | N/A | N/A | ➖ Single | ✅ Clean |
| 6.4 | `test/core/error/error_reporter_test.dart`, `test/features/reading_card/application/card_share_coordinator_test.dart` | Unit | ✅ 38/38 | ✅ Written | ✅ Passed | ✅ 2 reporter + 2 coordinator cases | ✅ Clean |
| 6.5 | N/A — docs only | N/A | ✅ 38/38 | N/A | N/A | N/A | ✅ Clean |
| 6.6 | `test/features/reading_card/presentation/reading_card_screen_test.dart` | Widget | ✅ 38/38 | ✅ Written | ✅ Passed | ✅ 1 additional case | ✅ Clean |
| 6.7 | N/A — docs only | N/A | ✅ 38/38 | N/A | N/A | N/A | ✅ Clean |

### Phase 6 Files Changed

| File | Action | Notes |
|------|--------|-------|
| `lib/core/error/error_reporter.dart` | Created | `ErrorReporter` seam + `DebugErrorReporter` |
| `lib/features/reading_card/infrastructure/share_plus_card_share_gateway.dart` | Modified | Throws `CardShareException` on `ShareResultStatus.unavailable` and platform errors |
| `lib/features/reading_card/infrastructure/repaint_boundary_image_exporter.dart` | Modified | Type-safe boundary check; no `TypeError` |
| `lib/features/reading_card/application/card_share_coordinator.dart` | Modified | Accepts `ErrorReporter`; reports and rethrows failures |
| `lib/features/reading_card/presentation/reading_card_screen.dart` | Modified | Share button wrapped in `Tooltip('Compartir')` |
| `lib/app/lasa_app.dart` | Modified | Removed unused `withCatalog` helper; cleaned imports |
| `lib/main.dart` | Modified | Injects `DebugErrorReporter` into coordinator |
| `test/core/error/error_reporter_test.dart` | Created | Debug logging behavior |
| `test/features/reading_card/infrastructure/share_plus_card_share_gateway_test.dart` | Modified | Unavailable + platform exception cases |
| `test/features/reading_card/infrastructure/repaint_boundary_image_exporter_test.dart` | Modified | Non-RepaintBoundary key case |
| `test/features/reading_card/application/card_share_coordinator_test.dart` | Modified | Error reporting cases; default reporter case |
| `test/features/reading_card/presentation/reading_card_screen_test.dart` | Modified | Tooltip finder; native unavailable SnackBar case |
| `test/main_test.dart` | Modified | Verifies coordinator `errorReporter` type |
| `README.md` | Modified | Lasa MVP intent, validation commands, Android limitation |
| `.github/workflows/flutter_ci.yml` | Created | Flutter CI for format/analyze/test |
| `openspec/changes/first-card-mvp/proposal.md` | Modified | Path drift fixed |
| `openspec/changes/first-card-mvp/tasks.md` | Modified | Phase 6 tasks marked complete |

## Updated Validation Results

| Command | Result |
|---------|--------|
| `flutter test` | ✅ 46/46 passed |
| `flutter analyze` | ✅ No issues found |
| `dart format --output=none --set-exit-if-changed .` | ✅ Clean (0 changed) |
| `dart format .` | ✅ Clean |
| `flutter build ios --simulator` | ✅ Built successfully |

## Phase 6 Remediation — review-18dacc479cd07152

Focused re-review remediation addressing five residual blockers (resilience, reliability, readability, risk). No new dependencies or vendor telemetry were added.

### Blockers Fixed

1. **Resilience CRITICAL — `DebugErrorReporter` no-op in release/profile**
   - Replaced the release/profile no-op behavior in `lib/core/error/error_reporter.dart`.
   - `DebugErrorReporter.report` now calls `FlutterError.reportError` in **every** build mode, wrapping the supplied error, stack trace, and optional context.
   - Debug console logging is preserved unchanged via `kDebugMode` so local development readability stays the same.
   - No Sentry, Firebase, Crashlytics, or other telemetry vendor was added.
   - Updated `lib/main.dart` comment and `README.md` to remove the stale "debug/no-op" description.
   - Updated tests in `test/core/error/error_reporter_test.dart` to assert the `FlutterError.reportError` routing and the preserved debug logging.

2. **Reliability CRITICAL — CI focused-test guard**
   - Added a deterministic step to `.github/workflows/flutter_ci.yml` that fails if any Dart test file contains focused-test patterns.
   - Patterns checked: `test.only(`, `group.only(`, `solo_test`, `solo_group`.
   - The guard uses `grep` with `--include='*.dart'` on `test/` and is portable across the Ubuntu runner.

3. **Readability WARNING — docs path drift**
   - `openspec/changes/first-card-mvp/proposal.md`: corrected `lib/data/demo/` → `lib/features/reading_card/data/`.
   - `openspec/changes/first-card-mvp/design.md`: corrected `test/goldens/` → `test/features/reading_card/presentation/goldens/`.
   - `openspec/changes/first-card-mvp/tasks.md`: corrected golden baseline path to `test/features/reading_card/presentation/goldens/reading_achievement_card.png`.
   - `openspec/changes/first-card-mvp/apply-progress.md`: corrected the same golden baseline path and the historical "debug/no-op" description.

4. **Readability WARNING — `pubspec.yaml` starter boilerplate**
   - Updated `description` from `A new Flutter project.` to `Lasa MVP — shareable reading achievement cards built with Flutter.`.
   - Removed the verbose Flutter template comments while preserving the valid package configuration, dependency declarations, and `publish_to: 'none'`.

5. **Risk SUGGESTION — least-privilege CI permissions**
   - Added `permissions: contents: read` to the `quality` job in `.github/workflows/flutter_ci.yml` so the workflow has no more repository access than required.

### TDD Cycle Evidence — Remediation

| Task | Test File | Layer | Safety Net | RED | GREEN | TRIANGULATE | REFACTOR |
|------|-----------|-------|------------|-----|-------|-------------|----------|
| ErrorReporter all-mode reporting | `test/core/error/error_reporter_test.dart` | Unit | ✅ 46/46 | ✅ Written | ✅ Passed | ✅ 3 cases (full context, no context, debug logging) | ✅ Clean |

### Remediation Files Changed

| File | Action | Notes |
|------|--------|-------|
| `lib/core/error/error_reporter.dart` | Modified | Calls `FlutterError.reportError` in all build modes; keeps debug console logging |
| `test/core/error/error_reporter_test.dart` | Modified | Asserts `FlutterError.reportError` routing + preserved debug logging |
| `lib/main.dart` | Modified | Updated `ErrorReporter` seam comment |
| `README.md` | Modified | Updated `ErrorReporter` description |
| `.github/workflows/flutter_ci.yml` | Modified | Added focused-test guard + `permissions: contents: read` |
| `pubspec.yaml` | Modified | Lasa-specific description; removed boilerplate comments |
| `openspec/changes/first-card-mvp/proposal.md` | Modified | Corrected demo data path |
| `openspec/changes/first-card-mvp/design.md` | Modified | Corrected golden directory path |
| `openspec/changes/first-card-mvp/tasks.md` | Modified | Corrected golden baseline path + reporter task description |
| `openspec/changes/first-card-mvp/apply-progress.md` | Modified | Corrected golden baseline path + historical reporter description; added remediation section |

## Final Validation Results

| Command | Result |
|---------|--------|
| `flutter test` | ✅ 47/47 passed |
| `flutter analyze` | ✅ No issues found |
| `dart format --output=none --set-exit-if-changed .` | ✅ Clean (0 changed) |
| `dart format .` | ✅ Clean |
| `flutter build ios --simulator` | ✅ Built successfully |

## Remaining Tasks

None. All 21 original tasks plus 7 Phase 6 remediation tasks plus the 5 review-18dacc479cd07152 blockers are complete.

## Status

28/28 tasks complete; 5 fresh re-review blockers fixed. 47/47 tests pass, `flutter analyze` clean, `dart format` clean, iOS simulator build succeeds. Ready for final SDD verify / bounded review close-out.
