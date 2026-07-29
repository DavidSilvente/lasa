# Lasa MVP — Shareable Reading Achievement

Lasa validates the "Strava for books" idea: a tiny Flutter app that turns a completed reading session into a shareable achievement card.

This repository contains the **First Card MVP** — a single-screen prototype that renders a 360×450 reading summary card and exports it as a 1080×1350 PNG through the native iOS share sheet.

## Quick validation

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build ios --simulator
```

## Scope

- One deterministic reading-card renderer with demo fixtures (Spanish titles).
- In-memory PNG export via `RepaintBoundary` at 3× pixel ratio.
- Native share through `share_plus` behind a narrow gateway seam.
- Vendor-free `ErrorReporter` seam that routes failures through Flutter's own error channel in every build mode — no Sentry, Firebase, or telemetry vendor.
- Minimal Provider-based DI and a light Material 3 theme.

## Out of scope

- Authentication, profiles, reading tracking, persistence, or backend.
- Android build validation (Android SDK is unavailable in this environment).
- Production-ready Android release signing / external distribution.

## Android limitation

The MVP targets iOS simulator validation only. Android external distribution and release signing are **not** production-ready for this MVP.
