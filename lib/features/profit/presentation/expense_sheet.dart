import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/form_bits.dart';
import '../../../design/widgets/sheet_form.dart';
import '../../home/data/home_repository.dart';
import '../data/profit_repository.dart';
import '../domain/profit_models.dart';
import 'profit_text.dart';

/// "Add a cost": pick the head (big tiles), type the amount, done. Works offline (the entry waits on the phone).
Future<void> showExpenseSheet(BuildContext context) => showSutraSheet<void>(context, const _ExpenseSheet());

class _ExpenseSheet extends ConsumerStatefulWidget {
  const _ExpenseSheet();

  @override
  ConsumerState<_ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends ConsumerState<_ExpenseSheet> {
  ExpenseHead? _head;
  double? _amount;
  String _note = '';
  bool _yesterday = false;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final text = Theme.of(context).textTheme;
    return SheetForm(
      title: s.tr(ProfitText.addExpense),
      subtitle: s.tr(ProfitText.voiceTip),
      saveLabel: s.tr(ProfitText.save),
      canSave: _head != null && (_amount ?? 0) > 0,
      onSave: () async {
        final now = DateTime.now();
        await ref.read(profitRepositoryProvider).addExpense(
              head: _head!,
              amount: _amount!,
              note: _note,
              paidOn: _yesterday ? DateTime(now.year, now.month, now.day - 1) : null,
            );
        ref
          ..invalidate(profitProvider)
          ..invalidate(expensesProvider)
          ..invalidate(homeProvider);
        return s.tr(ProfitText.saved);
      },
      children: [
        Text(s.tr(ProfitText.what), style: text.titleSmall),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, box) {
            final w = (box.maxWidth - 24) / 4;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final h in ExpenseHead.values)
                  SizedBox(width: w, child: _HeadTile(head: h, label: s.tr(h.name), selected: _head == h, onTap: () => setState(() => _head = h))),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        NumberField(label: s.tr(ProfitText.amount), initial: null, prefix: '₹ ', onChanged: (v) => setState(() => _amount = v)),
        const SizedBox(height: 12),
        SegmentedButton<bool>(
          segments: [ButtonSegment(value: false, label: Text(s.tr(ProfitText.today))), ButtonSegment(value: true, label: Text(s.tr(ProfitText.yesterday)))],
          selected: {_yesterday},
          showSelectedIcon: false,
          onSelectionChanged: (v) => setState(() => _yesterday = v.first),
        ),
        const SizedBox(height: 12),
        TextField(decoration: InputDecoration(labelText: s.tr(ProfitText.note)), maxLength: 120, onChanged: (v) => _note = v),
      ],
    );
  }
}

class _HeadTile extends StatelessWidget {
  const _HeadTile({required this.head, required this.label, required this.selected, required this.onTap});
  final ExpenseHead head;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? SutraColors.sindoorWash : SutraColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(SutraRadius.sm),
            side: BorderSide(color: selected ? SutraColors.sindoor : SutraColors.rule, width: selected ? 2 : 1),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
              child: Column(
                children: [
                  Icon(head.icon, color: selected ? SutraColors.sindoor : SutraColors.inkSoft),
                  const SizedBox(height: 4),
                  Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ),
      );
}
