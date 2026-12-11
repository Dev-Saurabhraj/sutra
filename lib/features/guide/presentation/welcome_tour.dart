import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design/art/thread_progress.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../../design/widgets/bits.dart';
import '../../../design/widgets/thread_stripe.dart';
import 'guide_controller.dart';
import 'guide_text.dart';

/// Four cards shown once after the first login: the two no-typing ways in, where today's work is, and where everything lives.
Future<void> showWelcomeTour(BuildContext context) => showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        backgroundColor: SutraColors.card,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(SutraRadius.lg)),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: const WelcomeTour()),
      ),
    );

class _Page {
  const _Page(this.icon, this.color, this.title, this.body);
  final IconData icon;
  final Color color;
  final T title;
  final T body;
}

const _pages = [
  _Page(Icons.mic_rounded, SutraColors.neel, GuideText.tour1, GuideText.tour1Body),
  _Page(Icons.photo_camera_outlined, SutraColors.sindoor, GuideText.tour2, GuideText.tour2Body),
  _Page(Icons.checklist_rounded, SutraColors.haldiDeep, GuideText.tour3, GuideText.tour3Body),
  _Page(Icons.apps_rounded, SutraColors.neelDeep, GuideText.tour4, GuideText.tour4Body),
];

class WelcomeTour extends ConsumerStatefulWidget {
  const WelcomeTour({super.key});

  @override
  ConsumerState<WelcomeTour> createState() => _WelcomeTourState();
}

class _WelcomeTourState extends ConsumerState<WelcomeTour> {
  int _at = 0;

  void _close() {
    ref.read(speakerProvider).stop();
    ref.read(guideProvider.notifier).finishTour();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final page = _pages[_at];
    final last = _at == _pages.length - 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ThreadStripe(height: 4),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ThreadProgress(steps: _pages.length, current: _at),
              const SizedBox(height: 22),
              AnimatedSwitcher(
                duration: SutraMotion.normal,
                child: Column(
                  key: ValueKey(_at),
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: page.color.withValues(alpha: 0.12), shape: BoxShape.circle),
                      child: Icon(page.icon, size: 48, color: page.color),
                    ),
                    const SizedBox(height: 16),
                    Text(s.tr(page.title), textAlign: TextAlign.center, style: SutraType.display(24)),
                    const SizedBox(height: 8),
                    Text(s.tr(page.body), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: ListenChip(
                  label: s.listen,
                  onTap: () => ref.read(speakerProvider).say('${s.tr(page.title)}. ${s.tr(page.body)}', hindi: s.isHindi),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: last ? _close : () => setState(() => _at++),
                child: Text(s.tr(last ? GuideText.start : GuideText.next)),
              ),
              if (!last) TextButton(onPressed: _close, child: Text(s.tr(GuideText.skip))),
            ],
          ),
        ),
      ],
    );
  }
}
