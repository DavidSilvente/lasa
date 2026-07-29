# Proposal: First Card MVP — Shareable Reading Achievement

## Intent

Validate the "Strava for books" product thesis: an app that generates shareable achievement cards from completed reading sessions. This slice tests whether a sporty/social summary card creates the sharing behavior that makes the product work.

## Scope

### In Scope
- Achievement-style reading card rendered from demo session data (book title, duration, pages, date, streak count)
- Native share button exporting the card as a shareable image (PNG)
- Minimal Flutter architectural foundation: DI (Provider), Material theme scaffold, single-route app shell
- Demo data provider with 3 sample completed-reading sessions
- Widget tests for card rendering and share intent

### Out of Scope
- Authentication, profiles, or accounts
- Input forms, reading tracking, or session creation
- Persistence, local storage, or backend
- Animations, haptics, sound, or onboarding flow
- Multiple card styles, themes, or customization
- Android build verification (no Android SDK available)

## Capabilities

### New Capabilities
- `reading-card-renderer`: Renders achievement-style reading summary card using RepaintBoundary for image capture
- `share-export`: Native share action converting rendered card to image via share_plus plugin
- `demo-session-provider`: Provides static demo reading session data (3 variations)
- `app-shell`: Minimal DI, Material theme, single-route navigation foundation

### Modified Capabilities
None — no existing specs.

## Approach

Hybrid foundation (~20% shell, ~80% card). RepaintBoundary captures widget tree as PNG. share_plus invokes OS share sheet. Demo data lives as static Dart constants — no persistence. iOS-only validation for MVP.

## Affected Areas

| Area | Impact | Description |
|------|--------|-------------|
| `lib/main.dart` | Modified | Replace counter scaffold with app shell entry |
| `lib/core/` | New | Theme, DI setup, route config |
| `lib/features/reading_card/` | New | Card widget, renderer, share trigger |
| `lib/features/reading_card/data/` | New | Demo session models + sample data |
| `test/features/reading_card/` | New | Card rendering + share logic widget tests |

## Risks

| Risk | Likelihood | Mitigation |
|------|------------|------------|
| RepaintBoundary export fails on iOS simulator | Med | Test early; Screenshot package as fallback |
| Card visual quality feels amateurish | Med | Prototype 3 variants early; iterate before spec freeze |
| Architecture overbuilt for single card | Low | Strict 20% shell budget; defer patterns until needed |
| share_plus plugin compatibility | Low | Pinned version; iOS-only validation reduces surface |

## Rollback Plan

Revert `lib/main.dart` to the counter scaffold. Delete `lib/core/` and `lib/features/`. Remove `provider`, `share_plus`, and `share_plus_platform_interface` from `pubspec.yaml`. No data migration needed.

## Dependencies

- `share_plus` — native share sheet plugin (iOS)
- No backend, no API, no external services

## Success Criteria

- [ ] Card renders from each of 3 demo sessions without layout overflow
- [ ] Share action exports card as visible PNG image via share sheet
- [ ] `flutter test` passes with widget tests for card + share logic
- [ ] `flutter analyze` clean and `dart format` passes
- [ ] iOS simulator build succeeds; card screen is interactive

## Open Questions

- Should card include "powered by Lasa" branding/watermark for organic discovery?
- Which metric dominates visual hierarchy: pages, duration, or streak?
- Demo data: English-only, or Spanish+English variants?
