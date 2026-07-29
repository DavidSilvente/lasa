# Tasks: First Card MVP — Shareable Reading Achievement

## Review Workload Forecast

| Field | Value |
|-------|-------|
| Estimated changed lines | 750–800 |
| 400-line budget risk | High |
| Chained PRs recommended | Yes |
| Suggested split | PR 1 (Foundation + Card Renderer) → PR 2 (Share Export Infrastructure) → PR 3 (Screen Wiring & Integration) |
| Delivery strategy | ask-always |
| Chain strategy | feature-branch-chain |

Decision needed before apply: Yes
Chained PRs recommended: Yes
Chain strategy: feature-branch-chain
400-line budget risk: High
Resolved delivery decision: PR 1 accepted as `size:exception` because the green-field foundation + renderer exceeds the 400-line budget; PR 2 and PR 3 are expected to stay within budget.

### Suggested Work Units

| Unit | Goal | Likely PR | Notes |
|------|------|-----------|-------|
| 1 | Foundation + Card Renderer | PR 1 | base: main; includes pubspec, theme, app shell, domain model, demo data, card widget, golden test |
| 2 | Share Export Infrastructure | PR 2 | base: PR 1 branch; includes coordinator, exporter, gateway, unit tests |
| 3 | Screen Wiring & Integration | PR 3 | base: PR 2 branch; includes screen, main.dart integration, integration tests, cleanup |

## Phase 1: Foundation & Domain

- [x] 1.1 Modify `pubspec.yaml` to add `provider: ^6.1.5+1` and `share_plus: ^13.3.0` (RED: verify deps resolve)
- [x] 1.2 Create `lib/core/theme/lasa_theme.dart` with MVP palette, typography, component theme (GREEN: theme builds)
- [x] 1.3 Create `lib/app/lasa_app.dart` with light Material theme and single home route (GREEN: app shell renders)
- [x] 1.4 Create `lib/features/reading_card/domain/reading_session.dart` immutable value object (RED: tests for fields)
- [x] 1.5 Create `lib/features/reading_card/data/demo_session_catalog.dart` with three Spanish demo sessions (GREEN: catalog returns three sessions)
- [x] 1.6 Write unit tests for `ReadingSession` and `DemoSessionCatalog` (RED→GREEN)

## Phase 2: Card Renderer

- [x] 2.1 Create `lib/features/reading_card/presentation/reading_achievement_card.dart` fixed 360×450 canvas with RepaintBoundary (RED: card renders without overflow)
- [x] 2.2 Write widget tests for card rendering all three sessions (GREEN: no layout errors)
- [x] 2.3 Create golden baseline `test/features/reading_card/presentation/goldens/reading_achievement_card.png` (visual review)

## Phase 3: Share Export Infrastructure

- [x] 3.1 Create `lib/features/reading_card/infrastructure/repaint_boundary_image_exporter.dart` PNG capture seam (RED: tests for capture/dispose)
- [x] 3.2 Create `lib/features/reading_card/infrastructure/share_plus_card_share_gateway.dart` native share adapter (GREEN: share sheet invoked)
- [x] 3.3 Create `lib/features/reading_card/application/card_share_coordinator.dart` orchestration (RED: sequencing tests)
- [x] 3.4 Write unit tests for coordinator, exporter, gateway using fakes (GREEN)

## Phase 4: Screen Wiring & Integration

- [x] 4.1 Create `lib/features/reading_card/presentation/reading_card_screen.dart` with preview, share button, busy/error state (RED: share intent test)
- [x] 4.2 Replace `lib/main.dart` composition root with MultiProvider wiring (GREEN: app boots with catalog and coordinator)
- [x] 4.3 Write widget tests for screen integration (share tap, error SnackBar) (GREEN)
- [x] 4.4 Delete `test/widget_test.dart` counter smoke test (verify removed)

## Phase 5: Cleanup & Verification

- [x] 5.1 Run `flutter test` and ensure all tests pass
- [x] 5.2 Run `flutter analyze` and `dart format --output=none --set-exit-if-changed .` (clean)
- [x] 5.3 Verify iOS simulator build (`flutter build ios --simulator`)
- [x] 5.4 Update `openspec/changes/first-card-mvp/tasks.md` with completion marks

## Phase 6: Review Blocker Remediation

- [x] 6.1 Make `ShareResult.unavailable` a deterministic failure path that reaches the UI SnackBar; add behavior tests
- [x] 6.2 Ensure `RepaintBoundaryImageExporter.capture` throws `CardImageExportException` for a non-RepaintBoundary key; add focused test
- [x] 6.3 Add minimal GitHub Actions workflow for format/analyze/test
- [x] 6.4 Add internal `ErrorReporter` seam with vendor-free Flutter reporting; wire capture/share failures to report through the seam while still showing the SnackBar
- [x] 6.5 Update README from Flutter boilerplate to Lasa MVP intent + validation commands + Android limitation; fix docs drift in proposal/apply-progress (`lib/features/reading_card`, `SharePlus.instance.share`); remove or complete `LasaApp.withCatalog`
- [x] 6.6 Replace weak share button selectors with user-visible/semantic selectors; add direct gateway/native share failure coverage after export
- [x] 6.7 Document Android release signing as not production-ready / external distribution out of scope for MVP