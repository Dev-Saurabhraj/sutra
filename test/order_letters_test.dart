import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra/core/l10n/app_strings.dart';
import 'package:sutra/features/orders/domain/order_models.dart';
import 'package:sutra/features/orders/presentation/order_letters.dart';

Map<String, dynamic> _msg(String sender) => {
      'id': 'm-$sender',
      'sender': sender,
      'text': 'Proforma ready',
      'textHi': '🤖 Sutra ने तैयार किया: प्रोफ़ॉर्मा',
      'textEn': '🤖 Sutra prepared: proforma',
      'translated': false,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };

Widget _letters(List<OrderMessage> messages, AppLang lang) => MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: OrderLetters(messages: messages, strings: AppStrings.of(lang)))),
    );

void main() {
  test('sender SUTRA is neither the buyer nor you', () {
    final sutra = OrderMessage.fromJson(_msg('SUTRA'));
    expect(sutra.fromSutra, isTrue);
    expect(sutra.fromBuyer, isFalse);
    expect(OrderMessage.fromJson(_msg('PRODUCER')).fromSutra, isFalse);
    expect(OrderMessage.fromJson(_msg('BUYER')).fromBuyer, isTrue);
  });

  testWidgets("Sutra's note is shown in your language and signed Sutra, not You", (tester) async {
    await tester.pumpWidget(_letters([OrderMessage.fromJson(_msg('SUTRA'))], AppLang.hi));
    expect(find.text('🤖 Sutra ने तैयार किया: प्रोफ़ॉर्मा'), findsOneWidget);
    expect(find.textContaining('Sutra (अपने आप)'), findsOneWidget);
    expect(find.textContaining('आप ·'), findsNothing);

    await tester.pumpWidget(_letters([OrderMessage.fromJson(_msg('SUTRA'))], AppLang.en));
    expect(find.text('🤖 Sutra prepared: proforma'), findsOneWidget);
    expect(find.textContaining('Sutra (automatic)'), findsOneWidget);
  });
}
