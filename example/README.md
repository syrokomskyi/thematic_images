# Example

This example demonstrates `thematic_images` in a single-file Dart program: a castle-themed image is generated through `NetworkImages` and encoded to PNG.

## Prerequisites

- A Dart SDK matching the package constraint in `pubspec.yaml`.
- Package dependencies installed in the repository root.
- Network access — the generator searches the Openverse API live.

## Run

From the package repository root:

```sh
dart pub get
dart run example/main.dart
```

The program writes `example_image.png` into the working directory — the same file displayed in the package README. The example source is `example/main.dart`; it resolves the package through the repository root rather than its own `pubspec.yaml`.
