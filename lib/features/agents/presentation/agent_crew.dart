import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../design/tokens.dart';
import '../domain/agent_desk.dart';
import 'agent_text.dart';

/// The five agents strung on one thread. An agent that just took a step fills with neel and pulses; the
/// orchestrator turns sindoor while a deal waits for the owner. A still ring when the phone asks for less motion.
class AgentCrew extends StatefulWidget {
  const AgentCrew({super.key, required this.agents, required this.waitingForOwner, required this.strings});
  final List<AgentState> agents;
  final bool waitingForOwner;
  final AppStrings strings;

  @override
  State<AgentCrew> createState() => _AgentCrewState();
}

class _AgentCrewState extends State<AgentCrew> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(AgentCrew old) {
    super.didUpdateWidget(old);
    _syncPulse();
  }

  /// Animate only while someone is busy: an idle home page costs nothing on a 2 GB phone.
  void _syncPulse() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final busy = widget.agents.any((a) => a.busy) || widget.waitingForOwner;
    if (busy && !still) {
      if (!_pulse.isAnimating) _pulse.repeat();
    } else {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // the thread they are strung on, through the middle of the discs
        // (from the first disc's centre to the last one's: each agent has a fifth of the width)
        const Positioned(
          left: 0,
          right: 0,
          top: _disc / 2 + 5,
          child: FractionallySizedBox(widthFactor: 0.8, child: DecoratedBox(decoration: BoxDecoration(color: SutraColors.haldi), child: SizedBox(height: 2))),
        ),
        Row(
          children: [
            for (final a in widget.agents)
              Expanded(
                child: _AgentDisc(
                  agent: a,
                  calling: a.role == AgentRole.orchestrator && widget.waitingForOwner && !a.busy,
                  pulse: _pulse,
                  strings: widget.strings,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

const _disc = 46.0;

class _AgentDisc extends StatelessWidget {
  const _AgentDisc({required this.agent, required this.calling, required this.pulse, required this.strings});
  final AgentState agent;

  /// The orchestrator waiting on the owner.
  final bool calling;
  final Animation<double> pulse;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final name = s.tr(AgentText.agent(agent.role));
    final lit = agent.busy || calling;
    final ink = calling ? SutraColors.sindoor : SutraColors.neel;
    final state = agent.busy
        ? s.tr(AgentText.working)
        : agent.lastAction == null
            ? ''
            : AgentText.step(agent.lastAction!, s);
    return Semantics(
      label: state.isEmpty ? name : '$name: $state',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Column(
          children: [
            SizedBox.square(
              dimension: _disc,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  if (lit)
                    AnimatedBuilder(
                      animation: pulse,
                      builder: (_, _) => Transform.scale(
                        scale: 1 + 0.35 * pulse.value,
                        child: Container(
                          width: _disc,
                          height: _disc,
                          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ink.withValues(alpha: 1 - pulse.value), width: 2)),
                        ),
                      ),
                    ),
                  AnimatedContainer(
                    duration: SutraMotion.normal,
                    curve: SutraMotion.curve,
                    width: _disc,
                    height: _disc,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: lit ? ink : SutraColors.card,
                      border: Border.all(color: lit ? ink : SutraColors.neel.withValues(alpha: 0.45), width: 1.5),
                    ),
                    child: Icon(AgentText.icon(agent.role), size: 22, color: lit ? Colors.white : SutraColors.neel),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: lit ? ink : SutraColors.inkSoft,
                    fontWeight: lit ? FontWeight.w800 : FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
