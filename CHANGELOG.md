# Changelog

All notable changes to the project `ThematicImages` will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## Unreleased

- Replaced the shut down `source.unsplash.com` backend with the documented [Openverse API](https://api.openverse.org/v1/): keyword search, random choice over results, retries on dead links, crop-and-resize to the requested size. The Unsplash service answers 503, so `NetworkImages` was entirely broken.
- Removed the `nextUrl` getter: direct image URLs no longer exist, the download is two-phased (search, then fetch).
- Added constructor validation for positive integral finite image dimensions instead of converting misuse into an empty-image generation failure.
- Made network client ownership explicit: an optional caller-owned `Dio` can be injected, internally created clients use bounded timeouts and are closed after each request, and extreme-aspect crops cannot round to zero dimensions.
- Replaced assertion-free live-only network coverage with deterministic fake-adapter tests, explicit-key local coverage, and an honestly tagged live Openverse smoke test.
- Corrected the example output path and empty-fallback behavior, documentation key semantics, strict CI analysis, and dartdoc warnings.

## 0.1.3

- Provided a link to [webduet.de](https://webduet.de "The Modern Planet-Scale Site for Your Ambitions") into `README`.
- Enhanced [Fresher's badge](https://github.com/signmotion/fresher).
- Upgraded dependencies.

## 0.1.2

- Changed the style for shields in `README`.
- Added a link to [Awesome Flutter](https://github.com/Solido/awesome-flutter) in `example/README`.
- Stabilized CI for tests.
- Excluded some folders from the analysis.
- Updated cover.

## 0.1.1

- Added CI for GitHub.
- Enhanced `README`: added an opening speech in Welcome section, What's New section, shorted sentences, added a link to [CodeTriangle](https://codetriage.com), added a quality code badge, replaced badges with supported platforms to <https://badgen.net/pub>, updated a curated list, provided emojis to some sections etc.
- Upgraded dependencies.

## 0.1.0

- Initial release.
