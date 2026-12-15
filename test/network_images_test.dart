import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:image/image.dart';
import 'package:test/test.dart';
import 'package:thematic_images/thematic_images.dart';

import 'helpers/fake_http_client_adapter.dart';
import 'helpers/files.dart';

void main() {
  group('NetworkImages', () {
    test('downloads a candidate and fits requested dimensions', () async {
      final source = solidPng(width: 4, height: 2, r: 200, g: 20, b: 10);
      final adapter = FakeHttpClientAdapter((options) async {
        if (options.uri.host == 'api.openverse.org') {
          return jsonResponse({
            'results': [
              {'url': 'https://images.test/source.png'},
            ],
          });
        }
        return ResponseBody.fromBytes(source, 200);
      });
      final dio = Dio()..httpClientAdapter = adapter;
      final images = NetworkImages(
        keywords: ['castle'],
        width: 2,
        height: 2,
        dio: dio,
      );

      final image = await images.next;

      expect(image.width, equals(2));
      expect(image.height, equals(2));
      expect(adapter.requestedUris, hasLength(2));
      final searchUri = adapter.requestedUris.first;
      expect(searchUri.queryParameters['q'], equals('castle'));
      expect(searchUri.queryParameters['page_size'], equals('20'));
      expect(int.parse(searchUri.queryParameters['page']!),
          inInclusiveRange(1, 5));
      expect(adapter.closeCount, equals(0));
    });

    test('retries a dead download until a candidate decodes', () async {
      final source = solidPng(width: 2, height: 2, r: 10, g: 200, b: 10);
      var downloadRequests = 0;
      final adapter = FakeHttpClientAdapter((options) async {
        if (options.uri.host == 'api.openverse.org') {
          return jsonResponse({
            'results': [
              {'url': 'https://images.test/dead.png'},
              {'url': 'https://images.test/alive.png'},
            ],
          });
        }

        ++downloadRequests;
        if (downloadRequests == 1) {
          return ResponseBody.fromBytes(const [], 404);
        }
        return ResponseBody.fromBytes(source, 200);
      });
      final dio = Dio()..httpClientAdapter = adapter;
      final images = NetworkImages(
        keywords: ['castle'],
        width: 2,
        height: 2,
        dio: dio,
      );

      final image = await images.next;

      expect(image.width, equals(2));
      expect(image.height, equals(2));
      expect(downloadRequests, equals(2));
    });

    test('returns the empty image when search results are empty', () async {
      final adapter = FakeHttpClientAdapter((options) async {
        return jsonResponse({
          'results': const <Object?>[],
        });
      });
      final dio = Dio()..httpClientAdapter = adapter;
      final images = NetworkImages(width: 2, height: 2, dio: dio);

      final image = await images.next;

      expect(image.width, equals(0));
      expect(image.height, equals(0));
      expect(adapter.requestedUris, hasLength(1));
    });

    test('returns the empty image when downloads are undecodable', () async {
      final adapter = FakeHttpClientAdapter((options) async {
        if (options.uri.host == 'api.openverse.org') {
          return jsonResponse({
            'results': [
              {'url': 'https://images.test/bad.png'},
            ],
          });
        }
        return ResponseBody.fromBytes(const [0, 1, 2, 3], 200);
      });
      final dio = Dio()..httpClientAdapter = adapter;
      final images = NetworkImages(width: 2, height: 2, dio: dio);

      final image = await images.next;

      expect(image.width, equals(0));
      expect(image.height, equals(0));
    });

    test('clamps extreme aspect crops to nonzero dimensions', () async {
      final source = solidPng(width: 1, height: 100, r: 10, g: 10, b: 200);
      final adapter = FakeHttpClientAdapter((options) async {
        if (options.uri.host == 'api.openverse.org') {
          return jsonResponse({
            'results': [
              {'url': 'https://images.test/tall.png'},
            ],
          });
        }
        return ResponseBody.fromBytes(source, 200);
      });
      final dio = Dio()..httpClientAdapter = adapter;
      final images = NetworkImages(width: 10, height: 1, dio: dio);

      final image = await images.next;

      expect(image.width, equals(10));
      expect(image.height, equals(1));
    });

    test(
      'live Openverse smoke',
      timeout: const Timeout.factor(2),
      () async {
        clearOutputFolder('network');

        final images = NetworkImages(
          keywords: ['castle'],
          width: 128,
          height: 96,
        );
        final image = await images.next;

        expect(image.width, equals(128));
        expect(image.height, equals(96));
        final file = save('network', 'live.png', image);
        checkFileImage(file, width: 128, height: 96);
      },
      tags: ['network'],
    );
  });
}

ResponseBody jsonResponse(Object? body) => ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

Uint8List solidPng({
  required int width,
  required int height,
  required int r,
  required int g,
  required int b,
}) {
  final image = Image(width: width, height: height, numChannels: 3);
  for (var y = 0; y < height; ++y) {
    for (var x = 0; x < width; ++x) {
      image.setPixelRgb(x, y, r, g, b);
    }
  }
  return Uint8List.fromList(encodePng(image));
}
