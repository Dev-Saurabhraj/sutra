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

/// "My business" at a glance: a two-column grid of tiles, a picture, one big number and a short label each,
/// each opening its screen.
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
        onTap: () => context.go('/inventory'),
      ),
      _Tile(
        icon: Icons.shopping_bag_outlined,
        color: k.newRequests > 0 ? SutraColors.sindoor : SutraColors.neel,
        label: s.tr(HomeText.orders),
        value: Text('${k.newRequests}', style: SutraType.figure(24, color: k.newRequests > 0 ? SutraColors.sindoor : SutraColors.ink)),
        onTap: () => context.push('/orders'),
      ),
      if (!helper)
        _Tile(
          icon: Icons.groups_2_outlined,
          color: l.overdue > 0 ? SutraColors.kumkum : SutraColors.neel,
          label: s.tr(l.workers > 0 ? HomeText.team : HomeText.addTeam),
          value: Text(l.workers > 0 ? '${l.presentToday}/${l.workers}' : '—', style: SutraType.figure(24)),
          onTap: () => context.go('/labour'),
        ),
      if (!helper && home.gst.registered)
        _Tile(
          icon: Icons.receipt_long_outlined,
          color: home.gst.issues > 0 ? SutraColors.kumkum : SutraColors.sindoorDeep,
          label: s.tr(HomeText.gstDue),
          value: AmountText(home.gst.due, size: 22, incoming: false),
          onTap: () => context.push('/gst'),
        ),
      if (!helper && home.profit != null)
        _Tile(
          icon: Icons.savings_outlined,
          color: home.profit!.profit < 0 ? SutraColors.kumkum : SutraColors.neel,
          label: s.tr(home.profit!.profit < 0 ? HomeText.monthLoss : HomeText.monthProfit),
          value: Text(Fmt.inr(home.profit!.profit.abs()), style: SutraType.figure(22, color: home.profit!.profit < 0 ? SutraColors.kumkum : SutraColors.neel)),
          onTap: () => context.push('/profit'),
        ),
      if (!helper && home.profit == null)
        _Tile(
          icon: Icons.trending_up_rounded,
          color: SutraColors.neel,
          label: s.kpiSales30,
          value: AmountText(k.sales30d, size: 22, incoming: true),
          onTap: () => context.push('/gst'),
        ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 10.0;
        final half = (box.maxWidth - gap) / 2;
        final halves = tiles.where((t) => t is! _MoneyTile).length;
        final lastHalf = tiles.lastWhere((t) => t is! _MoneyTile, orElse: () => const SizedBox.shrink());
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          // an odd tile out would leave half a row empty: the last half tile then takes the whole row
          children: [
            for (final t in tiles)
              SizedBox(width: t is _MoneyTile || (t == lastHalf && halves.isOdd) ? box.maxWidth : half, child: t),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.color, required this.label, required this.value, required this.onTap});
  final IconData icon;
  final Color color;
  final String label;
  final Widget value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: SutraColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(SutraRadius.md), side: BorderSide(color: SutraColors.rule)),
      clipBehavior: Clip.antiAlias,
      // one button for TalkBack: "Ready goods, 5"
      child: MergeSemantics(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                Icon(icon, size: 26, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: value),
                      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall?.copyWith(color: SutraColors.ink)),
                    ],
                  ),
                ),
              ],
            ),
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
      child: MergeSemantics(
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
