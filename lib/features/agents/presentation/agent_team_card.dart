import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../design/art/stage_thread.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../../design/widgets/stamp.dart';
import '../data/agent_desk_repository.dart';
import '../domain/agent_desk.dart';
import 'agent_crew.dart';
import 'agent_text.dart';
import 'step_feed.dart';

/// AG3, top of home: Sutra's AI team at work. The five agents (lit while they work), the order they are on, its
/// journey as a thread, and its latest steps written in as they happen. One button when the deal needs the owner.
class AgentTeamCard extends ConsumerStatefulWidget {
  const AgentTeamCard({super.key, required this.strings});
  final AppStrings strings;

  @override
  ConsumerState<AgentTeamCard> createState() => _AgentTeamCardState();
}

/// How often the card looks again. The agents hand work on within seconds; a slower look would miss the hand-offs.
const _every = Duration(seconds: 3);

class _AgentTeamCardState extends ConsumerState<AgentTeamCard> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(_every, (_) {
      // only while home is the tab on screen: a hidden tab keeps its state but not its tickers
      if (mounted && TickerMode.valuesOf(context).enabled) ref.invalidate(agentDeskProvider);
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
    // keep showing the last look while the next one is on its way, so the card never flickers
    final desk = ref.watch(agentDeskProvider).valueOrNull;
    final focus = desk?.focus;
    return Material(
      color: SutraColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(SutraRadius.lg), side: BorderSide(color: SutraColors.rule)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(title: s.tr(AgentText.title), live: (desk?.live ?? 0) > 0 ? AgentText.live(desk!.live, s.isHindi) : null),
          if (desk == null)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.4))))
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
              child: AgentCrew(agents: desk.agents, waitingForOwner: focus?.needsYou ?? false, strings: s),
            ),
            if (focus == null) _Idle(text: s.tr(AgentText.idle)) else _Focus(focus: focus, busy: desk.anyBusy, strings: s),
            _Footer(needsYou: desk.needsYou, strings: s),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.live});
  final String title;

  /// "1 live", only while the agents look after something.
  final String? live;

  @override
  Widget build(BuildContext context) => Container(
        color: SutraColors.sindoorWash,
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Expanded(child: Text(title, style: SutraType.display(18))),
            if (live != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: const BoxDecoration(color: SutraColors.neelWash, borderRadius: BorderRadius.all(Radius.circular(20))),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle, size: 9, color: SutraColors.neel),
                    const SizedBox(width: 5),
                    Text(live!, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: SutraColors.neelDeep, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
          ],
        ),
      );
}

class _Idle extends StatelessWidget {
  const _Idle({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
        child: Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: SutraColors.inkSoft)),
      );
}

/// The order the team is on: who and what, where it stands, its journey, and its latest steps.
class _Focus extends StatelessWidget {
  const _Focus({required this.focus, required this.busy, required this.strings});
  final DeskFocus focus;
  final bool busy;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final f = focus;
    final text = Theme.of(context).textTheme;
    final ended = f.ended;
    final waiting = AgentText.waitingFor(f.stage);
    // paused: say for whom; mid-step: say they are at it
    final status = f.needsYou ? null : (f.waiting ? waiting : (busy ? AgentText.working : null));
    final working = !f.waiting && busy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => context.push('/order/${f.order}'),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: SutraColors.rule))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(AgentText.orderLine(f, s), maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleSmall)),
                    const SizedBox(width: 8),
                    if (ended != null)
                      Stamp(s.tr(AgentText.ended(ended)), tone: ended == DeskEnd.closed ? Tone.ok : Tone.neutral, size: 10)
                    else
                      Text(f.order, style: text.labelMedium?.copyWith(color: SutraColors.inkSoft)),
                  ],
                ),
                if (status != null && f.live) ...[
                  const SizedBox(height: 2),
                  Text(s.tr(status), style: text.labelLarge?.copyWith(color: working ? SutraColors.neel : SutraColors.inkSoft, fontWeight: FontWeight.w700)),
                ],
                const SizedBox(height: 8),
                StageThread(
                  labels: [for (final t in AgentText.journey) s.tr(t)],
                  current: f.stop.clamp(0, journeyStops - 1),
                  stopped: ended == DeskEnd.noDeal || ended == DeskEnd.failed,
                ),
              ],
            ),
          ),
        ),
        if (f.steps.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: StepFeed(order: f.order, steps: f.steps, strings: s),
          ),
        if (f.needsYou)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: SutraColors.sindoor, minimumSize: const Size.fromHeight(SutraSpace.minTouch + 4)),
              onPressed: () => context.push('/order/${f.order}'),
              icon: const Icon(Icons.how_to_reg_rounded),
              label: Text(s.tr(AgentText.dealReady)),
            ),
          ),
      ],
    );
  }
}

/// "1 need your OK · All orders >": a full-width 48 dp link to the orders screen.
class _Footer extends StatelessWidget {
  const _Footer({required this.needsYou, required this.strings});
  final int needsYou;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => context.push('/orders'),
      child: Container(
        constraints: const BoxConstraints(minHeight: SutraSpace.minTouch),
        padding: const EdgeInsets.fromLTRB(16, 6, 10, 6),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: SutraColors.rule))),
        child: Row(
          children: [
            Expanded(
              child: needsYou > 0
                  ? Text(AgentText.needsYouCount(needsYou, s.isHindi), maxLines: 1, overflow: TextOverflow.ellipsis, style: text.labelLarge?.copyWith(color: SutraColors.sindoorDeep, fontWeight: FontWeight.w800))
                  : const SizedBox.shrink(),
            ),
            Text(s.tr(AgentText.allOrders), style: text.labelLarge?.copyWith(color: SutraColors.neel, fontWeight: FontWeight.w800)),
            const Icon(Icons.chevron_right_rounded, color: SutraColors.neel),
          ],
        ),
      ),
    );
  }
}
