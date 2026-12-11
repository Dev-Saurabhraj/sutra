import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/format/formatters.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../../design/widgets/async_view.dart';
import '../../../design/widgets/form_bits.dart';
import '../../guide/presentation/guide_controller.dart';
import '../../inventory/data/inventory_repository.dart';
import '../../inventory/domain/inventory_models.dart';
import '../../inventory/presentation/inventory_sheets.dart';
import '../../profit/presentation/expense_sheet.dart';
import 'home_text.dart';

/// The everyday entries, one tap from home: sold, made, stock in, cost (traders: sold, cost, khata, roll call).
/// Each opens the same sheet the Goods screen uses, so there is one way to do a thing, reachable from two places.
class QuickActions extends ConsumerWidget {
  const QuickActions({super.key, required this.strings, required this.helper, required this.trader});
  final AppStrings strings;
  final bool helper;
  final bool trader;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = strings;
    void tried(String id) => ref.read(guideProvider.notifier).markTried(id);
    // speaking and bill photos are the big buttons above; this is one clean row of the other everyday entries
    final actions = <_Action>[
      _Action(Icons.sell_outlined, HomeText.sold, HomeText.soldSay, SutraColors.haldiDeep, () => _pick(context, tried, _Pick.sold)),
      if (!trader) _Action(Icons.handyman_outlined, HomeText.made, HomeText.madeSay, SutraColors.neelDeep, () => _pick(context, tried, _Pick.made)),
      if (!trader) _Action(Icons.move_to_inbox_outlined, HomeText.stockIn, HomeText.stockInSay, SutraColors.sindoorDeep, () => _pick(context, tried, _Pick.stockIn)),
      if (!helper)
        _Action(Icons.receipt_outlined, HomeText.expense, HomeText.expenseSay, SutraColors.kumkum, () {
          tried('profit');
          showExpenseSheet(context);
        }),
      if (!helper)
        _Action(Icons.menu_book_outlined, HomeText.khata, HomeText.khataSay, SutraColors.sindoorDeep, () {
          tried('khata');
          context.go('/khata');
        }),
      if (!helper)
        _Action(Icons.how_to_reg_outlined, HomeText.rollCall, HomeText.rollCallSay, SutraColors.neel, () {
          tried('team');
          context.go('/labour');
        }),
    ].take(4).toList();
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 10.0;
        // four to a row: two rows hold the whole working day
        final width = (box.maxWidth - gap * 3) / 4;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [for (final a in actions) SizedBox(width: width, child: _QuickButton(action: a, label: s.tr(a.label), say: s.tr(a.say)))],
        );
      },
    );
  }

  void _pick(BuildContext context, void Function(String) tried, _Pick what) {
    tried('goods');
    showSutraSheet<void>(context, _PickSheet(what: what));
  }
}

class _Action {
  const _Action(this.icon, this.label, this.say, this.color, this.onTap);
  final IconData icon;
  final T label;

  /// What TalkBack reads and the long-press tip shows: the one-word label as a whole instruction.
  final T say;
  final Color color;
  final VoidCallback onTap;
}

class _QuickButton extends StatelessWidget {
  const _QuickButton({required this.action, required this.label, required this.say});
  final _Action action;
  final String label;
  final String say;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: say,
        excludeFromSemantics: true,
        child: Semantics(
          button: true,
          label: say,
          onTap: action.onTap, // excludeSemantics hides the InkWell's tap from TalkBack
          excludeSemantics: true,
          child: Material(
            color: SutraColors.card,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(SutraRadius.md), side: BorderSide(color: SutraColors.rule)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: action.onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                child: Column(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: action.color, shape: BoxShape.circle),
                      child: Icon(action.icon, color: Colors.white, size: 26),
                    ),
                    const SizedBox(height: 8),
                    Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

enum _Pick { sold, made, stockIn }

/// "What did you sell?": choose the item, then the usual entry sheet opens for it.
class _PickSheet extends ConsumerWidget {
  const _PickSheet({required this.what});
  final _Pick what;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final title = switch (what) {
      _Pick.sold => HomeText.pickSold,
      _Pick.made => HomeText.pickMade,
      _Pick.stockIn => HomeText.pickStockIn,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title: s.tr(title)),
        AsyncView<FlowSummary>(
          value: ref.watch(flowProvider),
          strings: s,
          onRetry: () => ref.invalidate(flowProvider),
          data: (flow) => _items(context, flow, s),
        ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(s.cancel)),
      ],
    );
  }

  Widget _items(BuildContext context, FlowSummary flow, AppStrings s) {
    // the sheet that follows must open from the page underneath, not from this closing sheet
    final page = Navigator.of(context).context;
    void then(Future<void> Function() open) {
      Navigator.of(context).pop();
      open();
    }

    final rows = what == _Pick.stockIn
        ? [
            for (final m in flow.materials)
              _PickRow(name: s.pick(m.nameHi, m.name), sub: '${Fmt.qty(m.stock)} ${m.unit} ${s.tr(HomeText.inStock)}', onTap: () => then(() => showStockInSheet(page, m))),
          ]
        : [
            for (final p in flow.products)
              _PickRow(
                name: s.pick(p.nameHi, p.name),
                sub: '${p.stock} ${s.tr(HomeText.inStock)}',
                onTap: () => then(() => what == _Pick.sold ? showSellSheet(page, p) : showMakeSheet(page, p)),
              ),
          ];
    if (rows.isEmpty) return Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(s.tr(HomeText.nothingToPick)));
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

class _PickRow extends StatelessWidget {
  const _PickRow({required this.name, required this.sub, required this.onTap});
  final String name;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        minTileHeight: SutraSpace.minTouch + 8,
        title: Text(name, style: SutraType.display(16)),
        subtitle: Text(sub),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      );
}
