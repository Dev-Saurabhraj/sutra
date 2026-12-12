import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// What is wrong with a bill photo, if anything: worth a retake before Sutra tries to read it.
enum PhotoIssue { blurry, dark }

class PhotoQuality {
  const PhotoQuality({required this.sharpness, required this.brightness});

  /// Variance of the Laplacian on a small grey copy: printed text gives sharp edges, a shaken photo does not.
  final double sharpness;

  /// Mean grey level, 0 (black) – 255 (white).
  final double brightness;

  /// Measured on a 480 px wide copy. Set low on purpose: the owner is asked, never blocked.
  static const minSharpness = 40.0;
  static const minBrightness = 55.0;

  /// A photo that could not be measured is not held up.
  static const unknown = PhotoQuality(sharpness: double.infinity, brightness: 255);

  PhotoIssue? get issue => brightness < minBrightness ? PhotoIssue.dark : (sharpness < minSharpness ? PhotoIssue.blurry : null);
}

/// Measures a photo off the UI thread.
Future<PhotoQuality> checkPhoto(Uint8List bytes) => compute(measurePhoto, bytes);

PhotoQuality measurePhoto(Uint8List bytes) {
  img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } catch (_) {
    decoded = null; // a format the package can't read: let the server try it
  }
  if (decoded == null || decoded.width < 8 || decoded.height < 8) return PhotoQuality.unknown;
  final small = decoded.width > 480 ? img.copyResize(decoded, width: 480) : decoded;
  final w = small.width;
  final h = small.height;
  final grey = Float64List(w * h);
  var sum = 0.0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = small.getPixel(x, y);
      final v = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
      grey[y * w + x] = v;
      sum += v;
    }
  }
  var n = 0;
  var mean = 0.0;
  var m2 = 0.0;
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      final lap = 4 * grey[i] - grey[i - 1] - grey[i + 1] - grey[i - w] - grey[i + w];
      n++;
      final d = lap - mean;
      mean += d / n;
      m2 += d * (lap - mean);
    }
  }
  return PhotoQuality(sharpness: n > 1 ? m2 / (n - 1) : 0, brightness: sum / (w * h));
}
