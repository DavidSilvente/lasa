# App Shell Specification

## Purpose

Provide the minimal architectural foundation — dependency injection, Material theme, and a single home route — that hosts the reading card screen for the MVP.

## Requirements

### Requirement: Composition Root With Provider DI

`main.dart` MUST be the composition root and wire dependencies through `MultiProvider`. It SHALL inject an immutable `DemoSessionCatalog` and a `CardShareCoordinator` so the UI consumes only those. No generic repository, use-case, router, or design-system layer SHALL exist for the MVP.

#### Scenario: App boots and injects catalog and coordinator

- GIVEN the app entry is invoked
- WHEN `main.dart` runs
- THEN the catalog and coordinator are provided via Provider
- AND the home screen resolves both from the DI container

### Requirement: Material Theme Foundation

The app MUST define a light Material theme (palette, typography, component theme) consumed by the shell. No dark theme is required for the MVP.

#### Scenario: Light theme is applied

- GIVEN the app is built
- WHEN the root MaterialApp constructs
- THEN a light Material theme is applied to the widget tree

### Requirement: Single Home Route

The app MUST expose exactly one route — the reading card screen as `home`. No routing package SHALL be introduced for the MVP.

#### Scenario: Single route hosts the card screen

- GIVEN the app is launched
- WHEN the root is built
- THEN the reading card screen is the sole home route
- AND no named routes or router are configured

### Requirement: Pinned Dependency Surface

`pubspec.yaml` MUST add `provider ^6.1.5+1` and `share_plus ^13.3.0` only. No state-management (BLoC, ChangeNotifier-based global store), routing, or persistence dependency SHALL be added for the MVP.

#### Scenario: Only MVP dependencies are added

- GIVEN the MVP pubspec
- WHEN dependencies are inspected
- THEN provider and share_plus are pinned
- AND no BLoC, routing, or persistence packages are present

### Requirement: Starter Test Removal

The counter smoke test `test/widget_test.dart` MUST be removed and replaced by reading-card feature tests; no counter behavior SHALL remain as a test.

#### Scenario: Counter test is gone

- GIVEN the post-change test directory
- WHEN the tests are enumerated
- THEN `test/widget_test.dart` does not exist
- AND reading-card feature tests exist instead