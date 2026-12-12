import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sutra/app/providers.dart';
import 'package:sutra/core/l10n/strings_en.dart';
import 'package:sutra/core/l10n/strings_hi.dart';
import 'package:sutra/features/agents/data/agent_desk_repository.dart';
import 'package:sutra/features/agents/domain/agent_desk.dart';
import 'package:sutra/features/agents/presentation/agent_text.dart';
import 'package:sutra/features/agents/presentation/step_feed.dart';
import 'package:sutra/features/guide/domain/feature_catalog.dart';
import 'package:sutra/features/guide/presentation/features_screen.dart';
import 'package:sutra/features/guide/presentation/guide_controller.dart';
import 'package:sutra/features/home/data/home_orders.dart';
import 'package:sutra/features/home/data/home_repository.dart';
import 'package:sutra/features/home/domain/home_models.dart';
import 'package:sutra/features/home/presentation/home_screen.dart';
import 'package:sutra/features/home/domain/today_tasks.dart';
import 'package:sutra/features/orders/domain/order_models.dart';

/// An order the agents are handling, as the order list API returns it.
Order _agentOrder({Map<String, dynamic>? advance, String code = 'SUT-1227', bool agents = true, String agentStatus = 'WAITING', String business = 'Saanjh Studio'}) => Order.fromJson({
      'agent': agents ? {'status': agentStatus, 'stage': agentStatus == 'DONE' ? null : 'INTAKE'} : null,
      'advance': advance,
      'code': code, 'status': 'QUOTED', 'qty': 500, 'rate': 3380, 'createdAt': '2026-12-12T08:00:00Z', 'wantedBy': '2026-12-30T00:00:00Z',
      'product': {'id': 'p1', 'name': 'Chanderi Silk-Cotton Saree', 'nameHi': 'चंदेरी सिल्क-कॉटन साड़ी', 'palette': 'neel', 'imageUrl': null, 'price': 3070, 'stock': 35},
      'buyer': {'name': 'Saanjh', 'business': business, 'city': 'Mumbai', 'phone': null},
      'lastMessage': {'text': '🤖 Sutra ने मोलभाव किया', 'textHi': '🤖 Sutra ने मोलभाव किया: ₹3,380 पर तय', 'textEn': 'Deal ✅ 500 at ₹3,380/pc', 'sender': 'SUTRA'},
    });

HomeSummary _home({int newRequests = 0, int rawLow = 0, double toReceive = 0, double toPay = 0, double wageDue = 0, double overdue = 0, int gstIssues = 0, bool trader = false, List<Map<String, dynamic>> alerts = const []}) =>
    HomeSummary.fromJson({
      'producer': {
        'id': 'p', 'name': 'Rohit Kushwaha', 'businessName': 'Kushwaha Handloom', 'city': 'Chanderi', 'state': 'Madhya Pradesh',
        'gstin': null, 'gstScheme': 'REGULAR', 'udyamNumber': null, 'machines': 12, 'avatarColor': '#B4441F', 'cluster': null,
        'industry': {'key': 'handloom', 'name': 'Handloom', 'nameHi': 'हथकरघा', 'machine': 'loom', 'machineHi': 'करघा', 'emoji': '🧵'},
        'businessKind': trader ? 'TRADER' : 'MAKER',
      },
      'greeting': {'hi': 'नमस्ते', 'en': 'Namaste'},
      'spoken': {'hi': '', 'en': ''},
      'alerts': alerts,
      'kpis': {'sales30d': 0, 'invoices30d': 0, 'stockValue': 0, 'toReceive': toReceive, 'toPay': toPay, 'openOrders': 0, 'newRequests': newRequests},
      'flow': {'kind': trader ? 'TRADER' : 'MAKER', 'suppliers': 1, 'rawItems': 3, 'rawLow': rawLow, 'making': 0, 'readyUnits': 5, 'clients': 2},
      'labour': {'workers': 2, 'presentToday': 1, 'wageDue': wageDue, 'overdue': overdue, 'advancePending': 0},
      'gst': {'scheme': 'REGULAR', 'period': 'Dec 2026', 'due': 0, 'itc': 0, 'issues': gstIssues},
      'materials': [],
      'profit': {'month': 'Dec 2026', 'sales': 266580, 'profit': 60275.5, 'marginPct': 22.6, 'change': 651.4},
    });

List<Map<String, dynamic>> _agents({String? busy}) => [
      for (final a in ['ORCHESTRATOR', 'SALES', 'PRODUCTION', 'INVENTORY', 'FINANCE']) {'agent': a, 'busy': a == busy, 'lastAction': null, 'at': null},
    ];

/// The AI team mid-deal, as `GET /agents/desk` returns it: Sales just agreed the price, the owner's OK is next.
AgentDesk _desk({String buyer = 'Kaveri Boutique', bool needsYou = true, String stage = 'OWNER_DECISION'}) {
  var n = 0;
  Map<String, dynamic> step(String agent, String action, {bool ai = false}) => {'id': 's${n++}', 'agent': agent, 'action': action, 'ai': ai, 'at': '2026-12-12T08:00:0${n}Z'};
  return AgentDesk.fromJson({
    'live': 1,
    'needsYou': needsYou ? 1 : 0,
    'agents': _agents(busy: 'SALES'),
    'focus': {
      'order': 'SUT-1320', 'buyer': buyer, 'qty': 400, 'product': 'Cotton saree', 'productHi': 'सूती साड़ी',
      'status': 'WAITING', 'stage': stage, 'at': needsYou ? 2 : 1, 'ended': null, 'needsYou': needsYou,
      'steps': [
        step('ORCHESTRATOR', 'new WhatsApp'),
        step('SALES', 'read WhatsApp', ai: true),
        step('PRODUCTION', 'asked cluster'),
        step('FINANCE', 'priced options'),
        step('SALES', 'read reply', ai: true),
        step('SALES', 'deal agreed'),
      ],
    },
  });
}

void main() {
  group("today's tasks", () {
    test('nothing pending means an empty list (the card says all clear)', () {
      expect(todayTasks(_home(), helper: false), isEmpty);
    });

    test('buyers waiting and stock running out come first, money after', () {
      final kinds = todayTasks(_home(toReceive: 9000, newRequests: 2, rawLow: 1, overdue: 500, wageDue: 1500, gstIssues: 1, toPay: 300), helper: false).map((t) => t.kind).toList();
      expect(kinds, [TaskKind.orders, TaskKind.lowStock, TaskKind.wagesOverdue, TaskKind.gst, TaskKind.receive, TaskKind.wagesDue, TaskKind.pay]);
    });

    test('a helper sees goods and orders only, never money', () {
      final tasks = todayTasks(_home(newRequests: 1, rawLow: 2, toReceive: 9000, overdue: 500), helper: true);
      expect(tasks.map((t) => t.kind), [TaskKind.orders, TaskKind.lowStock]);
    });

    test('a trader is not asked to reorder raw material', () {
      expect(todayTasks(_home(rawLow: 2, trader: true), helper: false), isEmpty);
    });

    test('low stock opens the ready purchase order; a helper gets the goods thread instead', () {
      final owner = todayTasks(_home(rawLow: 1), helper: false).single;
      expect((owner.route, owner.tab), ('/purchase-plan', false));
      final helper = todayTasks(_home(rawLow: 1), helper: true).single;
      expect((helper.route, helper.tab, helper.station), ('/inventory', true, 1));
    });

    test('an advance asked and not paid yet is a task that opens its order', () {
      final asked = _agentOrder(advance: {'amount': 532350, 'status': 'REQUESTED'});
      final claimed = _agentOrder(code: 'SUT-1230', advance: {'amount': 1000, 'status': 'CLAIMED'});
      final tasks = todayTasks(_home(), helper: false, orders: [asked, claimed, _agentOrder(code: 'SUT-1231')]);
      expect(tasks.single.kind, TaskKind.advance);
      expect(tasks.single.route, '/order/SUT-1227');
      expect(tasks.single.title.en, contains('Saanjh Studio'));
      expect(todayTasks(_home(), helper: true, orders: [asked]), isEmpty); // money stays with the owner
    });

    test('price alerts become tasks; order and stock alerts are not repeated', () {
      final alert = {'id': 'a1', 'kind': 'PRICE', 'title': 'Zari up 6%', 'titleHi': 'ज़री 6% महँगी', 'body': '', 'bodyHi': '', 'route': '/prices', 'createdAt': '2026-12-01T00:00:00Z'};
      final order = {...alert, 'id': 'a2', 'kind': 'ORDER', 'route': '/order/SUT-1'};
      final tasks = todayTasks(_home(alerts: [alert, order]), helper: false);
      expect(tasks.single.alertId, 'a1');
      expect(tasks.single.route, '/prices');
    });
  });

  group('feature catalog', () {
    test('ids are unique and every feature has three steps in both languages', () {
      final ids = FeatureCatalog.all.map((f) => f.id).toList();
      expect(ids.toSet().length, ids.length);
      for (final f in FeatureCatalog.all) {
        expect(f.steps, hasLength(3), reason: f.id);
        for (final t in [f.title, f.what, ...f.steps]) {
          expect(t.hi.trim(), isNotEmpty, reason: f.id);
          expect(t.en.trim(), isNotEmpty, reason: f.id);
        }
      }
      for (final id in FeatureCatalog.starter) {
        expect(FeatureCatalog.byId(id), isNotNull, reason: id);
      }
    });

    test('every feature opens a route the app really has', () {
      final router = File('lib/app/router.dart').readAsStringSync();
      for (final f in FeatureCatalog.all) {
        expect(router.contains("path: '${f.route}'"), isTrue, reason: '${f.id} → ${f.route}');
      }
    });

    test('a helper only sees what helper mode allows', () {
      final offered = FeatureCatalog.offered(const FeatureAudience(helper: true)).map((f) => f.id);
      expect(offered, containsAll(['voice', 'goods']));
      expect(offered, isNot(contains('khata')));
      expect(offered, isNot(contains('gst')));
    });

    test('unregistered businesses get no 2B check; traders get no days-off calendar; cluster members are not asked to join', () {
      expect(FeatureCatalog.offered(const FeatureAudience(gstRegistered: false)).map((f) => f.id), isNot(contains('2b')));
      expect(FeatureCatalog.offered(const FeatureAudience(trader: true)).map((f) => f.id), isNot(contains('capacity')));
      expect(FeatureCatalog.offered(const FeatureAudience(inCluster: true)).map((f) => f.id), isNot(contains('clusters')));
    });

    test('search understands everyday words in Hindi and English', () {
      List<String> find(String q) => FeatureCatalog.offered(const FeatureAudience(), query: q).map((f) => f.id).toList();
      expect(find('udhaar'), contains('khata'));
      expect(find('मज़दूरी'), contains('team'));
      expect(find('salary'), contains('team'));
      expect(find('photo bill'), contains('bill'));
      expect(find('zzzz'), isEmpty);
    });
  });

  group('guide progress', () {
    test('the tour is shown once and tried features are remembered on the phone', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(overrides: [sharedPrefsProvider.overrideWithValue(prefs)]);
      addTearDown(c.dispose);
      expect(c.read(guideProvider).tourSeen, isFalse);
      await c.read(guideProvider.notifier).finishTour();
      await c.read(guideProvider.notifier).markTried('khata');
      await c.read(guideProvider.notifier).markTried('khata');

      final again = ProviderContainer(overrides: [sharedPrefsProvider.overrideWithValue(prefs)]);
      addTearDown(again.dispose);
      expect(again.read(guideProvider).tourSeen, isTrue);
      expect(again.read(guideProvider).tried, {'khata'});
    });
  });

  testWidgets('"All" lists every feature, searches, and "?" opens its three steps', (tester) async {
    SharedPreferences.setMockInitialValues({'sutra.lang': 'en'});
    final prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(420, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs), featureAudienceProvider.overrideWithValue(const FeatureAudience())],
      child: const MaterialApp(home: FeaturesScreen()),
    ));
    await tester.pump();
    expect(find.text('Speak to record'), findsWidgets); // on its shelf, and in the five to learn first
    expect(find.text('Khata: who owes what'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'udhaar');
    await tester.pump();
    expect(find.text('Khata: who owes what'), findsOneWidget);
    expect(find.text('Speak to record'), findsNothing);

    await tester.tap(find.byIcon(Icons.help_outline_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Try it now'), findsOneWidget);
    expect(find.textContaining('Settle'), findsWidgets);
  });

  testWidgets('home opens with the AI team at work in Hindi: agents, the order, its journey, its steps, then today', (tester) async {
    SharedPreferences.setMockInitialValues({'sutra.guide.tourSeen': true});
    final prefs = await SharedPreferences.getInstance();
    final talkBack = tester.ensureSemantics();
    await tester.binding.setSurfaceSize(const Size(360, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final home = _home(newRequests: 2, rawLow: 1, toReceive: 125000, toPay: 18400, wageDue: 4200, overdue: 900, gstIssues: 1);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        featureAudienceProvider.overrideWithValue(const FeatureAudience()),
        homeProvider.overrideWith((ref) async => home),
        homeOrdersProvider.overrideWith((ref) async => [_agentOrder()]),
        agentDeskProvider.overrideWith((ref) async => _desk()),
      ],
      child: const MaterialApp(home: HomeScreen()),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text('Sutra की AI टीम'), findsOneWidget);
    expect(find.text('1 चालू'), findsOneWidget);
    for (final agent in ['संचालक', 'बिक्री', 'उत्पादन', 'स्टोर', 'हिसाब']) {
      expect(find.text(agent), findsOneWidget, reason: agent);
    }
    // the order, where it is on its journey, and what the agents did, each marked AI or rules
    expect(find.text('Kaveri Boutique · 400 सूती साड़ी'), findsOneWidget);
    expect(find.text('आपकी हाँ'), findsOneWidget);
    expect(find.textContaining('सौदा पक्का'), findsOneWidget);
    expect(find.textContaining('क्लस्टर से ख़ाली मशीनें पूछीं'), findsOneWidget);
    expect(find.text('AI'), findsWidgets);
    expect(find.text('नियम'), findsWidgets);
    expect(find.textContaining('नया WhatsApp आया'), findsNothing); // only the latest four steps
    expect(find.text('सौदा तैयार · देखें और हाँ करें'), findsOneWidget); // the one thing the owner must do
    expect(find.text('1 में आपकी हाँ चाहिए'), findsOneWidget);
    // then today, then one row of everyday buttons
    expect(find.text('आज के काम'), findsOneWidget);
    expect(find.text('जवाब दें'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Sutra की AI टीम')).dy, lessThan(tester.getTopLeft(find.text('आज के काम')).dy));
    expect(tester.getTopLeft(find.text('आज के काम')).dy, lessThan(tester.getTopLeft(find.text('बोलिए')).dy));
    expect(find.text('बिल फ़ोटो'), findsOneWidget);
    expect(find.text('सब काम'), findsOneWidget);
    // short labels on screen; TalkBack reads the whole instruction, and its double-tap reaches the button
    for (final label in ['बोलकर लिखें', 'बिल की फ़ोटो लें', 'सब काम देखें']) {
      expect(tester.getSemantics(find.bySemanticsLabel(label).first), isSemantics(hasTapAction: true), reason: label);
    }
    // the other features keep their own sections in "All", off home
    expect(find.text('पहले ये 5 काम सीखें'), findsNothing);
    expect(find.text('मेरा कारोबार'), findsNothing);
    talkBack.dispose();
  });

  for (final (name, prefs) in [
    ('English', {'sutra.lang': 'en'}),
    ('helper mode', {'sutra.helper.on': true}),
  ]) {
    testWidgets('home also fits in $name, with the AI team, today and the speak button', (tester) async {
      SharedPreferences.setMockInitialValues({'sutra.guide.tourSeen': true, ...prefs});
      final store = await SharedPreferences.getInstance();
      final english = prefs.containsKey('sutra.lang');
      final helper = prefs.containsKey('sutra.helper.on');
      await tester.binding.setSurfaceSize(const Size(360, 2000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final home = _home(newRequests: 12, rawLow: 3, toReceive: 12345678, toPay: 1840000, wageDue: 42000, overdue: 9000, gstIssues: 4);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(store),
          featureAudienceProvider.overrideWithValue(FeatureAudience(helper: helper)),
          homeProvider.overrideWith((ref) async => home),
          homeOrdersProvider.overrideWith((ref) async => [_agentOrder()]),
          agentDeskProvider.overrideWith((ref) async => _desk(buyer: 'Saanjh Studio and Sons Weaving Company', needsYou: false, stage: 'NEGOTIATION')),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.text(english ? 'Sutra’s AI team' : 'Sutra की AI टीम'), findsOneWidget);
      expect(find.textContaining('Saanjh Studio and Sons Weaving Company'), findsOneWidget);
      expect(find.text(english ? '1 live' : '1 चालू'), findsOneWidget);
      expect(find.text(english ? 'Waiting for the buyer' : 'ख़रीदार के जवाब का इंतज़ार'), findsOneWidget);
      expect(find.text(english ? 'Today' : 'आज के काम'), findsOneWidget);
      expect(find.text(english ? 'Answer' : 'जवाब दें'), findsOneWidget);
      expect(find.text(english ? 'Speak' : 'बोलिए'), findsOneWidget);
      // a bill photo spends money: the owner gets it, a helper does not
      expect(find.text(english ? 'Bill photo' : 'बिल फ़ोटो'), helper ? findsNothing : findsOneWidget);
      if (helper) {
        expect(find.text('मँगवाएँ'), findsOneWidget); // goods and orders only...
        expect(find.text('दें'), findsNothing); // ...never wages or money
      }
    });
  }

  testWidgets('before any WhatsApp order the team says it is ready, and an empty today says all clear', (tester) async {
    SharedPreferences.setMockInitialValues({'sutra.guide.tourSeen': true, 'sutra.lang': 'en'});
    final store = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(360, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(store),
        featureAudienceProvider.overrideWithValue(const FeatureAudience()),
        homeProvider.overrideWith((ref) async => _home()),
        homeOrdersProvider.overrideWith((ref) async => <Order>[]),
        agentDeskProvider.overrideWith((ref) async => AgentDesk.fromJson({'live': 0, 'needsYou': 0, 'agents': _agents(), 'focus': null})),
      ],
      child: const MaterialApp(home: HomeScreen()),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text('The team starts the moment a WhatsApp order comes in'), findsOneWidget);
    expect(find.textContaining('live'), findsNothing);
    expect(find.text('All clear'), findsOneWidget);
  });

  testWidgets('"All" starts with the five things to learn first', (tester) async {
    SharedPreferences.setMockInitialValues({'sutra.lang': 'en'});
    final prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(420, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs), featureAudienceProvider.overrideWithValue(const FeatureAudience())],
      child: const MaterialApp(home: FeaturesScreen()),
    ));
    await tester.pump();
    expect(find.text('Learn these 5 first'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Learn these 5 first')).dy, lessThan(tester.getTopLeft(find.byType(TextField)).dy));
    await tester.enterText(find.byType(TextField), 'udhaar');
    await tester.pump();
    expect(find.text('Learn these 5 first'), findsNothing); // searching hides it
  });

  group('AI team', () {
    test('reads the desk, and skips an agent the app does not know yet', () {
      final d = AgentDesk.fromJson({
        'live': 1, 'needsYou': 0,
        'agents': [..._agents(busy: 'SALES'), {'agent': 'LOGISTICS', 'busy': true, 'lastAction': null, 'at': null}],
        'focus': null,
      });
      expect(d.agents.map((a) => a.role), AgentRole.values);
      expect(d.anyBusy, isTrue);
      expect(d.agents.firstWhere((a) => a.busy).role, AgentRole.sales);
    });

    test('every step the agents write has words for the owner, in both languages', () {
      // the journal's step names (backend/src/agents): keep in step when an agent learns a new one
      const actions = [
        'new WhatsApp', 'read WhatsApp', 'opened order', 'could not open order', 'planned production', 'asked cluster',
        'checked materials', 'checked price', 'priced options', 'offered deal', 'read reply', 'countered', 'deal agreed',
        'walked away', 'asked owner', 'whatsapp → buyer', 'shared work', 'purchase order sent', 'asked advance', 'no advance',
        'advance claimed', 'refused UTR', 'reminded advance', 'production on', 'floor update', 'ready to ship', 'invoiced',
        'e-way bill', 'payment claimed', 'delivered', 'books closed', 'order closed', 'closed', 'failed',
      ];
      for (final a in actions) {
        expect(AgentText.step(a, const EnglishStrings()), isNot(a), reason: a);
        expect(AgentText.step(a, const HindiStrings()), isNot(a), reason: a);
      }
      expect(AgentText.step('a brand new step', const EnglishStrings()), 'a brand new step'); // shown as written, never hidden
    });

    testWidgets('new steps are written in one at a time', (tester) async {
      DeskStep step(String id, String action) => DeskStep(id: id, role: AgentRole.sales, action: action, ai: false, at: DateTime(2026, 12, 12));
      Widget feed(List<DeskStep> steps) => MaterialApp(home: Scaffold(body: StepFeed(order: 'SUT-1', steps: steps, strings: const EnglishStrings())));
      await tester.pumpWidget(feed([step('1', 'read WhatsApp')]));
      expect(find.textContaining('Read the order'), findsOneWidget); // there when the card opened: shown at once

      await tester.pumpWidget(feed([step('1', 'read WhatsApp'), step('2', 'offered deal'), step('3', 'deal agreed')]));
      await tester.pump();
      expect(find.textContaining('Sent offers to the buyer'), findsOneWidget);
      expect(find.textContaining('Deal agreed'), findsNothing); // the next one waits its turn
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('Deal agreed'), findsOneWidget);
    });
  });
}
