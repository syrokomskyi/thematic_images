part of '../../thematic_images.dart';

/// Entrance point for generate images using Internet.
class NetworkImages extends Images {
  /// Constructs an image generator.
  ///
  /// A caller-supplied [dio] remains owned by the caller and is useful for
  /// tests or custom timeout/proxy configuration. Otherwise each request uses
  /// a bounded-timeout client that is closed when the request finishes.
  NetworkImages({
    super.keywords,
    super.width,
    super.height,
    super.key,
    Dio? dio,
  }) : _dio = dio;

  final Dio? _dio;

  /// A key selecting the Openverse result page. Any integer is accepted and
  /// reduced into the requested page range; live catalog output remains random.
  @override
  int get key => _key ?? genRandomNumber.nextInt(100) + 1;

  /// A source for searching the images.
  /// The documented API, no key required.
  /// \see https://api.openverse.org/v1/
  String get baseUrl => 'https://api.openverse.org/v1/images/';

  /// How many candidates we try to download until one decodes.
  static const maxAttempts = 5;

  /// How many search results we ask for a random choice.
  static const pageSize = 20;

  static const _connectTimeout = Duration(seconds: 10);
  static const _sendTimeout = Duration(seconds: 10);
  static const _receiveTimeout = Duration(seconds: 30);

  @override
  Future<Image?> get innerNext async {
    final ownsDio = _dio == null;
    final dio = _dio ??
        Dio(
          BaseOptions(
            connectTimeout: _connectTimeout,
            sendTimeout: _sendTimeout,
            receiveTimeout: _receiveTimeout,
          ),
        );

    try {
      final search = await dio.get<Map<String, dynamic>>(
        baseUrl,
        queryParameters: <String, dynamic>{
          'page_size': '$pageSize',
          'page': '${key % 5 + 1}',
          if (hasKeywords) 'q': keywords.join(' '),
        },
      );
      if (search.statusCode != 200 || search.data == null) {
        throw Exception(search.statusMessage);
      }

      final results = (search.data!['results'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .toList() ??
          [];
      if (results.isEmpty) {
        return null;
      }

      final candidates = results.toList()..shuffle(genRandomNumber);
      for (final candidate in candidates.take(maxAttempts)) {
        final image = await _download(dio, candidate['url'] as String? ?? '');
        if (image != null) {
          return image;
        }
      }

      return null;
    } finally {
      if (ownsDio) {
        dio.close();
      }
    }
  }

  /// Downloads and decodes an image by [url], then fits it
  /// to [width] x [height]. Returns null on any failure —
  /// dead links are expected for aggregated content.
  Future<Image?> _download(Dio dio, String url) async {
    if (url.isEmpty) {
      return null;
    }

    final Response<List<int>> response;
    try {
      response = await dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
    } catch (_) {
      return null;
    }
    if (response.statusCode != 200 || response.data == null) {
      return null;
    }

    final bytes = Uint8List.fromList(response.data!);
    final decoder = findDecoderForData(bytes);
    if (decoder == null) {
      return null;
    }

    final Image image;
    try {
      final decoded = decoder.decode(bytes);
      if (decoded == null) {
        return null;
      }
      image = decoded;
    } catch (_) {
      return null;
    }

    return image.width == width && image.height == height
        ? image
        : _fitToSize(image);
  }

  /// Crops [src] to the [width] : [height] aspect (centered)
  /// and resizes it to exactly [width] x [height].
  Image _fitToSize(Image src) {
    final targetAspect = width / height;
    final srcAspect = src.width / src.height;

    var cropped = src;
    if (srcAspect > targetAspect) {
      final w = (src.height * targetAspect).round().clamp(1, src.width).toInt();
      cropped = copyCrop(
        src,
        x: (src.width - w) ~/ 2,
        y: 0,
        width: w,
        height: src.height,
      );
    } else if (srcAspect < targetAspect) {
      final h = (src.width / targetAspect).round().clamp(1, src.height).toInt();
      cropped = copyCrop(
        src,
        x: 0,
        y: (src.height - h) ~/ 2,
        width: src.width,
        height: h,
      );
    }

    return copyResize(cropped, width: width, height: height);
  }

  @override
  String toString() => '${super.toString()} base url `$baseUrl`';
}
