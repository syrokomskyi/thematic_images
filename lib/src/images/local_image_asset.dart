part of '../../thematic_images.dart';

/// Metadata and compact payload for one bundled offline image asset.
///
/// The payload is stored as base64 so the source tree remains small enough for
/// editors and analysis while preserving offline and browser operation.
/// Provenance and licensing fields are part of the public contract so callers
/// can audit what the generator may distribute.
class LocalImageAsset {
  /// Creates immutable asset metadata.
  const LocalImageAsset({
    required this.id,
    required this.title,
    required this.keywords,
    required this.bytesBase64,
    required this.sha256,
    required this.width,
    required this.height,
    required this.creator,
    required this.license,
    required this.licenseUrl,
    required this.attributionRequired,
    required this.source,
    required this.provenance,
  });

  /// Stable machine-readable asset identifier.
  final String id;

  /// Human-readable asset title.
  final String title;

  /// Thematic keywords associated with the asset.
  final List<String> keywords;

  /// Base64-encoded WebP payload.
  final String bytesBase64;

  /// Lowercase hexadecimal SHA-256 digest of [bytes].
  final String sha256;

  /// Intrinsic image width in pixels.
  final int width;

  /// Intrinsic image height in pixels.
  final int height;

  /// Creator or generator attribution for the asset.
  final String creator;

  /// SPDX or otherwise unambiguous license identifier.
  final String license;

  /// Canonical human-readable license text URL.
  final String licenseUrl;

  /// Whether consumers must preserve attribution for this asset.
  final bool attributionRequired;

  /// Canonical source or generation recipe identifier.
  final String source;

  /// Concise provenance statement.
  final String provenance;

  /// Decoded image bytes.
  ///
  /// Decoding is intentionally lazy: the base64 payload remains the canonical
  /// compact representation and bytes are materialized only when requested.
  Uint8List get bytes => base64Decode(bytesBase64);
}
