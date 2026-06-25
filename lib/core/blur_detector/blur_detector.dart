import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

class BlurDetector {
  static const double _blurThreshold = 100.0;

  static Future<bool> isBlurred(String imagePath) async {
    try {
      final file = File(imagePath);
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 200);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      final byteData = await image.toByteData();
      if (byteData == null) return true;

      final pixels = byteData.buffer.asUint8List();
      final laplacianVariance = _computeLaplacianVariance(
        pixels,
        image.width,
        image.height,
      );

      return laplacianVariance < _blurThreshold;
    } catch (e) {
      return true;
    }
  }

  static double _computeLaplacianVariance(
    Uint8List pixels,
    int width,
    int height,
  ) {
    final grayscale = List.generate(width * height, (i) {
      final offset = i * 4;
      final r = pixels[offset];
      final g = pixels[offset + 1];
      final b = pixels[offset + 2];
      return (0.299 * r + 0.587 * g + 0.114 * b).toInt();
    });

    final laplacian = List.filled(width * height, 0);
    const kernel = [
      [0, 1, 0],
      [1, -4, 1],
      [0, 1, 0],
    ];

    for (int y = 1; y < height - 1; y++) {
      for (int x = 1; x < width - 1; x++) {
        int sum = 0;
        for (int ky = -1; ky <= 1; ky++) {
          for (int kx = -1; kx <= 1; kx++) {
            sum += grayscale[(y + ky) * width + (x + kx)] *
                kernel[ky + 1][kx + 1];
          }
        }
        laplacian[y * width + x] = sum;
      }
    }

    final mean = laplacian.reduce((a, b) => a + b) / laplacian.length;
    final variance = laplacian
            .map((v) => pow(v - mean, 2))
            .reduce((a, b) => a + b) /
        laplacian.length;

    return variance;
  }
}
