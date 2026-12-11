import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/format/formatters.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../../design/widgets/async_view.dart';
import '../../../design/widgets/bits.dart';
import '../../../design/widgets/ledger_card.dart';
import '../../../design/widgets/stamp.dart';
import '../../guide/presentation/guide_sheet.dart';
import '../../home/data/home_repository.dart';
import '../data/profit_repository.dart';
import '../domain/profit_models.dart';
import 'expense_sheet.dart';
import 'profit_text.dart';

/// K3 "How much did I make?": the month's profit as one big number, where every ₹100 of sales went,
/// and the running costs that went into it.
class ProfitScreen extends ConsumerWidget {
  const ProfitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s.tr(ProfitText.title)), actions: const [HelpButton('profit')]),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: SutraColors.sindoor,
        foregroundColor: Colors.white,
        onPressed: () => showExpenseSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(s.tr(ProfitText.addExpense)),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: SutraSpace.maxWidth),
            child: RefreshIndicator(
              color: SutraColors.sindoor,
              onRefresh: () {
                ref.invalidate(expensesProvider);
                return ref.refresh(profitProvider.future);
              },
              child: AsyncView<ProfitReport>(
                value: ref.watch(profitProvider),
                strings: s,
                onRetry: () => ref.invalidate(profitProvider),
                data: (p) => ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  children: [
                    _MonthPicker(report: p),
                    const SizedBox(height: 12),
                    _Headline(report: p, strings: s),
                    const SizedBox(height: 12),
                    _Breakdown(report: p, strings: s),
                    if (!p.traderBasis && p.materialsBought > p.materials) ...[const SizedBox(height: 10), _BoughtNote(report: p, strings: s)],
                    SectionHeader(s.tr(ProfitText.expenses)),
                    _ExpenseList(strings: s),
                    const SizedBox(height: 14),
                    Text(s.tr(ProfitText.howCounted), style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthPicker extends ConsumerWidget {
  const _MonthPicker({required this.report});
  final ProfitReport report;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: report.months.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final m = report.months[i];
            return ChoiceChip(
              label: Text(m.label),
              selected: m.key == report.month.key,
              onSelected: (_) => ref.read(profitMonthProvider.notifier).state = m.key,
            );
          },
        ),
      );
}

/// The one number: profit (or loss), its share of sales, and the change from last month.
class _Headline extends StatelessWidget {
  const _Headline({required this.report, required this.strings});
  final ProfitReport report;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final p = report;
    final color = p.isLoss ? SutraColors.kumkum : SutraColors.neel;
    final change = p.profitChange;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: const BorderRadius.all(SutraRadius.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('${s.tr(p.isLoss ? ProfitText.loss : ProfitText.profit)} · ${p.month.label}${p.inProgress ? ' (${s.tr(ProfitText.soFar)})' : ''}', style: Theme.of(context).textTheme.titleSmall)),
              if (p.marginPct != null) Stamp('${p.marginPct!.toStringAsFixed(0)}%', tone: p.isLoss ? Tone.critical : Tone.ok),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(Fmt.inr(p.profit.abs()), style: SutraType.figure(40, color: color))),
          if (change != null)
            Text(
              '${change >= 0 ? '▲' : '▼'} ${change.abs().toStringAsFixed(0)}% ${s.tr(ProfitText.vsLast)} (${p.previousLabel}: ${Fmt.inr(p.previousProfit)})',
              style: TextStyle(color: change >= 0 ? SutraColors.neel : SutraColors.kumkum, fontWeight: FontWeight.w700, fontSize: 13),
            ),
        ],
      ),
    );
  }
}

/// Sales at the top, each cost taken away, what is left at the bottom: a ledger page, not a chart.
class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.report, required this.strings});
  final ProfitReport report;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final p = report;
    String share(double v) => p.sales > 0 ? '${(v / p.sales * 100).round()} ${s.tr(ProfitText.ofEvery100)}' : '';
    Widget minus(double v) => Text('− ${Fmt.inr(v)}', style: SutraType.figure(16, color: SutraColors.sindoor));
    return LedgerCard(
      child: Column(
        children: [
          LedgerLine(label: s.tr(ProfitText.sales), value: AmountText(p.sales, size: 17, incoming: true)),
          LedgerLine(label: s.tr(p.traderBasis ? ProfitText.materialTrader : ProfitText.material), sub: share(p.materials), value: minus(p.materials)),
          LedgerLine(label: s.tr(ProfitText.wages), sub: share(p.wages), value: minus(p.wages)),
          LedgerLine(label: s.tr(ProfitText.costs), sub: share(p.expensesTotal), value: minus(p.expensesTotal)),
          LedgerLine(
            last: true,
            label: s.tr(ProfitText.keep),
            sub: share(p.profit),
            value: Text(Fmt.inr(p.profit), style: SutraType.figure(18, color: p.isLoss ? SutraColors.kumkum : SutraColors.neel)),
          ),
        ],
      ),
    );
  }
}

class _BoughtNote extends StatelessWidget {
  const _BoughtNote({required this.report, required this.strings});
  final ProfitReport report;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(color: SutraColors.haldiWash, borderRadius: BorderRadius.all(SutraRadius.sm)),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: SutraColors.haldiDeep, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${strings.tr(ProfitText.bought)}: ${Fmt.inr(report.materialsBought)}. ${strings.tr(ProfitText.boughtNote)}',
                style: const TextStyle(color: SutraColors.haldiDeep, fontSize: 13, height: 1.4),
              ),
            ),
          ],
        ),
      );
}

class _ExpenseList extends ConsumerWidget {
  const _ExpenseList({required this.strings});
  final AppStrings strings;

  Future<void> _remove(BuildContext context, WidgetRef ref, Expense e) async {
    final s = strings;
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(profitRepositoryProvider);
    await repo.removeExpense(e.id);
    void refresh() => ref
      ..invalidate(profitProvider)
      ..invalidate(expensesProvider)
      ..invalidate(homeProvider);
    refresh();
    // undo, not a confirm dialog (RULES B8)
    messenger.showSnackBar(SnackBar(
      content: Text(s.tr(ProfitText.removed)),
      action: SnackBarAction(
        label: s.tr(ProfitText.undo),
        onPressed: () async {
          await repo.addExpense(head: e.head, amount: e.amount, note: e.note, paidOn: e.paidOn);
          refresh();
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = strings;
    return AsyncView<List<Expense>>(
      value: ref.watch(expensesProvider),
      strings: s,
      onRetry: () => ref.invalidate(expensesProvider),
      data: (list) => list.isEmpty
          ? Text(s.tr(ProfitText.noExpenses), style: Theme.of(context).textTheme.bodyMedium)
          : LedgerCard(
              child: Column(
                children: [
                  for (final (i, e) in list.indexed)
                    Dismissible(
                      key: ValueKey(e.id),
                      direction: DismissDirection.endToStart,
                      background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), color: SutraColors.sindoorWash, child: const Icon(Icons.delete_outline_rounded, color: SutraColors.kumkum)),
                      onDismissed: (_) => _remove(context, ref, e),
                      child: LedgerLine(
                        last: i == list.length - 1,
                        label: s.tr(e.head.name),
                        sub: [Fmt.shortDate(e.paidOn, hindi: s.isHindi), if (e.byVoice) s.tr(ProfitText.byVoice), if (e.note != null && !e.byVoice) e.note!].join(' · '),
                        value: Text(Fmt.inr(e.amount), style: SutraType.figure(16, color: SutraColors.sindoor)),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
