import 'package:test/test.dart';
import 'package:thematic_images/thematic_images.dart';

void main() {
  group('Images dimensions', () {
    test('accepts positive integral dimensions', () {
      expect(LocalImages(width: 64, height: 32).width, equals(64));
      expect(NetworkImages(width: 64.0, height: 32).width, equals(64));
    });

    test('rejects zero dimensions', () {
      expect(() => LocalImages(width: 0), throwsArgumentError);
      expect(() => LocalImages(height: 0), throwsArgumentError);
      expect(() => NetworkImages(width: 0), throwsArgumentError);
      expect(() => NetworkImages(height: 0), throwsArgumentError);
    });

    test('rejects negative dimensions', () {
      expect(() => LocalImages(width: -1), throwsArgumentError);
      expect(() => LocalImages(height: -1), throwsArgumentError);
      expect(() => NetworkImages(width: -1), throwsArgumentError);
      expect(() => NetworkImages(height: -1), throwsArgumentError);
    });

    test('rejects fractional dimensions', () {
      expect(() => LocalImages(width: 64.5), throwsArgumentError);
      expect(() => LocalImages(height: 32.5), throwsArgumentError);
      expect(() => NetworkImages(width: 64.5), throwsArgumentError);
      expect(() => NetworkImages(height: 32.5), throwsArgumentError);
    });

    test('rejects non-finite dimensions', () {
      expect(() => LocalImages(width: double.nan), throwsArgumentError);
      expect(() => LocalImages(height: double.infinity), throwsArgumentError);
      expect(() => NetworkImages(width: double.nan), throwsArgumentError);
      expect(
        () => NetworkImages(height: double.negativeInfinity),
        throwsArgumentError,
      );
    });
  });
}
