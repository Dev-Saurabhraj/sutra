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

/// "Sutra's AI desk": the order agents at work, on the home page. Each row is one order: the buyer, how many, the
/// stage, and one line on where it stands. A new WhatsApp order shows up here by itself within a few seconds.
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
          _Header(title: s.tr(HomeText.deskTitle), live: live > 0 ? HomeText.deskRunning(live, s.isHindi) : null),
          if (list == null)
            const Padding(padding: EdgeInsets.all(18), child: Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4))))
          else if (list.isEmpty)
            _Empty(text: s.tr(HomeText.deskEmpty))
          else ...[
            for (final o in list.take(_shown)) _DeskRow(order: o, strings: s),
            _Footer(waiting: waiting, strings: s),
          ],
        ],
      ),
    );
  }
}

/// Two orders are enough to see the agents at work; the rest are one tap away.
const _shown = 2;

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.live});
  final String title;

  /// "2 live", shown only while the agents are working on something.
  final String? live;

  @override
  Widget build(BuildContext context) => Container(
        color: SutraColors.sindoorWash,
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: SutraColors.sindoor, shape: BoxShape.circle),
              child: const Icon(Icons.forum_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: SutraType.display(17))),
            if (live != null) ...[const SizedBox(width: 8), _Live(label: live!)],
          ],
        ),
      );
}

/// A green dot and "2 live": the agents are busy right now.
class _Live extends StatelessWidget {
  const _Live({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: const BoxDecoration(color: SutraColors.neelWash, borderRadius: BorderRadius.all(Radius.circular(20))),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.circle, size: 9, color: SutraColors.neel),
            const SizedBox(width: 5),
            Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: SutraColors.neelDeep, fontWeight: FontWeight.w800)),
          ],
        ),
      );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Row(
          children: [
            const Icon(Icons.chat_outlined, color: SutraColors.inkSoft, size: 26),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: SutraColors.inkSoft))),
          ],
        ),
      );
}

/// "1 need your OK · All orders >": a full-width 48 dp link to the orders screen.
class _Footer extends StatelessWidget {
  const _Footer({required this.waiting, required this.strings});
  final int waiting;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => context.push('/orders'),
      child: Container(
        constraints: const BoxConstraints(minHeight: SutraSpace.minTouch),
        padding: const EdgeInsets.fromLTRB(14, 6, 10, 6),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: SutraColors.rule))),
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
                  style: text.labelLarge?.copyWith(color: SutraColors.sindoorDeep, fontWeight: FontWeight.w800),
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
    );
  }
}

/// One order: who, the stage, the size, and one line on where it stands (or the last thing said).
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
    final line = status ?? m?.shown(s.isHindi).replaceFirst(RegExp(r'^🤖\s*'), '');
    // the owner's own words or Sutra's: ink; the buyer's: softer, with a chat bubble
    final ours = status != null || (m?.fromSutra ?? false);
    return InkWell(
      onTap: () => context.push('/order/${o.code}'),
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: SutraColors.rule))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(o.buyer?.business ?? o.party, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleSmall)),
                const SizedBox(width: 8),
                // the deal size is what matters at a glance (the pieces are on the order)
                // while bargaining no price is settled yet: show the pieces; the value once it is
                o.agentStage == 'NEGOTIATION'
                    ? Text('${o.qty} ${s.tr(OrderText.pieces)}', style: text.labelLarge?.copyWith(color: SutraColors.ink, fontWeight: FontWeight.w800))
                    : Text(Fmt.inr(o.value), semanticsLabel: '${Fmt.inr(o.value)}, ${o.qty} ${s.tr(OrderText.pieces)}', style: text.labelLarge?.copyWith(color: SutraColors.ink, fontWeight: FontWeight.w800)),
                const SizedBox(width: 8),
                Stamp(stamp, tone: tone, size: 9),
              ],
            ),
            if (line != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(ours ? Icons.circle : Icons.chat_bubble_outline_rounded, size: ours ? 9 : 14, color: ours ? SutraColors.sindoor : SutraColors.inkSoft),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      line,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(color: ours ? SutraColors.ink : SutraColors.inkSoft, fontWeight: ours ? FontWeight.w600 : null),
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
  // the agents are finished with it: say how it ended, not the last thing the buyer was told
  if (o.agentStatus == 'FAILED') return s.tr(HomeText.deskStopped);
  if (o.agentStatus == 'DONE') {
    return s.tr(switch (o.stage) {
      OrderStage.dispatched || OrderStage.delivered => HomeText.deskPaidClosed,
      OrderStage.quoted || OrderStage.declined => HomeText.deskNoDeal,
      _ => HomeText.deskClosed,
    });
  }
  if (o.agentStage == 'NEGOTIATION') return s.tr(HomeText.deskHaggling);
  if (o.stage == OrderStage.quoted && o.agentStage == 'OWNER_DECISION') return s.tr(HomeText.deskDealReady);
  if (a?.status == AdvanceStatus.requested) return HomeText.deskAdvanceAsked(Fmt.inr(a!.amount), s.isHindi);
  if (a?.status == AdvanceStatus.claimed) return HomeText.deskAdvanceClaimed(Fmt.inr(a!.amount), s.isHindi);
  return null;
}
