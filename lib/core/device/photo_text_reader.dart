import 'dart:math' as math;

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

typedef TextLine = ({String text, Rect box});

class DevicePhotoTextReader implements PhotoTextReader {
  @override
  bool get available => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<String?> read(String path) async {
    if (!available) return null;
    final image = InputImage.fromFilePath(path);
    final latin = await _lines(TextRecognitionScript.latin, image);
    if (latin == null) return null;
    // Hindi on the bill (kachcha bills, Hindi item names): the Latin model turns it into noise, so a second pass
    // reads it. A phone without the Hindi model just keeps the Latin reading.
    final hindi = await _lines(TextRecognitionScript.devanagiri, image) ?? const <TextLine>[];
    final rows = rowsFromBoxes(mergeScripts(latin, hindi));
    return rows.trim().isEmpty ? null : rows;
  }

  Future<List<TextLine>?> _lines(TextRecognitionScript script, InputImage image) async {
    final recognizer = TextRecognizer(script: script);
    try {
      final found = await recognizer.processImage(image);
      return [
        for (final block in found.blocks)
          for (final line in block.lines) (text: line.text, box: line.boundingBox),
      ];
    } catch (_) {
      return null;
    } finally {
      await recognizer.close();
    }
  }
}

final _devanagari = RegExp(r'[ऀ-ॿ]');

/// Puts the two readings together: every line the Hindi model read in Devanagari replaces whatever the Latin
/// model made of the same spot; everything else (English, numbers, GSTIN) comes from the Latin model.
List<TextLine> mergeScripts(List<TextLine> latin, List<TextLine> devanagari) {
  final hindi = devanagari.where((l) => _devanagari.hasMatch(l.text)).toList();
  if (hindi.isEmpty) return latin;
  double area(Rect r) => math.max(0, r.width) * math.max(0, r.height);
  bool covered(Rect r) => hindi.any((h) {
        final overlap = r.intersect(h.box);
        if (overlap.width <= 0 || overlap.height <= 0) return false;
        return area(overlap) >= 0.5 * math.min(area(r), area(h.box));
      });
  return [...latin.where((l) => !covered(l.box)), ...hindi];
}

/// Rebuilds a bill's rows from where each piece of text sits. Text recognition returns a table column by
/// column ("Qty" block, "Rate" block…); a bill is read row by row (qty × rate = amount), so pieces whose
/// vertical centres line up become one row, left to right.
String rowsFromBoxes(List<TextLine> lines) {
  final sorted = [...lines.where((l) => l.text.trim().isNotEmpty)]..sort((a, b) => a.box.center.dy.compareTo(b.box.center.dy));
  final rows = <List<TextLine>>[];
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
