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
import '../../guide/presentation/guide_controller.dart';
import '../../guide/presentation/starter_card.dart';
import '../../guide/presentation/welcome_tour.dart';
import '../../profile/presentation/reach_settings.dart';
import '../../shell/reach.dart';
import '../data/home_repository.dart';
import '../domain/home_models.dart';
import '../domain/today_tasks.dart';
import 'agent_desk.dart';
import 'business_tiles.dart';
import 'hero_actions.dart';
import 'home_text.dart';
import 'quick_actions.dart';
import 'today_card.dart';

/// "Aaj": one question answered top to bottom.
///  1. The two biggest buttons: speak a note, photograph a bill.
///  2. Sutra's AI desk: the WhatsApp orders the agents are handling (live).
///  3. What needs doing today? (a short list, each row one button)
///  4. Record something quickly (one row of everyday entries)
///  5. My business (one number per tile)
///  6. For a new user: the five things to learn first.
/// Everything else lives in "All" in the bottom bar, so home never grows past one thumb-scroll.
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
                HeroActions(strings: s, helper: helper),
                const SizedBox(height: 12),
                AgentDesk(strings: s),
                const SizedBox(height: 12),
                TodayCard(tasks: todayTasks(h, helper: helper, orders: ref.watch(homeOrdersProvider).valueOrNull ?? const []), strings: s),
                _Heading(s.tr(HomeText.quick)),
                QuickActions(strings: s, helper: helper, trader: h.flow.isTrader),
                _Heading(s.tr(HomeText.business)),
                BusinessTiles(home: h, strings: s, helper: helper),
                const SizedBox(height: 14),
                const StarterCard(),
                const SizedBox(height: 6),
                Center(
                  child: TextButton.icon(
                    onPressed: () => context.go('/all'),
                    icon: const Icon(Icons.apps_rounded),
                    label: Text(s.tr(HomeText.everything)),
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

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 20, 2, 10),
        child: Text(text, style: SutraType.display(18)),
      );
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

/// Greeting with the producer's own trade, alive — compact, so today's work is visible without scrolling.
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
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 7,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 4, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(strings.pick(home.greeting.hi, home.greeting.en), style: SutraType.display(22), maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text(p.businessName, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 8),
                          ListenChip(
                            label: strings.listen,
                            onTap: () => ref.read(speakerProvider).say(strings.pick(home.spoken.hi, home.spoken.en), hindi: strings.isHindi),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Padding(padding: const EdgeInsets.fromLTRB(0, 8, 4, 4), child: Center(child: SizedBox(height: 100, child: IndustryArt(p.industry.key)))),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12, top: 12),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Semantics(
                        button: true,
                        label: strings.profileTitle,
                        child: GestureDetector(
                          onTap: helper ? null : () => context.go('/profile'),
                          child: InitialsBadge(name: p.name, color: hexColor(p.avatarColor), size: 40),
                        ),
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
