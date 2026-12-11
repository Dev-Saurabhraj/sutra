import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Reads the printed text in a photo on the phone itself: no internet, no AI key, nothing leaves the phone
/// but the text. Behind an interface so screens don't depend on the plugin (and tests can fake it).
abstract interface class PhotoTextReader {
  /// False where the phone can't read text (web, desktop): photos then need the AI on the server.
  bool get available;

  /// The text, one printed row per line with its cells joined by " | ". Null if nothing could be read.
  Future<String?> read(String path);
}

class DevicePhotoTextReader implements PhotoTextReader {
  @override
  bool get available => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<String?> read(String path) async {
    if (!available) return null;
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final found = await recognizer.processImage(InputImage.fromFilePath(path));
      final lines = [
        for (final block in found.blocks)
          for (final line in block.lines) (text: line.text, box: line.boundingBox),
      ];
      final rows = rowsFromBoxes(lines);
      return rows.trim().isEmpty ? null : rows;
    } catch (_) {
      return null;
    } finally {
      await recognizer.close();
    }
  }
}

/// Rebuilds a bill's rows from where each piece of text sits. Text recognition returns a table column by
/// column ("Qty" block, "Rate" block…); a bill is read row by row (qty × rate = amount), so pieces whose
/// vertical centres line up become one row, left to right.
String rowsFromBoxes(List<({String text, Rect box})> lines) {
  final sorted = [...lines.where((l) => l.text.trim().isNotEmpty)]..sort((a, b) => a.box.center.dy.compareTo(b.box.center.dy));
  final rows = <List<({String text, Rect box})>>[];
  for (final l in sorted) {
    final row = rows.isEmpty ? null : rows.last;
    if (row != null) {
      final centre = row.map((e) => e.box.center.dy).reduce((a, b) => a + b) / row.length;
      final height = row.map((e) => e.box.height).reduce((a, b) => a < b ? a : b);
      if ((l.box.center.dy - centre).abs() <= 0.6 * (l.box.height < height ? l.box.height : height)) {
        row.add(l);
        continue;
      }
    }
    rows.add([l]);
  }
  return rows.map((r) => (r..sort((a, b) => a.box.left.compareTo(b.box.left))).map((e) => e.text.trim()).join(' | ')).join('\n');
}
