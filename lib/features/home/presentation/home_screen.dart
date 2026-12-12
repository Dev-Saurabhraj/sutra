import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/common_text.dart';
import '../../../design/art/industry_scenes.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../../design/widgets/async_view.dart';
import '../../../design/widgets/bits.dart';
import '../../../design/widgets/form_bits.dart';
import '../../../design/widgets/thread_stripe.dart';
import '../../agents/data/agent_desk_repository.dart';
import '../../agents/presentation/agent_team_card.dart';
import '../../guide/presentation/guide_controller.dart';
import '../../guide/presentation/welcome_tour.dart';
import '../../profile/presentation/reach_settings.dart';
import '../../shell/reach.dart';
import '../data/home_orders.dart';
import '../data/home_repository.dart';
import '../domain/home_models.dart';
import '../domain/today_tasks.dart';
import 'hero_actions.dart';
import 'home_text.dart';
import 'today_card.dart';

/// "Aaj": read at a glance. Sutra's agents are the heart of it, so they come first.
///  1. Sutra's AI team at work: the agents, the order they are on, its journey and its latest steps (live).
///  2. Today: at most three jobs, each a picture, a number and one button.
///  3. One row in thumb reach: speak a note, photograph a bill, everything else.
/// Every other feature keeps its own section in "All", so home stays one thumb-scroll.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // the welcome tour, once per phone, after the first frame so it sits over the real home page
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !ref.read(guideProvider).tourSeen) showWelcomeTour(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final helper = ref.watch(helperModeProvider);
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: SutraColors.sindoor,
          onRefresh: () {
            ref.invalidate(homeOrdersProvider);
            ref.invalidate(agentDeskProvider);
            return ref.refresh(homeProvider.future);
          },
          child: AsyncView<HomeSummary>(
            value: ref.watch(homeProvider),
            strings: s,
            onRetry: () => ref.invalidate(homeProvider),
            data: (h) => ListView(
              padding: SutraSpace.page,
              children: [
                if (helper) ...[const _HelperBanner(), const SizedBox(height: 12)],
                _Greeting(home: h, strings: s),
                const SizedBox(height: 12),
                AgentTeamCard(strings: s),
                const SizedBox(height: 12),
                TodayCard(tasks: todayTasks(h, helper: helper, orders: ref.watch(homeOrdersProvider).valueOrNull ?? const []), strings: s),
                const SizedBox(height: 16),
                HeroActions(strings: s, helper: helper),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Helper (munim) mode is on: say so, and let the owner unlock with the PIN.
class _HelperBanner extends ConsumerWidget {
  const _HelperBanner();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Material(
      color: SutraColors.haldiWash,
      borderRadius: const BorderRadius.all(SutraRadius.md),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        child: Row(
          children: [
            const Icon(Icons.supervisor_account_outlined, color: SutraColors.haldiDeep),
            const SizedBox(width: 10),
            Expanded(child: Text(s.tr(CommonText.helperOn), style: const TextStyle(fontWeight: FontWeight.w800, color: SutraColors.haldiDeep))),
            TextButton.icon(
              onPressed: () => showSutraSheet<void>(context, const PinSheet(start: false)),
              icon: const Icon(Icons.lock_open_rounded, size: 18),
              label: Text(s.tr(CommonText.unlock)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Greeting with the producer's own trade, alive: one short row, so the big buttons sit near the top.
class _Greeting extends ConsumerWidget {
  const _Greeting({required this.home, required this.strings});
  final HomeSummary home;
  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = home.producer;
    final helper = ref.watch(helperModeProvider);
    return ClipRRect(
      borderRadius: const BorderRadius.all(SutraRadius.lg),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFF7EA), Color(0xFFF6E7D3)]),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 8, 6),
              child: Row(
                children: [
                  SizedBox.square(dimension: 64, child: IndustryArt(p.industry.key)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(strings.pick(home.greeting.hi, home.greeting.en), style: SutraType.display(22), maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(p.businessName, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  // a word under the speaker, so a first-time owner knows it reads the day out loud
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: strings.tr(HomeText.hear),
                        style: IconButton.styleFrom(backgroundColor: SutraColors.neelWash, foregroundColor: SutraColors.neel, minimumSize: const Size.square(SutraSpace.minTouch)),
                        icon: const Icon(Icons.volume_up_rounded),
                        onPressed: () => ref.read(speakerProvider).say(strings.pick(home.spoken.hi, home.spoken.en), hindi: strings.isHindi),
                      ),
                      ExcludeSemantics(
                        child: Text(strings.tr(HomeText.listen), style: Theme.of(context).textTheme.labelSmall?.copyWith(color: SutraColors.neel, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  Semantics(
                    button: !helper,
                    label: strings.profileTitle,
                    child: GestureDetector(
                      onTap: helper ? null : () => context.go('/profile'),
                      child: SizedBox.square(
                        dimension: SutraSpace.minTouch,
                        child: Center(child: InitialsBadge(name: p.name, color: hexColor(p.avatarColor), size: 44)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const ThreadStripe(height: 4),
          ],
        ),
      ),
    );
  }
}
