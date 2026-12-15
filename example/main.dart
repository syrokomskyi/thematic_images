import 'dart:io';

import 'package:image/image.dart';
import 'package:thematic_images/thematic_images.dart';

void main() async {
  // get an image generator
  final images = NetworkImages(keywords: ['castle']);

  // generate an image and save as PNG file
  final image = await images.next;
  if (image.width == 0 || image.height == 0) {
    stderr.writeln('Openverse returned no decodable image.');
    exitCode = 1;
    return;
  }

  const file = '_output/example_image.png';
  final encoder = findEncoderForNamedImage(file)!;
  final bytes = encoder.encode(image);
  File(file)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes);
  stdout.writeln('Image written to `$file`.');
}
