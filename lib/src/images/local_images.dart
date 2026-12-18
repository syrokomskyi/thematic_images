part of '../../thematic_images.dart';

/// Entrance point for generate images from local data.
/// See [localImageAssets].
class LocalImages extends Images {
  /// Constructs an image generator.
  LocalImages({
    super.width,
    super.height,
    super.key,
    List<LocalImageAsset>? assets,
  })  : assets = List.unmodifiable(assets ?? localImageAssets),
        super(keywords: const []) {
    if (this.assets.isEmpty) {
      throw ArgumentError.value(assets, 'assets', 'must not be empty');
    }
  }

  /// Dataset used by this generator.
  ///
  /// Defaults to the bundled provenance-audited [localImageAssets]. Supplying
  /// a dataset is the supported adapter seam for application-owned assets.
  final List<LocalImageAsset> assets;

  @override
  Future<Image?> get innerNext async {
    final asset = hasKey ? assets[key % assets.length] : assets.randomItem();
    final bytes = asset.bytes;
    final decoder = findDecoderForData(bytes);
    if (decoder == null) {
      throw Exception('Decoder for `${asset.id}` not found.');
    }

    final image = decoder.decode(bytes)!;

    return hasWidth || hasHeight
        ? copyResize(
            image,
            width: width,
            height: height,
            interpolation: Interpolation.cubic,
          )
        : image;
  }
}
