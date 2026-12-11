import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sutra/core/device/photo_quality.dart';
import 'package:sutra/core/device/photo_text_reader.dart';
import 'package:sutra/features/bills/domain/bill_models.dart';
import 'package:sutra/features/voice/domain/voice_models.dart';

/// A 600×400 "page": light paper, with dark text-like stripes when [sharp], else a flat grey.
img.Image _page({required bool sharp, int paper = 230}) {
  final page = img.Image(width: 600, height: 400);
  img.fill(page, color: img.ColorRgb8(paper, paper, paper));
  if (sharp) {
    for (var y = 20; y < 380; y += 12) {
      for (var x = 30; x < 570; x += 7) {
        img.fillRect(page, x1: x, y1: y, x2: x + 3, y2: y + 5, color: img.ColorRgb8(20, 20, 20));
      }
    }
  }
  return page;
}

void main() {
  group('photo check before reading a bill', () {
    test('a sharp, bright page passes', () {
      final q = measurePhoto(img.encodeJpg(_page(sharp: true)));
      expect(q.issue, isNull);
    });

    test('a page with no edges is blurry', () {
      final q = measurePhoto(img.encodeJpg(img.gaussianBlur(_page(sharp: true), radius: 12)));
      expect(q.issue, PhotoIssue.blurry);
    });

    test('a dark page is dark (checked before blur)', () {
      final q = measurePhoto(img.encodePng(_page(sharp: false, paper: 25)));
      expect(q.issue, PhotoIssue.dark);
    });

    test('something that is not an image is never held up', () {
      expect(measurePhoto(Uint8List.fromList([1, 2, 3])).issue, isNull);
    });
  });

  group('Hindi and English text on one bill', () {
    test('Hindi lines replace the Latin noise at the same spot; the rest stays', () {
      final latin = [
        (text: 'Raju Traders', box: const Rect.fromLTWH(10, 10, 200, 20)),
        (text: 'Sl 3ft 7ft', box: const Rect.fromLTWH(10, 50, 120, 20)), // what the Latin model made of the Hindi
        (text: '2 | 9000 | 18000', box: const Rect.fromLTWH(200, 50, 200, 20)),
      ];
      final hindi = [
        (text: 'ज़री सुनहरी', box: const Rect.fromLTWH(12, 50, 118, 20)),
        (text: 'Raju Traders', box: const Rect.fromLTWH(10, 10, 200, 20)), // Latin text from the Hindi pass is ignored
      ];
      final rows = rowsFromBoxes(mergeScripts(latin, hindi));
      expect(rows, 'Raju Traders\nज़री सुनहरी | 2 | 9000 | 18000');
    });

    test('no Hindi on the bill: the Latin reading as it was', () {
      final latin = [(text: 'Total 210', box: const Rect.fromLTWH(0, 0, 100, 20))];
      expect(mergeScripts(latin, const []), latin);
    });
  });

  group('voice: which item?', () {
    Map<String, dynamic> action({bool guessed = false, bool pick = true}) => {
          'kind': 'PRODUCE',
          'label': 'Made 4 × Chanderi Saree',
          'labelHi': '4 चंदेरी साड़ी बनीं',
          'productId': 'saree',
          'materialId': '',
          'index': 1,
          'guessed': guessed,
          if (pick)
            'pick': {
              'field': 'productId',
              'options': [
                {'id': 'saree', 'name': 'Chanderi Saree', 'nameHi': 'चंदेरी साड़ी'},
                {'id': 'dupatta', 'name': 'Chanderi Dupatta', 'nameHi': 'चंदेरी दुपट्टा'},
              ],
            },
        };
    Map<String, dynamic> preview(List<Map<String, dynamic>> actions) =>
        {'entryId': 'e1', 'transcript': 'aaj 4 bani', 'replyHi': '', 'parser': 'rules', 'canSave': false, 'actions': actions};

    test('a guessed item with choices needs the owner to choose', () {
      final p = VoicePreview.fromJson(preview([action(guessed: true)]));
      final a = p.actions.single;
      expect(p.needsChoice, isTrue);
      expect(a.index, 1);
      expect(a.selectedId, 'saree');
      expect(a.options.map((o) => o.id), ['saree', 'dupatta']);
    });

    test('a named item can still be changed but needs no answer', () {
      final p = VoicePreview.fromJson(preview([action()]));
      expect(p.needsChoice, isFalse);
      expect(p.actions.single.canPick, isTrue);
    });

    test('money lines and older servers: nothing to choose', () {
      final p = VoicePreview.fromJson(preview([action(pick: false)..remove('index')..remove('guessed')]));
      expect(p.needsChoice, isFalse);
      expect(p.actions.single.canPick, isFalse);
      expect(p.actions.single.index, 0);
    });
  });

  test('bill lines remembered from the last bill are marked; older servers send none', () {
    final base = {
      'scanId': 's',
      'parser': 'phone',
      'bill': {
        'supplierName': 'M',
        'supplierGstin': '',
        'billNo': '1',
        'billDate': '2026-12-08',
        'items': [
          {'description': 'Zari 2ply', 'hsn': '', 'qty': 1, 'unit': 'kg', 'rate': 1, 'materialId': 'z'},
        ],
        'taxable': 1,
        'cgst': 0,
        'sgst': 0,
        'igst': 0,
        'total': 1,
      },
      'checks': {'gstin': {'valid': false}, 'mathOk': true, 'itc': 0},
      'supplier': {'known': true, 'id': 's1', 'name': 'M'},
      'materials': const [],
    };
    expect(BillDraft.fromJson({...base, 'learned': [true]}).learnedAt(0), isTrue);
    expect(BillDraft.fromJson(base).learnedAt(0), isFalse);
  });
}
