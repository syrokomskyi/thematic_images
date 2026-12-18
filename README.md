[warpgogol®](https://warpgogol.com) ![](https://raw.githubusercontent.com/syrokomskyi/thematic_images/master/images/warpgogol-mark.png) open engineering

Generate thematic images by keywords and size in Dart: random openly licensed images searched through the Openverse API, or an offline generator over a compact provenance-audited procedural dataset.
The network generator performs live searches and downloads; use `LocalImages` with an explicit key when offline or repeatable output matters. Bundled offline artwork is deliberately procedural placeholder art with auditable provenance, not stock photography.

API fingerprint:

```dart
final network = NetworkImages(keywords: ['castle'], width: 512, height: 512);
final image = await network.next;
final offline = LocalImages(width: 512, height: 512);
final fallback = await offline.next;
```

[![Pub version](https://img.shields.io/pub/v/thematic_images.svg)](https://pub.dev/packages/thematic_images)
[![CI](https://github.com/syrokomskyi/thematic_images/actions/workflows/dart-ci.yml/badge.svg)](https://github.com/syrokomskyi/thematic_images/actions/workflows/dart-ci.yml)
[![Pub points](https://img.shields.io/pub/points/thematic_images)](https://pub.dev/packages/thematic_images/score)

[pub.dev](https://pub.dev/packages/thematic_images) | [API reference](https://pub.dev/documentation/thematic_images/latest/) | [Repository](https://github.com/syrokomskyi/thematic_images) | [License](https://github.com/syrokomskyi/thematic_images/blob/master/LICENSE)

## Quick start

### For coding agents

Copy a task into your coding agent.

**Integrate the package:**

```text
Add the Dart package `thematic_images` to this project.

Inspect the installed package version and public API. Use `package:thematic_images/thematic_images.dart` and the package's image generators instead of handwritten placeholder-image glue while preserving existing behavior. Handle relevant failures and resource ownership. Add a minimal working example and relevant tests.

Run static analysis and tests. Report the package version, changed files, and verification results.
```

**Generate placeholder artwork for a game prototype:**

```text
Generate thematic placeholder images for a game prototype with `thematic_images` in a Dart application.

Produce three castle-themed images at fixed sizes, save them as PNG files, and handle the empty-image fallback explicitly.

Inspect the installed package version and public API before changing code. Preserve existing behavior, handle relevant failures and resource ownership, and make any required project changes. Keep the implementation self-contained, add or update a minimal working example and relevant tests, then run static analysis and tests. Report the package version, changed files, and verification results.
```

### Deterministic setup

Install the package:

```sh
dart pub add thematic_images
```

Import it:

```dart
import 'package:thematic_images/thematic_images.dart';
```

Generate a repeatable offline image and inspect its dimensions:

```dart
final images = LocalImages(width: 64, height: 64, key: 0);
final image = await images.next;
print('${image.width}x${image.height}');
```

```text
64x64
```

`LocalImages` uses the compact procedural dataset bundled into the package, so the smoke path works without network access; the explicit key selects the same source image within one package version. Use `NetworkImages` when live Openverse search results are the desired input.

## Capability map

| Member | Kind | Description |
| --- | --- | --- |
| `Images` | abstract class | Common generator contract: keywords, width, height, key, and the `next` getter. |
| `NetworkImages` | class | Searches the documented [Openverse API](https://api.openverse.org/v1/) — no API key required — downloads a random candidate, and fits it to the requested size. |
| `LocalImages` | class | Offline generator drawing from a bundled or caller-supplied provenance-described dataset. |
| `LocalImageAsset` | class | Immutable metadata and lazy base64 payload for one offline asset: keywords, dimensions, SHA-256 digest, creator, license, source, and provenance. |
| `localImageAssets` | constant | Bundled deterministic procedural CC0-1.0 placeholder dataset. |
| `next` | getter | The next image; operational failures yield an empty image. |
| `emptyImage` | member | The fallback returned on failure; test for it before trusting output. |
| `keywords` | parameter | Search terms for the network generator. |
| `width` / `height` | parameters | Positive integral output dimensions, defaulting to 512; invalid values throw `ArgumentError` at construction. |
| `key` | parameter | Deterministic source selection for `LocalImages`; for `NetworkImages` it selects the Openverse result page while live output remains random and catalog-dependent. Random when omitted. |
| `assets` | parameter | Optional caller-owned dataset for `LocalImages`; empty datasets throw `ArgumentError`. |
| `dio` | parameter | Optional caller-owned `Dio` for tests or custom network configuration; internally created clients use bounded timeouts and are closed after each request. |

## Usage

The examples assume the imports:

```dart
import 'dart:io';

import 'package:image/image.dart';
import 'package:thematic_images/thematic_images.dart';
```

![Output of the example — a castle image generated from keywords](https://raw.githubusercontent.com/syrokomskyi/thematic_images/master/images/example_image.png)

The image above is the output of the example program: an openly licensed castle photograph found through Openverse, fitted to the requested size.

### Network generation

```dart
final images = NetworkImages(
  keywords: ['castle'],
  width: 1024,
  height: 768,
);

final image = await images.next;
if (image.width == 0) {
  // emptyImage arrived — the search or every download failed;
  // retry, broaden the keywords, or fall back to LocalImages
}
```

`NetworkImages` queries the documented Openverse API without a key, picks a random candidate out of twenty results, and tries up to five candidates until one downloads and decodes. Aggregated content means dead links are normal — the retry loop absorbs them.

### Offline generation

```dart
final images = LocalImages(width: 512, height: 512);
final image = await images.next;
```

`LocalImages` never touches the network: it draws from compact base64 payloads decoded lazily at runtime and resizes with cubic interpolation. The bundled scenes are deterministic procedural placeholders rather than photographs or copied artwork.

### Auditing and supplying datasets

Every bundled image carries public provenance metadata:

```dart
final asset = localImageAssets.first;
print('${asset.title}: ${asset.license}, sha256 ${asset.sha256}');
print(asset.provenance);
```

Applications that own or audit their own assets can inject them through the dataset adapter seam:

```dart
final images = LocalImages(
  width: 256,
  height: 256,
  key: 0,
  assets: [localImageAssets.first],
);
```

In the repository, `assets/local-images/manifest.json` records the canonical binary file, keywords, digest, license, source recipe, and provenance statement for each bundled asset. Tests verify that the manifest, binary WebP files, and embedded base64 payloads remain synchronized.

### Saving the result

```dart
const file = '_output/example_image.png';
final encoder = findEncoderForNamedImage(file)!;
File(file)
  ..createSync(recursive: true)
  ..writeAsBytesSync(encoder.encode(image));
```

The generator returns the `Image` type of the [`image`](https://pub.dev/packages/image) package — encoding, further transforms, and format conversion are its domain.

Use the capability map for the complete API surface. Generated API documentation gives member-level signatures.

## Contracts and limitations

`next` never throws for operational generation failures. Network failures, empty search results, timeouts, and undecodable downloads all surface as the same empty image — check the output before using it, and retry or fall back deliberately. Constructor misuse is different: supplied width and height must be finite positive integers and invalid values throw `ArgumentError` immediately; an explicitly empty local `assets` dataset is likewise rejected.

`NetworkImages` requires connectivity and depends on the Openverse catalog; result content and licensing metadata live outside the package's control. Internally created network clients use bounded connect/send/receive timeouts and are closed after each request. Supplying a caller-owned `Dio` is the supported seam for tests, proxies, and custom timeout policy. `LocalImages` works fully offline but offers no keyword filtering; asset keywords are metadata for selection and auditing, not a query API.

The bundled offline dataset is deterministic procedural placeholder art generated by `tool/generate_local_assets.py` without third-party image inputs. Every asset exposes a SHA-256 digest and CC0-1.0 licensing/provenance metadata through `LocalImageAsset`; the repository also carries the corresponding binary files and machine-readable manifest under `assets/local-images/`. Replacing the historical unprovenanced artwork means pixel output for a fixed key differs from releases before 1.2.0, while dimensions and API behavior remain stable.

The library itself is pure Dart over `dio` and `image` — VM, Flutter, and browser targets all compile. Encoding the result to a file needs `dart:io` and therefore excludes the browser, exactly as in the example.

## Verification

CI runs on Dart stable on Ubuntu. The workflow checks formatting, runs fatal-info/fatal-warning static analysis, and executes deterministic unit tests; the live Openverse smoke test is tagged `network` and excluded from CI.

## Contributing

Read [CONTRIBUTING.md](https://github.com/syrokomskyi/thematic_images/blob/master/CONTRIBUTING.md) before opening a pull request. Use [GitHub issues](https://github.com/syrokomskyi/thematic_images/issues) for bug reports and feature proposals.

## Acknowledgements

No additional acknowledgements are recorded for this package.

## License and attribution

This package is distributed under the [MIT License](https://github.com/syrokomskyi/thematic_images/blob/master/LICENSE).

Originally created by Andrii Syrokomskyi.
Maintained by Warpgogol as part of Warpgogol Open Engineering.

Maintained using [fresher](https://github.com/syrokomskyi/fresher).

**Small tools. Serious engineering.**

Read the source. Run the tests. Decide for yourself.

[warpgogol®](https://warpgogol.com) ![](https://raw.githubusercontent.com/syrokomskyi/thematic_images/master/images/warpgogol-mark.png) open engineering
