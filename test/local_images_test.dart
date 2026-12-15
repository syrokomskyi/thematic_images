import 'package:image/image.dart';
import 'package:test/test.dart';
import 'package:thematic_images/thematic_images.dart';

import 'helpers/files.dart';

void main() {
  group('LocalImages', () {
    test('Generate some images with same width and height', () async {
      clearOutputFolder('local');

      const w = 256;
      const h = 256;

      final images = LocalImages(width: w, height: h);
      for (var i = 0; i < 4; ++i) {
        final file = save('local', '${i}_${w}x$h.png', await images.next);
        checkFileImage(file, width: w, height: h);
      }
    });

    test('Same explicit key selects the same source image', () async {
      final first = await LocalImages(width: 32, height: 32, key: 7).next;
      final second = await LocalImages(width: 32, height: 32, key: 7).next;

      expect(encodePng(first), equals(encodePng(second)));
    });
  });
}
