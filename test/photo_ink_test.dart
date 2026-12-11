import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/widgets/photo_ink.dart';

void main() {
  test('a light corner is black ink and a dark corner is white', () {
    const width = 8;
    const height = 8;
    final pixels = Uint8List(width * height * 4);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final i = (y * width + x) * 4;
        final light = x >= 5 && y <= 1;
        pixels[i] = light ? 255 : 0;
        pixels[i + 1] = light ? 255 : 0;
        pixels[i + 2] = light ? 255 : 0;
        pixels[i + 3] = 255;
      }
    }

    final right = regionLuminance(
      pixels,
      width,
      height,
      spot: PhotoSpot.topRight,
      frameAspect: 1,
    );
    final left = regionLuminance(
      pixels,
      width,
      height,
      spot: PhotoSpot.topLeft,
      frameAspect: 1,
    );
    expect(right, isNotNull);
    expect(left, isNotNull);
    expect(luminanceIsLight(right!), isTrue);
    expect(luminanceIsLight(left!), isFalse);
  });

  test('cover crop ignores the sides a square frame would cut off', () {
    const width = 8;
    const height = 4;
    final pixels = Uint8List(width * height * 4);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final i = (y * width + x) * 4;
        // The wide photo's outer columns are white. A square cover hides them.
        final cropped = x < 2 || x >= 6;
        pixels[i] = cropped ? 255 : 0;
        pixels[i + 1] = cropped ? 255 : 0;
        pixels[i + 2] = cropped ? 255 : 0;
        pixels[i + 3] = 255;
      }
    }

    final tone = regionLuminance(
      pixels,
      width,
      height,
      spot: PhotoSpot.top,
      frameAspect: 1,
    );
    expect(tone, isNotNull);
    expect(luminanceIsLight(tone!), isFalse);
  });
}
