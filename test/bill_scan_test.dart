import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sutra/app/providers.dart';
import 'package:sutra/core/device/photo_text_reader.dart';
import 'package:sutra/features/bills/data/bill_repository.dart';
import 'package:sutra/features/bills/domain/bill_models.dart';
import 'package:sutra/features/bills/presentation/bill_controller.dart';
import 'package:sutra/features/bills/presentation/bill_screen.dart';

// a real 1×1 PNG, so the photo strip can decode it
final _png = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=');

Map<String, dynamic> _bill({double qty = 4, double rate = 9150}) => {
      'supplierName': 'Mahalaxmi Zari Works',
      'supplierGstin': '24AAMFM4821Q1ZX',
      'billNo': 'MZW/2627/0418',
      'billDate': '2026-12-08',
      'items': [
        {'description': 'Tested Zari Thread (Gold) 2/30', 'hsn': '5605', 'qty': qty, 'unit': 'kg', 'rate': rate, 'materialId': 'm-zari'},
      ],
      'taxable': 36600,
      'cgst': 0,
      'sgst': 0,
      'igst': 1830,
      'total': 38430,
    };

Map<String, dynamic> _draft(Map<String, dynamic> bill, {String parser = 'phone'}) {
  final items = (bill['items'] as List).cast<Map<String, dynamic>>();
  final sum = items.fold<double>(0, (a, i) => a + (i['qty'] as num) * (i['rate'] as num));
  return {
    'scanId': 'scan-1',
    'parser': parser,
    'bill': bill,
    'checks': {
      'gstin': {'valid': true},
      'mathOk': (sum - (bill['taxable'] as num)).abs() <= 2,
      'itc': (bill['cgst'] as num) + (bill['sgst'] as num) + (bill['igst'] as num),
    },
    'supplier': {'known': true, 'id': 's1', 'name': bill['supplierName']},
    'materials': [
      {'id': 'm-zari', 'name': 'Zari (gold)', 'nameHi': 'ज़री', 'unit': 'kg'},
    ],
  };
}

class _FakeReader implements PhotoTextReader {
  String? readPath;
  @override
  bool get available => true;
  @override
  Future<String?> read(String path) async {
    readPath = path;
    return 'MAHALAXMI ZARI WORKS\n1 | Tested Zari Thread | 5605 | 4 | kg | 9,150.00 | 36,600.00';
  }
}

class _FakeBills implements BillRepository {
  String? sentText;
  Map<String, dynamic>? revised;

  @override
  Future<({bool aiEnabled, List<SampleBill> samples})> samples() async => (aiEnabled: false, samples: <SampleBill>[]);

  @override
  Future<BillDraft> scanPhoto(BillPhoto photo, {String? text}) async {
    sentText = text;
    return BillDraft.fromJson(_draft(_bill()));
  }

  @override
  Future<BillDraft> scanSample(String key) async => BillDraft.fromJson(_draft(_bill(), parser: 'sample'));

  @override
  Future<BillDraft> revise(String scanId, Map<String, dynamic> bill) async {
    revised = bill;
    return BillDraft.fromJson(_draft(bill));
  }

  @override
  Future<BillSaved> confirm(String scanId, List<String?> materialIds) => throw UnimplementedError();
}

void main() {
  group('rebuilding bill rows from where the text sits', () {
    test('columns read separately come back as rows, left to right', () {
      // the phone returns the table column by column; each cell knows where it was
      final rows = rowsFromBoxes([
        (text: '36,600.00', box: const Rect.fromLTWH(600, 302, 90, 20)),
        (text: 'Tested Zari Thread', box: const Rect.fromLTWH(40, 300, 220, 22)),
        (text: 'MAHALAXMI ZARI WORKS', box: const Rect.fromLTWH(120, 20, 400, 40)),
        (text: '4.000', box: const Rect.fromLTWH(320, 301, 50, 20)),
        (text: 'Grand Total', box: const Rect.fromLTWH(40, 400, 120, 22)),
        (text: '9,150.00', box: const Rect.fromLTWH(450, 299, 80, 20)),
        (text: '38,430.00', box: const Rect.fromLTWH(600, 403, 90, 20)),
      ]);
      expect(rows.split('\n'), [
        'MAHALAXMI ZARI WORKS',
        'Tested Zari Thread | 4.000 | 9,150.00 | 36,600.00',
        'Grand Total | 38,430.00',
      ]);
    });

    test('nothing to read gives nothing', () {
      expect(rowsFromBoxes([]), '');
    });
  });

  group('snap a bill without the AI', () {
    late _FakeBills bills;
    late _FakeReader reader;
    late ProviderContainer c;

    setUp(() {
      bills = _FakeBills();
      reader = _FakeReader();
      c = ProviderContainer(overrides: [billRepositoryProvider.overrideWithValue(bills), photoTextReaderProvider.overrideWithValue(reader)]);
      c.listen(billControllerProvider, (_, _) {});
    });
    tearDown(() => c.dispose());

    test('the phone reads the photo and sends its text along with it', () async {
      await c.read(billControllerProvider.notifier).readPhoto(BillPhoto(bytes: Uint8List.fromList(_png), mediaType: 'image/png', path: '/photos/bill.jpg'));
      expect(reader.readPath, '/photos/bill.jpg');
      expect(bills.sentText, contains('9,150.00'));
      final st = c.read(billControllerProvider);
      expect(st.phase, BillPhase.draft);
      expect(st.draft!.readOnPhone, isTrue);
      expect(st.choices, ['m-zari']);
    });

    test('a photo from the web (no path) is sent without text', () async {
      await c.read(billControllerProvider.notifier).readPhoto(BillPhoto(bytes: Uint8List.fromList(_png), mediaType: 'image/png'));
      expect(reader.readPath, isNull);
      expect(bills.sentText, isNull);
    });
  });

  testWidgets('the owner corrects a misread qty and the draft is checked again', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'sutra.lang': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final bills = _FakeBills();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        billRepositoryProvider.overrideWithValue(bills),
        photoTextReaderProvider.overrideWithValue(_FakeReader()),
      ],
      child: const MaterialApp(home: BillScreen()),
    ));
    await tester.pump();
    // with the phone able to read, the camera works even though the server's AI is off
    expect(find.text('Keep the whole bill in the frame, flat and in good light.'), findsOneWidget);

    final container = ProviderScope.containerOf(tester.element(find.byType(BillScreen)));
    await container.read(billControllerProvider.notifier).readPhoto(BillPhoto(bytes: Uint8List.fromList(_png), mediaType: 'image/png', path: '/b.jpg'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Read on this phone'), findsOneWidget);
    expect(find.text('ADDS UP'), findsOneWidget);

    await tester.tap(find.text('Correct'));
    await tester.pumpAndSettle();
    expect(find.text('Correct the reading'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Qty'), '3');
    await tester.pump();
    final keep = find.text('Check and keep');
    await tester.ensureVisible(keep);
    await tester.tap(keep);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final items = (bills.revised!['items'] as List).cast<Map<String, dynamic>>();
    expect(items.single['qty'], 3);
    expect(items.single['materialId'], 'm-zari'); // the material choice survives the correction
    expect(find.text('Correct the reading'), findsNothing); // sheet closed
    // 3 × 9,150 no longer matches the printed 36,600: the re-check says so
    expect(find.text("DOESN'T ADD UP"), findsOneWidget);
  });
}
