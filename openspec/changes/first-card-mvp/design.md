# Design: First Card MVP — Shareable Reading Achievement

## Technical Approach

Replace the stock counter with a single-route Material app whose composition root injects an immutable demo-session catalog and a share coordinator through `provider`. Keep the card as a pure widget on a deterministic 4:5 canvas; the screen owns only capture/share UI state. Native APIs stay behind two narrow seams so card rendering and share intent are testable without platform channels.

## Architecture Decisions

| Option | Tradeoff | Decision |
|---|---|---|
| Feature-first files plus a small `app/` and `core/theme/` shell | More files than the starter, but isolates the product surface and its native boundary | Adopt; no generic repositories, use cases, router, or design-system layer |
| Fixed 360×450 logical card inside `RepaintBoundary`, captured at 3× | Produces a stable 1080×1350 PNG; the preview must scale down on narrow screens | Adopt to protect visual consistency and share quality |
| Capture with Flutter `RenderRepaintBoundary.toImage` | Requires a painted boundary and explicit image disposal | Await end-of-frame, capture at `pixelRatio: 3`, encode PNG, and dispose the `ui.Image`; reject a screenshot package until native capture proves inadequate |
| `SharePlus.instance.share(ShareParams(...))` behind `CardShareGateway` | Plugin behavior needs simulator validation; `XFile.fromData` creates OS-managed temporary cache files | Adopt in-memory PNG sharing with `fileNameOverrides`, MIME `image/png`, and the tapped button's `sharePositionOrigin`; do not add `path_provider` for MVP |
| Plain `Provider` objects and local `StatefulWidget` busy/error state | Less machinery, but no global reactive state | Adopt; reject `ChangeNotifier`, BLoC, and routing packages until state spans screens |
| Golden plus behavior tests | Golden updates require deliberate review | Adopt one canonical golden because visual quality is product behavior |

## Data Flow

```text
DemoSessionCatalog → ReadingCardScreen → ReadingAchievementCard
                                          │ RepaintBoundary
Share tap → CardShareCoordinator → CardImageExporter → PNG bytes
                                      └──────────────→ CardShareGateway → share_plus → iOS sheet
```

The share button remains outside the boundary. The screen disables repeat taps, computes the button `RenderBox` origin for iPad, and reports capture/share failure with a `SnackBar` without discarding the card.

## File Changes

| File | Action | Description |
|---|---|---|
| `pubspec.yaml` | Modify | Add `provider: ^6.1.5+1` and `share_plus: ^13.3.0` |
| `lib/main.dart` | Replace | Composition root and `MultiProvider` wiring |
| `lib/app/lasa_app.dart` | Create | Light theme, title, and single `home` screen |
| `lib/core/theme/lasa_theme.dart` | Create | MVP palette, typography, and component theme |
| `lib/features/reading_card/domain/reading_session.dart` | Create | Immutable session value object |
| `lib/features/reading_card/data/demo_session_catalog.dart` | Create | Three static sessions; no persistence interface |
| `lib/features/reading_card/application/card_share_coordinator.dart` | Create | Capture/share orchestration and seam contracts |
| `lib/features/reading_card/infrastructure/repaint_boundary_image_exporter.dart` | Create | Painted-boundary PNG encoder |
| `lib/features/reading_card/infrastructure/share_plus_card_share_gateway.dart` | Create | Native share adapter |
| `lib/features/reading_card/presentation/reading_achievement_card.dart` | Create | Pure fixed-canvas card |
| `lib/features/reading_card/presentation/reading_card_screen.dart` | Create | Preview, share action, busy/error state |
| `test/widget_test.dart` | Delete | Remove counter smoke test |
| `test/features/reading_card/` and `test/features/reading_card/presentation/goldens/` | Create | Coordinator, widget, export, screen, and golden coverage |

## Interfaces / Contracts

`ReadingSession` contains `bookTitle`, `duration`, `pagesRead`, `completedAt`, and `streakDays`. `CardImageExporter.capture(GlobalKey)` returns PNG bytes or throws a feature exception. `CardShareGateway.sharePng(bytes, origin)` owns plugin-specific parameters. `CardShareCoordinator.share(boundaryKey, origin)` sequences both. The UI consumes only the coordinator and catalog.

Dependencies match Flutter 3.38.9/Dart 3.10.8. `share_plus` requires Flutter ≥3.38.1, Dart ≥3.10, and iOS ≥13; the Xcode project already targets iOS 13.0.

## Testing Strategy

| Layer | What to Test | Approach |
|---|---|---|
| Unit | Coordinator ordering and failure propagation; demo values | Fakes for exporter/gateway; RED-GREEN-REFACTOR |
| Widget | All three sessions render without overflow; fixed canvas, semantics, busy/error UI, one share intent | `flutter_test`; inject fake coordinator; verify a real capture yields PNG bytes |
| Golden | Canonical card visual hierarchy | One 360×450 baseline reviewed intentionally |
| Platform | Share sheet opens and exported 1080×1350 PNG is readable | Manual iOS simulator check plus `flutter build ios --simulator`; no Android claim |

Run `flutter test`, `flutter analyze`, and `dart format --output=none --set-exit-if-changed .` after each green work unit.

## Migration / Rollout

No data migration. Roll back independently: (1) remove the share adapter/dependency while retaining the card, (2) remove the reading-card feature and restore the counter home, or (3) revert the shell/theme. No persisted state crosses these boundaries.

## Open Questions

- [ ] Confirm watermark/branding and dominant metric before approving the golden.
- [ ] Confirm whether the demo UI must switch among all three sessions; default design displays the first and exercises all three in tests.
- [ ] Confirm English-only versus bilingual demo copy before freezing fixtures.
