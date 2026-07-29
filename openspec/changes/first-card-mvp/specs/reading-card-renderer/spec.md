# Reading Card Renderer Specification

## Purpose

Render an achievement-style reading summary card on a deterministic fixed canvas and expose a RepaintBoundary so the card can be captured as a PNG image for sharing.

## Requirements

### Requirement: Fixed Canvas Composition

The card MUST render inside a 360×450 logical canvas wrapped by a `RepaintBoundary`, and the preview MUST scale down on screens narrower than the canvas without clipping the card.

#### Scenario: Card renders at fixed size on sufficient width

- GIVEN a device with at least 360 logical px of content width
- WHEN a demo reading session is displayed
- THEN the card occupies a 360×450 canvas
- AND the visible card content is not clipped or distorted

#### Scenario: Narrow screen scales preview without clipping

- GIVEN a device narrower than 360 logical px
- WHEN the card screen is built
- THEN the preview scales down to fit the available width
- AND no card content is clipped off-edge

### Requirement: Balanced Primary Metrics

The card MUST present `duration` and `pagesRead` as balanced co-primary metrics of the reading achievement. Streak days SHOULD appear as a secondary signal. Neither metric SHALL dominate the visual hierarchy over the other.

#### Scenario: Duration and pages share equal visual weight

- GIVEN a reading session with duration and pagesRead values
- WHEN the card renders
- THEN duration and pagesRead occupy visually equivalent hierarchy
- AND streak days appear subordinate to both

### Requirement: Discreet Lasa Branding

The card MUST include a discreet Lasa watermark or "powered by Lasa" attribution for organic discovery. The branding SHALL NOT obscure primary metrics or book title.

#### Scenario: Watermark renders discreetly

- GIVEN a reading session is displayed
- WHEN the card renders
- THEN a discreet Lasa attribution is visible
- AND the attribution does not overlap the book title, duration, or pages

### Requirement: RepaintBoundary Image Capture

The card MUST be fully contained within a single `RepaintBoundary` so its associated `GlobalKey` can produce a 1080×1350 PNG (3× `pixelRatio`). The capture boundary SHALL NOT include the share button.

#### Scenario: Capture key wraps the card only

- GIVEN the card screen is built with a boundary GlobalKey
- WHEN the boundary is inspected
- THEN the share button is outside the painted boundary
- AND capturing the key yields a 1080×1350 image

### Requirement: Session Data Accuracy

The card MUST display `bookTitle`, formatted `duration`, `pagesRead`, formatted `completedAt` date, and `streakDays` drawn from the provided `ReadingSession`. Duration and date formatting MUST be locale-stable and deterministic for golden comparison.

#### Scenario: Fields map from session to card

- GIVEN a `ReadingSession` with non-empty fields
- WHEN the card renders
- THEN book title, duration, pages, date, and streak render the session values
- AND the formatted duration and date are deterministic across builds

### Requirement: Overflow Protection

The card MUST render without layout overflow for every demo session, including long book titles.

#### Scenario: Long book title does not overflow

- GIVEN a demo session whose book title exceeds one line
- WHEN the card renders
- THEN the title wraps or elides within the canvas
- AND no pixel-overflow error is raised during test