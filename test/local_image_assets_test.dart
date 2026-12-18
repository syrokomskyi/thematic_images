import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' show sha256;
import 'package:image/image.dart';
import 'package:test/test.dart';
import 'package:thematic_images/thematic_images.dart';

void main() {
  group('bundled local image assets', () {
    test('expose provenance, licensing, keywords, and integrity metadata', () {
      expect(localImageAssets, isNotEmpty);

      for (final asset in localImageAssets) {
        expect(asset.id, matches(RegExp(r'^[a-z0-9-]+$')));
        expect(asset.title, isNotEmpty);
        expect(asset.keywords, isNotEmpty);
        expect(asset.bytesBase64, isNotEmpty);
        expect(asset.sha256, matches(RegExp(r'^[0-9a-f]{64}$')));
        expect(asset.width, 512);
        expect(asset.height, 512);
        expect(asset.creator, isNotEmpty);
        expect(asset.license, isNotEmpty);
        expect(asset.licenseUrl, startsWith('https://'));
        expect(asset.source, isNotEmpty);
        expect(asset.provenance, isNotEmpty);
      }
    });

    test('base64 payloads decode as complete licensed images', () {
      for (final asset in localImageAssets) {
        final bytes = asset.bytes;
        expect(sha256.convert(bytes).toString(), asset.sha256);

        final image = findDecoderForData(bytes)?.decode(bytes);
        expect(image, isNotNull, reason: asset.id);
        expect(image!.width, asset.width);
        expect(image.height, asset.height);
      }
    });

    test('repository manifest matches embedded data and binary assets', () {
      final manifestFile = File('assets/local-images/manifest.json');
      expect(manifestFile.existsSync(), isTrue);

      final manifest =
          jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
      final entries =
          (manifest['assets'] as List<dynamic>).cast<Map<String, dynamic>>();
      expect(entries, hasLength(localImageAssets.length));

      for (final asset in localImageAssets) {
        final entry = entries.singleWhere((entry) => entry['id'] == asset.id);
        expect(entry['sha256'], asset.sha256);
        expect(entry['license'], asset.license);
        expect(entry['licenseUrl'], asset.licenseUrl);
        expect(entry['attributionRequired'], asset.attributionRequired);

        final file = File('assets/local-images/${asset.id}.webp');
        expect(file.existsSync(), isTrue);
        final bytes = file.readAsBytesSync();
        expect(sha256.convert(bytes).toString(), asset.sha256);
        expect(base64Encode(bytes), asset.bytesBase64);
      }
    });
  });

  group('LocalImages dataset adapter', () {
    test('uses a caller-supplied asset dataset', () async {
      final replacement = localImageAssets[1];
      final adapted = await LocalImages(
        width: 32,
        height: 32,
        key: 0,
        assets: [replacement],
      ).next;
      final bundledSecondAsset = await LocalImages(
        width: 32,
        height: 32,
        key: 1,
      ).next;

      expect(encodePng(adapted), equals(encodePng(bundledSecondAsset)));
    });

    test('rejects an empty caller-supplied dataset', () {
      expect(
        () => LocalImages(assets: const []),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.message,
            'message',
            contains('must not be empty'),
          ),
        ),
      );
    });
  });
}
