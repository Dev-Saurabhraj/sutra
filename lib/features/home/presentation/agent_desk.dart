import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../../design/widgets/stamp.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/domain/order_models.dart';
import '../../orders/presentation/order_text.dart';
import '../../orders/presentation/orders_screen.dart' show stageStamp;
import 'home_text.dart';

/// The open orders on the home page: new requests first, then running ones, newest first.
final homeOrdersProvider = FutureProvider.autoDispose<List<Order>>((ref) async {
  final repo = ref.watch(orderRepositoryProvider);
  final boxes = await Future.wait([repo.inbox(OrderTab.fresh), repo.inbox(OrderTab.active)]);
  final fresh = [...boxes[0].orders]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final active = [...boxes[1].orders]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return [...fresh, ...active];
});

/// "Sutra's AI desk": the order agents at work, on the home page. Each row is one order with the latest thing
/// Sutra (or the buyer) said; a new WhatsApp order shows up here by itself within a few seconds.
class AgentDesk extends ConsumerStatefulWidget {
  const AgentDesk({super.key, required this.strings});
  final AppStrings strings;

  @override
  ConsumerState<AgentDesk> createState() => _AgentDeskState();
}

class _AgentDeskState extends ConsumerState<AgentDesk> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // the agents work in the background: look again every few seconds while home is open
    _tick = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) ref.invalidate(homeOrdersProvider);
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final text = Theme.of(context).textTheme;
    final orders = ref.watch(homeOrdersProvider);
    // keep showing the last list while a refresh is in flight, so the card never flickers
    // only the orders Sutra's agents look after: a marketplace inquiry or a walk-in sale is not theirs
    // live ones (agents still working) first; finished ones after, so the order in play is always on top
    final mine = orders.valueOrNull?.where((o) => o.byAgents);
    final list = mine == null ? null : [...mine.where((o) => o.agentsWorking), ...mine.where((o) => !o.agentsWorking)];
    if (list == null && orders.hasError) return const SizedBox.shrink();
    final waiting = list?.where((o) => o.stage == OrderStage.quoted && o.agentStage != 'NEGOTIATION').length ?? 0;
    final live = list?.where((o) => o.agentsWorking).length ?? 0;
    return Material(
      color: SutraColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(SutraRadius.lg), side: BorderSide(color: SutraColors.rule)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFFFBEDE7), Color(0xFFFFFDF9)], begin: Alignment.centerLeft, end: Alignment.centerRight),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: SutraColors.sindoor, shape: BoxShape.circle),
                  child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.tr(HomeText.deskTitle), style: SutraType.display(17)),
                      Text(s.tr(HomeText.deskSub), maxLines: 2, overflow: TextOverflow.ellipsis, style: text.bodySmall),
                    ],
                  ),
                ),
                if (live > 0) ...[
                  const SizedBox(width: 8),
                  _Count(label: HomeText.deskRunning(live, s.isHindi)),
                ],
              ],
            ),
          ),
          if (list == null)
            const Padding(padding: EdgeInsets.all(18), child: Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4))))
          else if (list.isEmpty)
            Padding(padding: const EdgeInsets.fromLTRB(14, 10, 14, 14), child: Text(s.tr(HomeText.deskEmpty), style: text.bodyMedium?.copyWith(height: 1.4)))
          else ...[
            for (final o in list.take(3)) _DeskRow(order: o, strings: s),
            InkWell(
              onTap: () => context.push('/orders'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 10, 12),
                child: Row(
                  children: [
                    if (waiting > 0) ...[
                      const Icon(Icons.circle, size: 9, color: SutraColors.sindoor),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '$waiting ${s.tr(HomeText.deskNeedsYou)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelMedium?.copyWith(color: SutraColors.sindoorDeep, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ] else
                      const Spacer(),
                    Text(s.tr(HomeText.deskAll), style: text.labelLarge?.copyWith(color: SutraColors.neel, fontWeight: FontWeight.w800)),
                    const Icon(Icons.chevron_right_rounded, color: SutraColors.neel),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: const BoxDecoration(color: SutraColors.neelWash, borderRadius: BorderRadius.all(Radius.circular(20))),
        child: Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: SutraColors.neelDeep, fontWeight: FontWeight.w800)),
      );
}

/// One order: who, how many, the stage, and the last line Sutra (or the buyer) wrote.
class _DeskRow extends StatelessWidget {
  const _DeskRow({required this.order, required this.strings});
  final Order order;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final o = order;
    final text = Theme.of(context).textTheme;
    final (stamp, tone) = stageStamp(s, o.stage);
    final m = o.lastMessage;
    final status = _status(s, o);
    return InkWell(
      onTap: () => context.push('/order/${o.code}'),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: SutraColors.rule))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    o.buyer?.business ?? o.party,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall,
                  ),
                ),
                const SizedBox(width: 8),
                Stamp(stamp, tone: tone, size: 9),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              '${Fmt.inr(o.value)} · ${o.qty} ${s.tr(OrderText.pieces)} · ${s.pick(o.product.nameHi, o.product.name).split(':').first.trim()}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall,
            ),
            if (status != null || m != null) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      status != null || m!.fromSutra ? Icons.auto_awesome_rounded : (m.fromBuyer ? Icons.chat_bubble_outline_rounded : Icons.reply_rounded),
                      size: 14,
                      color: status != null || m!.fromSutra ? SutraColors.sindoor : SutraColors.inkSoft,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      status ?? m!.shown(s.isHindi).replaceFirst(RegExp(r'^🤖\s*'), ''),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: status != null || m!.fromSutra ? SutraColors.ink : SutraColors.inkSoft, height: 1.35),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Where the agents stand, in the owner's words, when the last chat line would be meant for the buyer.
String? _status(AppStrings s, Order o) {
  final a = o.advance;
  if (o.agentStage == 'NEGOTIATION') return s.tr(HomeText.deskHaggling);
  if (o.stage == OrderStage.quoted && o.agentStage == 'OWNER_DECISION') return s.tr(HomeText.deskDealReady);
  if (a?.status == AdvanceStatus.requested) return HomeText.deskAdvanceAsked(Fmt.inr(a!.amount), s.isHindi);
  if (a?.status == AdvanceStatus.claimed) return HomeText.deskAdvanceClaimed(Fmt.inr(a!.amount), s.isHindi);
  return null;
}
