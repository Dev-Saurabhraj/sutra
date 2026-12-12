import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../../design/widgets/stamp.dart';
import '../../alerts/data/alert_repository.dart';
import '../../inventory/presentation/inventory_screen.dart';
import '../domain/today_tasks.dart';
import 'home_text.dart';

const _shownAtFirst = 3;

/// "Today": the few things that matter, at most three at first. Each row is a picture, a big number,
/// two words and one button that does it.
class TodayCard extends ConsumerStatefulWidget {
  const TodayCard({super.key, required this.tasks, required this.strings});
  final List<TodayTask> tasks;
  final AppStrings strings;

  @override
  ConsumerState<TodayCard> createState() => _TodayCardState();
}

class _TodayCardState extends ConsumerState<TodayCard> {
  bool _all = false;

  void _open(TodayTask t) {
    if (t.alertId != null) ref.read(alertRepositoryProvider).markRead(t.alertId!);
    if (t.station != null) ref.read(selectedStationProvider.notifier).state = Station.values[t.station!];
    if (t.tab) {
      context.go(t.route);
    } else {
      context.push(t.route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final tasks = widget.tasks;
    final shown = _all ? tasks : tasks.take(_shownAtFirst).toList();
    return Material(
      color: SutraColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(SutraRadius.lg), side: BorderSide(color: SutraColors.rule)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: [
                const Icon(Icons.today_rounded, color: SutraColors.sindoor, size: 24),
                const SizedBox(width: 8),
                Expanded(child: Text(s.tr(HomeText.todo), style: SutraType.display(19))),
                if (tasks.isNotEmpty) Text('${tasks.length}', style: SutraType.figure(19, color: SutraColors.sindoor)),
              ],
            ),
          ),
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: SutraColors.neel, size: 28),
                  const SizedBox(width: 10),
                  Expanded(child: Text(s.tr(HomeText.allClear), style: Theme.of(context).textTheme.titleMedium)),
                  Stamp(s.tr(HomeText.allClearStamp), tone: Tone.ok),
                ],
              ),
            ),
          for (final t in shown) _TaskRow(task: t, strings: s, onTap: () => _open(t)),
          if (tasks.length > _shownAtFirst)
            TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size.fromHeight(SutraSpace.minTouch)),
              onPressed: () => setState(() => _all = !_all),
              icon: Icon(_all ? Icons.expand_less_rounded : Icons.expand_more_rounded),
              label: Text(s.tr(_all ? HomeText.less : HomeText.more)),
            ),
        ],
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.task, required this.strings, required this.onTap});
  final TodayTask task;
  final AppStrings strings;
  final VoidCallback onTap;

  IconData get _icon => switch (task.kind) {
        TaskKind.orders => Icons.shopping_bag_outlined,
        TaskKind.lowStock => Icons.inventory_2_outlined,
        TaskKind.wagesOverdue || TaskKind.wagesDue => Icons.groups_2_outlined,
        TaskKind.gst => Icons.receipt_long_outlined,
        TaskKind.receive || TaskKind.advance => Icons.south_west_rounded,
        TaskKind.pay => Icons.north_east_rounded,
        TaskKind.alert => Icons.notifications_none_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final color = task.urgent ? SutraColors.kumkum : SutraColors.neel;
    final text = Theme.of(context).textTheme;
    final figure = task.figure;
    // one button for TalkBack: "2 new orders, Answer"
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.fromLTRB(14, 8, 12, 8),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: SutraColors.rule))),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
                  child: Icon(_icon, color: color, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (figure != null)
                        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(figure, style: SutraType.figure(20, color: task.urgent ? color : SutraColors.ink))),
                      Text(
                        strings.tr(task.title),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: figure == null ? text.bodyMedium?.copyWith(fontWeight: FontWeight.w600) : text.bodySmall?.copyWith(color: SutraColors.ink),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // looks like a button, but the whole row is the touch target
                Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.all(SutraRadius.sm)),
                  child: Text(strings.tr(task.action), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
