import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sutra/app/providers.dart';
import 'package:sutra/features/brief/brief_screen.dart';
import 'package:sutra/features/profit/data/profit_repository.dart';
import 'package:sutra/features/profit/domain/profit_models.dart';
import 'package:sutra/features/profit/presentation/profit_screen.dart';
import 'package:sutra/features/shell/reach.dart';
import 'package:sutra/features/stock/data/stock_repository.dart';
import 'package:sutra/features/stock/domain/purchase_plan_models.dart';
import 'package:sutra/features/stock/presentation/purchase_plan_screen.dart';

final _profitJson = {
  'month': {'key': '2026-12', 'label': 'Dec 2026'},
  'months': [
    {'key': '2026-12', 'label': 'Dec 2026'},
    {'key': '2026-11', 'label': 'Nov 2026'},
  ],
  'inProgress': true,
  'invoices': 4,
  'materialBasis': 'IN_SOLD',
  'materialsBought': 149707.81,
  'sales': 266580,
  'materials': 172534.5,
  'wages': 25920,
  'expenses': [
    {'kind': 'RENT', 'amount': 6000},
    {'kind': 'ELECTRICITY', 'amount': 1850},
  ],
  'expensesTotal': 7850,
  'costs': 206304.5,
  'profit': 60275.5,
  'marginPct': 22.6,
  'shares': {'materials': 64.7, 'wages': 9.7, 'expenses': 2.9, 'profit': 22.6},
  'previous': {'label': 'Nov 2026', 'sales': 56880, 'profit': -10931},
  'change': {'sales': 368.7, 'profit': 651.4},
};

final _planJson = {
  'suppliers': [
    {
      'supplier': {'id': 's1', 'name': 'Mahalaxmi Zari Works', 'phone': '+919800000099', 'leadTimeDays': 5},
      'lines': [
        {'materialId': 'm1', 'name': 'Zari (metallic thread)', 'nameHi': 'ज़री', 'unit': 'kg', 'qty': 3, 'rate': 9200, 'amount': 27600, 'daysLeft': 4.2, 'status': 'CRITICAL'},
        {'materialId': 'm2', 'name': 'Cotton yarn', 'nameHi': 'सूती धागा', 'unit': 'kg', 'qty': 12, 'rate': 460, 'amount': 5520, 'daysLeft': 11, 'status': 'LOW'},
      ],
      'total': 33120,
      'critical': true,
      'eta': '15 Dec',
      'etaHi': '15 दिस॰',
    },
  ],
  'withoutSupplier': [
    {'materialId': 'm3', 'name': 'Dye', 'nameHi': 'रंग', 'unit': 'kg', 'qty': 2, 'rate': 800, 'amount': 1600, 'daysLeft': 9, 'status': 'LOW'},
  ],
  'total': 33120,
};

Future<Widget> _app(Widget screen, List<Override> overrides, {String lang = 'hi'}) async {
  SharedPreferences.setMockInitialValues({'sutra.lang': lang});
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(overrides: [sharedPrefsProvider.overrideWithValue(prefs), ...overrides], child: MaterialApp(home: screen));
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('hi');
    await initializeDateFormatting('en_IN');
  });

  group('profit models (K3)', () {
    test('reads the report, its cost heads and last month', () {
      final p = ProfitReport.fromJson(_profitJson);
      expect(p.profit, 60275.5);
      expect(p.isLoss, isFalse);
      expect(p.traderBasis, isFalse);
      expect(p.expenses.first, (ExpenseHead.rent, 6000.0));
      expect(p.previousLabel, 'Nov 2026');
      expect(p.months.map((m) => m.key), ['2026-12', '2026-11']);
    });

    test('an unknown cost head from a newer server falls back to Other', () {
      expect(ExpenseHead.of('INSURANCE'), ExpenseHead.other);
    });
  });

  test('purchase plan reads suppliers, lines and materials without a supplier', () {
    final plan = PurchasePlan.fromJson(_planJson);
    expect(plan.suppliers.single.lines.first.critical, isTrue);
    expect(plan.withoutSupplier.single.name, 'Dye');
    expect(plan.isEmpty, isFalse);
  });

  test('a helper cannot open profit, the morning summary or the purchase plan; voice costs are money', () {
    expect(blockedForHelper('/profit'), isTrue);
    expect(blockedForHelper('/brief'), isTrue);
    expect(blockedForHelper('/purchase-plan'), isTrue);
    expect(helperMoneyKinds.contains('EXPENSE'), isTrue);
  });

  for (final lang in ['hi', 'en']) {
    testWidgets('profit screen fits a small phone ($lang)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(await _app(const ProfitScreen(), [
        profitProvider.overrideWith((ref) async => ProfitReport.fromJson(_profitJson)),
        expensesProvider.overrideWith((ref) async => [
              Expense.fromJson({'id': 'e1', 'kind': 'RENT', 'amount': 6000, 'note': 'Karkhana kiraya', 'paidOn': '2026-12-02T00:00:00.000Z', 'source': 'APP'}),
              Expense.fromJson({'id': 'e2', 'kind': 'ELECTRICITY', 'amount': 1850, 'note': 'bijli ka 1850 diya', 'paidOn': '2026-12-09T00:00:00.000Z', 'source': 'VOICE'}),
            ]),
      ], lang: lang));
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('₹60,276'), findsNWidgets(2)); // headline + bottom line of the breakdown
      expect(find.textContaining(lang == 'hi' ? 'किराया' : 'Rent'), findsWidgets);
    });
  }

  testWidgets('purchase plan: quantities can be changed before sending', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(await _app(const PurchasePlanScreen(), [purchasePlanProvider.overrideWith((ref) async => PurchasePlan.fromJson(_planJson))], lang: 'en'));
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Mahalaxmi Zari Works'), findsOneWidget);
    expect(find.text('₹33,120'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.remove_rounded).first); // 3 kg zari → 2.5 kg
    await tester.pump();
    expect(find.text('₹28,520'), findsOneWidget);
    expect(find.text('No supplier added for these'), findsOneWidget);
  });

  testWidgets('morning summary shows each line and can be shared', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final brief = MorningBrief.fromJson({
      'hi': 'सुप्रभात', 'en': 'Good morning',
      'shareUrl': {'hi': 'https://wa.me/?text=a', 'en': 'https://wa.me/?text=b'},
      'lines': [
        {'kind': 'SALES', 'hi': 'कल ₹12,800 की बिक्री हुई', 'en': "Yesterday's sales: ₹12,800", 'route': '/gst'},
        {'kind': 'STOCK', 'hi': 'ज़री कम है', 'en': 'Running low: Zari', 'route': '/purchase-plan'},
      ],
    });
    await tester.pumpWidget(await _app(const BriefScreen(), [briefProvider.overrideWith((ref) async => brief)], lang: 'en'));
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Running low: Zari'), findsOneWidget);
    expect(find.text('Share on WhatsApp'), findsOneWidget);
  });
}
