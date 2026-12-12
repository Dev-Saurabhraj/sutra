import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../design/tokens.dart';
import '../domain/agent_desk.dart';
import 'agent_text.dart';

/// The order's latest steps, newest at the bottom like lines in a bahi. Steps that arrive while the card is open are
/// written in one at a time, a little apart, so the owner (and a room watching) can follow the agents hand the work on.
class StepFeed extends StatefulWidget {
  const StepFeed({super.key, required this.order, required this.steps, required this.strings, this.shown = 4});

  /// The order these steps belong to. When the card moves to a new order, its steps are written in one by one too.
  final String order;
  final List<DeskStep> steps;
  final AppStrings strings;
  final int shown;

  @override
  State<StepFeed> createState() => _StepFeedState();
}

/// Time between two new lines: long enough to read the agent's name, short enough to keep up with the agents.
const _drip = Duration(milliseconds: 650);

class _StepFeedState extends State<StepFeed> {
  /// Steps on the page. Those already there when the card opened are shown at once, without animation.
  late final Set<String> _shown = {for (final s in widget.steps) s.id};
  final Set<String> _fresh = {};
  final List<String> _queue = [];
  Timer? _timer;

  @override
  void didUpdateWidget(StepFeed old) {
    super.didUpdateWidget(old);
    if (old.order != widget.order) {
      _shown.clear();
      _fresh.clear();
      _queue.clear();
    }
    for (final s in widget.steps) {
      if (!_shown.contains(s.id) && !_queue.contains(s.id)) _queue.add(s.id);
    }
    if (_queue.isNotEmpty && _timer == null) {
      _writeNext();
      _timer = Timer.periodic(_drip, (_) => _writeNext());
    }
  }

  void _writeNext() {
    if (!mounted) return;
    if (_queue.isEmpty) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    setState(() {
      final id = _queue.removeAt(0);
      _shown.add(id);
      _fresh.add(id);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lines = widget.steps.where((s) => _shown.contains(s.id)).toList();
    final tail = lines.length > widget.shown ? lines.sublist(lines.length - widget.shown) : lines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < tail.length; i++)
          _StepLine(key: ValueKey(tail[i].id), step: tail[i], newest: i == tail.length - 1, animate: _fresh.contains(tail[i].id), strings: widget.strings),
      ],
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({super.key, required this.step, required this.newest, required this.animate, required this.strings});
  final DeskStep step;
  final bool newest;
  final bool animate;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final text = Theme.of(context).textTheme;
    final agent = s.tr(AgentText.agent(step.role));
    final what = AgentText.step(step.action, s);
    final line = Semantics(
      label: '$agent: $what, ${s.tr(step.ai ? AgentText.aiSay : AgentText.rulesSay)}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: newest ? SutraColors.neel : SutraColors.neelWash),
              child: Icon(AgentText.icon(step.role), size: 14, color: newest ? Colors.white : SutraColors.neel),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: '$agent  ', style: TextStyle(fontWeight: FontWeight.w800, color: newest ? SutraColors.neelDeep : SutraColors.inkSoft)),
                  TextSpan(text: what),
                ]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium?.copyWith(color: newest ? SutraColors.ink : SutraColors.inkSoft, fontWeight: newest ? FontWeight.w600 : null),
              ),
            ),
            const SizedBox(width: 8),
            // who decided: a model reading the words, or the rules (RULES C7)
            Text(
              s.tr(step.ai ? AgentText.ai : AgentText.rules),
              style: text.labelSmall?.copyWith(color: step.ai ? SutraColors.neel : SutraColors.inkSoft, fontWeight: FontWeight.w800, letterSpacing: 0.4),
            ),
          ],
        ),
      ),
    );
    if (!animate || (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) return line;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: SutraMotion.normal,
      curve: SutraMotion.curve,
      builder: (_, t, child) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 10 * (1 - t)), child: child)),
      child: line,
    );
  }
}
