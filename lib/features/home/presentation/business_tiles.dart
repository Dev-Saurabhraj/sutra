import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design/art/balance_scale.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../../design/widgets/bits.dart';
import '../domain/home_models.dart';
import 'home_text.dart';

/// "My business" at a glance: a two-column grid of tiles, one number each, each opening its screen.
/// Replaces the stack of different-looking cards the old home had.
class BusinessTiles extends StatelessWidget {
  const BusinessTiles({super.key, required this.home, required this.strings, required this.helper});
  final HomeSummary home;
  final AppStrings strings;
  final bool helper;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final k = home.kpis;
    final l = home.labour;
    final tiles = <Widget>[
      if (!helper) _MoneyTile(home: home, strings: s),
      _Tile(
        icon: Icons.inventory_2_outlined,
        color: home.flow.rawLow > 0 && !home.flow.isTrader ? SutraColors.kumkum : SutraColors.neel,
        label: s.tr(HomeText.goods),
        value: Text('${home.flow.readyUnits}', style: SutraType.figure(24)),
        sub: home.flow.rawLow > 0 && !home.flow.isTrader ? '${home.flow.rawLow} ${s.tr(HomeText.rawLow)}' : s.tr(HomeText.stockOk),
        onTap: () => context.go('/inventory'),
      ),
      _Tile(
        icon: Icons.shopping_bag_outlined,
        color: k.newRequests > 0 ? SutraColors.sindoor : SutraColors.neel,
        label: s.tr(HomeText.orders),
        value: Text('${k.newRequests}', style: SutraType.figure(24, color: k.newRequests > 0 ? SutraColors.sindoor : SutraColors.ink)),
        sub: '${k.openOrders} ${s.tr(HomeText.running)}',
        onTap: () => context.push('/orders'),
      ),
      if (!helper)
        _Tile(
          icon: Icons.groups_2_outlined,
          color: l.overdue > 0 ? SutraColors.kumkum : SutraColors.neel,
          label: s.tr(l.workers > 0 ? HomeText.team : HomeText.wagesDue),
          value: Text(l.workers > 0 ? '${l.presentToday}/${l.workers}' : '—', style: SutraType.figure(24)),
          sub: l.workers > 0 ? '${s.tr(HomeText.wagesDue)} ${Fmt.inr(l.wageDue)}' : s.tr(HomeText.addTeam),
          onTap: () => context.go('/labour'),
        ),
      if (!helper && home.gst.registered)
        _Tile(
          icon: Icons.receipt_long_outlined,
          color: home.gst.issues > 0 ? SutraColors.kumkum : SutraColors.sindoorDeep,
          label: s.tr(HomeText.gstDue),
          value: AmountText(home.gst.due, size: 22, incoming: false),
          sub: home.gst.period,
          onTap: () => context.push('/gst'),
        ),
      if (!helper && home.profit != null)
        _Tile(
          icon: Icons.savings_outlined,
          color: home.profit!.profit < 0 ? SutraColors.kumkum : SutraColors.neel,
          label: s.tr(home.profit!.profit < 0 ? HomeText.monthLoss : HomeText.monthProfit),
          value: Text(Fmt.inr(home.profit!.profit.abs()), style: SutraType.figure(22, color: home.profit!.profit < 0 ? SutraColors.kumkum : SutraColors.neel)),
          sub: home.profit!.marginPct == null ? home.profit!.month : '${home.profit!.marginPct!.round()}% · ${home.profit!.month}',
          onTap: () => context.push('/profit'),
        ),
      if (!helper && home.profit == null)
        _Tile(
          icon: Icons.trending_up_rounded,
          color: SutraColors.neel,
          label: s.kpiSales30,
          value: AmountText(k.sales30d, size: 22, incoming: true),
          sub: s.invoicesCount(k.invoices30d),
          onTap: () => context.push('/gst'),
        ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 10.0;
        final half = (box.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [for (final t in tiles) SizedBox(width: t is _MoneyTile ? box.maxWidth : half, child: t)],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.color, required this.label, required this.value, required this.sub, required this.onTap});
  final IconData icon;
  final Color color;
  final String label;
  final Widget value;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: SutraColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(SutraRadius.md), side: BorderSide(color: SutraColors.rule)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: color),
                  const SizedBox(width: 6),
                  Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.labelMedium)),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: value),
              Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// Money on a tarazu: to receive on one pan, to pay on the other. Full width, the most-asked number.
class _MoneyTile extends StatelessWidget {
  const _MoneyTile({required this.home, required this.strings});
  final HomeSummary home;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final k = home.kpis;
    return Material(
      color: SutraColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(SutraRadius.md), side: BorderSide(color: SutraColors.rule)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/khata'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
          child: Row(
            children: [
              BalanceScale(receive: k.toReceive, pay: k.toPay, size: const Size(96, 68)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    _Line(label: strings.tr(HomeText.money), child: AmountText(k.toReceive, size: 20, incoming: true)),
                    const SizedBox(height: 4),
                    _Line(label: strings.tr(HomeText.toPay), child: AmountText(k.toPay, size: 20, incoming: false)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(width: 8),
          // crores still fit: the figure shrinks before it ever pushes off the card
          Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: child)),
        ],
      );
}
