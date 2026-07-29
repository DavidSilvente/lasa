# Share Export Specification

## Purpose

Convert the rendered card into an in-memory PNG and present it through the native OS share sheet, with explicit seams so capture and share are testable without platform channels.

## Requirements

### Requirement: In-Memory PNG Export

The exporter MUST return PNG bytes from a painted `RepaintBoundary` GlobalKey captured at `pixelRatio: 3`, and MUST dispose the underlying image. It SHALL NOT write to disk and MUST NOT add `path_provider` for the MVP.

#### Scenario: Painted boundary exports PNG bytes

- GIVEN a card screen whose boundary has been painted at least once and frame-end awaited
- WHEN the exporter captures with `pixelRatio: 3`
- THEN non-empty PNG bytes are returned
- AND the underlying `ui.Image` is disposed

#### Scenario: Unpainted boundary fails

- GIVEN a boundary GlobalKey that was never painted
- WHEN capture is attempted
- THEN a feature exception is thrown
- AND no partial image is returned

### Requirement: Native Share Sheet

The share gateway MUST invoke `share_plus` with in-memory PNG bytes, MIME `image/png`, a `fileNameOverrides`, and the tapped button's `sharePositionOrigin`. Pixel dimensions of the shared image MUST be 1080×1350.

#### Scenario: Share sheet receives PNG with origin

- GIVEN exported PNG bytes and a button RenderBox origin
- WHEN share is invoked
- THEN the OS share sheet opens with the image and `sharePositionOrigin`
- AND the attached image is 1080×1350

### Requirement: Share Seam Contracts

`CardImageExporter.capture(key)` MUST return PNG bytes or throw a feature exception. `CardShareGateway.sharePng(bytes, origin)` MUST own plugin-specific parameters. `CardShareCoordinator.share(boundaryKey, origin)` MUST sequence capture then share and propagate errors.

#### Scenario: Coordinator sequences capture then share

- GIVEN a fake exporter returning PNG bytes and a fake gateway
- WHEN the coordinator shares a boundary key
- THEN capture is called before share
- AND share receives the captured bytes

#### Scenario: Coordinator propagates capture failure

- GIVEN a fake exporter that throws
- WHEN the coordinator shares
- THEN share is never called
- AND the failure surfaces to the caller

### Requirement: Repeat-Tap Guard

The screen MUST disable repeated share taps while a share is in progress and report completion of busy state.

#### Scenario: Second tap during share is ignored

- GIVEN a share is in progress (busy state)
- WHEN the share button is tapped again
- THEN no second capture/share is initiated

### Requirement: Failure Reporting Without Card Loss

When capture or share fails, the screen MUST surface a `SnackBar` error and SHALL NOT discard the rendered card or its session data.

#### Scenario: Capture error shows SnackBar and keeps card

- GIVEN capture fails after a card is displayed
- WHEN the error surfaces
- THEN a SnackBar reports the failure
- AND the displayed card and session remain visible and usable