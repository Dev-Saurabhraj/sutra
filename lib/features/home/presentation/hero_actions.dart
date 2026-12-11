import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../guide/presentation/guide_controller.dart';
import 'home_text.dart';

/// The two things a maker does most, as the two biggest buttons on the page: speak a note, photograph a bill.
/// A picture and one word each, nothing to read. A helper (munim) only gets the voice button; bills spend money.
class HeroActions extends ConsumerWidget {
  const HeroActions({super.key, required this.strings, required this.helper});
  final AppStrings strings;
  final bool helper;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = strings;
    void tried(String id) => ref.read(guideProvider.notifier).markTried(id);
    final speak = _HeroButton(
      label: s.tr(HomeText.speakTitle),
      say: s.tr(HomeText.speakSay),
      icon: Icons.mic_rounded,
      color: SutraColors.neel,
      wide: true,
      onTap: () {
        tried('voice');
        context.go('/voice');
      },
    );
    if (helper) return SizedBox(height: 120, child: speak);
    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 3, child: speak),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: _HeroButton(
              label: s.tr(HomeText.billPhoto),
              say: s.tr(HomeText.billSay),
              icon: Icons.photo_camera_rounded,
              color: SutraColors.sindoor,
              onTap: () {
                tried('bill');
                context.push('/bill');
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A big filled button: a white disc with the picture, and one word under (or beside) it.
class _HeroButton extends StatelessWidget {
  const _HeroButton({required this.label, required this.say, required this.icon, required this.color, required this.onTap, this.wide = false});
  final String label;

  /// What TalkBack reads: the short label plus what the button does.
  final String say;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  /// Picture beside the word (the speak button) rather than above it.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final disc = Container(
      width: wide ? 64 : 44,
      height: wide ? 64 : 44,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: Icon(icon, color: color, size: wide ? 36 : 26),
    );
    final word = Text(
      label,
      maxLines: wide ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      textAlign: wide ? TextAlign.start : TextAlign.center,
      style: SutraType.display(wide ? 26 : 17, color: Colors.white),
    );
    return Semantics(
      button: true,
      label: say,
      // excludeSemantics hides the InkWell's own tap from TalkBack: give the double-tap here
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: color,
        borderRadius: const BorderRadius.all(SutraRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: wide
                // the one word shrinks rather than cuts off on a narrow phone
                ? Row(children: [disc, const SizedBox(width: 14), Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: word))])
                : Column(mainAxisAlignment: MainAxisAlignment.center, children: [disc, const SizedBox(height: 6), Flexible(child: word)]),
          ),
        ),
      ),
    );
  }
}
