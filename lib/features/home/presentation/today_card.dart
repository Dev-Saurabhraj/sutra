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

/// "What needs doing today?": the few things that matter, each with one button that does it.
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
                  Expanded(child: Text(s.tr(HomeText.allClear), style: Theme.of(context).textTheme.bodyMedium)),
                  Stamp(s.tr(HomeText.allClearStamp), tone: Tone.ok),
                ],
              ),
            ),
          for (final t in shown) _TaskRow(task: t, strings: s, onTap: () => _open(t)),
          if (tasks.length > _shownAtFirst)
            TextButton(onPressed: () => setState(() => _all = !_all), child: Text(s.tr(_all ? HomeText.less : HomeText.more))),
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
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: SutraColors.rule))),
        child: Row(
          children: [
            Icon(_icon, color: color, size: 24),
            const SizedBox(width: 12),
            Expanded(child: Text(strings.tr(task.title), style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
            const SizedBox(width: 8),
            // looks like a button, but the whole row is the touch target
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: const BorderRadius.all(SutraRadius.sm)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(strings.tr(task.action), style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13.5)),
                  Icon(Icons.chevron_right_rounded, color: color, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
