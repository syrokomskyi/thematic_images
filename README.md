[warpgogol®](https://warpgogol.com) ![](https://raw.githubusercontent.com/syrokomskyi/thematic_images/master/images/warpgogol-mark.png) open engineering

Generate thematic images by keywords and size in Dart: random openly licensed images searched through the Openverse API, or an offline generator over a bundled dataset.
The network generator performs live searches and downloads; use `LocalImages` with an explicit key when offline or repeatable output matters.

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

`LocalImages` uses the dataset bundled into the package, so the smoke path works without network access; the explicit key selects the same source image on every run. Use `NetworkImages` when live Openverse search results are the desired input.

## Capability map

| Member | Kind | Description |
| --- | --- | --- |
| `Images` | abstract class | Common generator contract: keywords, width, height, key, and the `next` getter. |
| `NetworkImages` | class | Searches the documented [Openverse API](https://api.openverse.org/v1/) — no API key required — downloads a random candidate, and fits it to the requested size. |
| `LocalImages` | class | Offline generator drawing from the dataset bundled into the package. |
| `next` | getter | The next image; never throws — failures yield an empty image. |
| `emptyImage` | member | The fallback returned on failure; test for it before trusting output. |
| `keywords` | parameter | Search terms for the network generator. |
| `width` / `height` | parameters | Output dimensions, defaulting to 512. |
| `key` | parameter | Deterministic selection key; random when omitted. |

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

`LocalImages` never touches the network: it draws from the dataset compiled into the package and resizes with cubic interpolation.

### Saving the result

```dart
const file = 'example_image.png';
final encoder = findEncoderForNamedImage(file)!;
File(file).writeAsBytesSync(encoder.encode(image));
```

The generator returns the `Image` type of the [`image`](https://pub.dev/packages/image) package — encoding, further transforms, and format conversion are its domain.

Use the capability map for the complete API surface. Generated API documentation gives member-level signatures.

## Contracts and limitations

`next` never throws. Network failures, empty search results, and undecodable downloads all surface as the same empty image — check the output before using it, and retry or fall back deliberately.

`NetworkImages` requires connectivity and depends on the Openverse catalog; result content and licensing metadata live outside the package's control. `LocalImages` works fully offline but offers no keyword filtering.

The library itself is pure Dart over `dio` and `image` — VM, Flutter, and browser targets all compile. Encoding the result to a file needs `dart:io` and therefore excludes the browser, exactly as in the example.

## Verification

CI runs on Dart stable on Ubuntu. The workflow checks formatting, runs static analysis, and executes unit tests.

The workflow does not measure coverage, test the lower Dart SDK bound, or run matrix builds across operating systems.

See [Dart CI](https://github.com/syrokomskyi/thematic_images/actions/workflows/dart-ci.yml) and the [test suite](https://github.com/syrokomskyi/thematic_images/tree/master/test).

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
