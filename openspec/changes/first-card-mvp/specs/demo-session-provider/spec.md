# Demo Session Provider Specification

## Purpose

Provide static, in-memory demo reading session data so the card and share behavior can be exercised without persistence or backend.

## Requirements

### Requirement: Static Three-Session Catalog

The provider MUST expose exactly three demo reading sessions as immutable, in-memory Dart constants. It SHALL NOT perform any persistence or network access.

#### Scenario: Three sessions are available

- GIVEN the demo session catalog is constructed
- WHEN the catalog is read
- THEN exactly three sessions are returned
- AND no file, database, or network call occurs

### Requirement: Session Value Object

Each session MUST contain immutable fields `bookTitle`, `duration`, `pagesRead`, `completedAt`, and `streakDays`. The value object SHALL expose no setters.

#### Scenario: Fields are present and immutable

- GIVEN any demo session
- WHEN its fields are read
- THEN bookTitle, duration, pagesRead, completedAt, and streakDays are present and non-default
- AND the object exposes no mutable setters

### Requirement: Spanish Demo Copy

Demo `bookTitle` and any human-readable fixture copy MUST be Spanish for the MVP. Test assertions on displayed copy SHALL match Spanish strings.

#### Scenario: Spanish titles render on the card

- GIVEN the demo catalog sessions
- WHEN each session title is displayed
- THEN the titles are Spanish strings

#### Scenario: Edge variation exercises long title

- GIVEN the demo catalog contains a session with a long Spanish title
- WHEN that session renders on the card
- THEN the title wraps or elides without overflow

### Requirement: Coverage Across All Sessions

The provider MUST make all three sessions exercisable by tests. The default screen display MUST show the first session; switching among sessions MAY be deferred for the MVP per the approved default.

#### Scenario: All three sessions render without overflow

- GIVEN the three demo sessions
- WHEN each is rendered on the card in a widget test
- THEN none raises a layout-overflow error

#### Scenario: Default screen shows the first session

- GIVEN the card screen is first opened without a selection
- WHEN it builds
- THEN the first catalog session is displayed