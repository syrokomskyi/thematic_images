# Changelog

All notable changes to this project are documented here. Entries are grouped by type; repetitive documentation, CI, and dependency-only maintenance is summarized.

## Unreleased

## 1.1.0

### Changed

- Raised the minimum Dart SDK constraint to `>=3.5.0 <4.0.0` for the current runtime dependency line.
- Updated runtime dependency constraints to the maximum resolvable line: `meta` `>=1.19.0 <3.0.0`.
- Updated development dependency constraints: `test` `^1.34.0`.

## 1.0.0

### Breaking

- Removed the `nextUrl` getter: direct image URLs no longer exist because downloading is now two-phased (search, then fetch).

### Changed

- Advanced the package to the 1.x stabilization baseline as part of the fleet-wide major version reset.
- Replaced the shut down `source.unsplash.com` backend with the documented Openverse API: keyword search, random choice over results, retries on dead links, and crop-and-resize to the requested size.
- Made network client ownership explicit: callers may inject an owned `Dio`; internally created clients use bounded timeouts and are closed after each request.

### Fixed

- Constructor validation now rejects non-positive, non-integral, or non-finite image dimensions instead of converting misuse into an empty-image generation failure.
- Extreme-aspect crops can no longer round to zero dimensions.
- Replaced assertion-free live-only network coverage with deterministic fake-adapter tests, explicit-key local coverage, and an honestly tagged live Openverse smoke test.
- Corrected the example output path, empty-fallback behavior, documentation key semantics, strict CI analysis, and dartdoc warnings.

## 0.1.3

### Docs

- Added the webduet.de link and refreshed the Fresher badge.

### CI/Infra

- Upgraded dependencies.

## 0.1.2

### Docs

- Updated shields, cover art, and the example README.

### CI/Infra

- Stabilized CI test execution and narrowed analysis exclusions.

## 0.1.1

### Docs

- Iterated on README presentation, badges, curated links, and contribution guidance.

### CI/Infra

- Added GitHub CI and upgraded dependencies.

## 0.1.0

### Added

- Initial release.
