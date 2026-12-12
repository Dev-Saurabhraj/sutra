import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../guide/presentation/guide_controller.dart';
import 'home_text.dart';

/// One row at the foot of home, in thumb reach: speak a note, photograph a bill, and everything else.
/// A picture and one word each. A helper (munim) gets no bill button; bills spend money.
class HeroActions extends ConsumerWidget {
  const HeroActions({super.key, required this.strings, required this.helper});
  final AppStrings strings;
  final bool helper;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = strings;
    void tried(String id) => ref.read(guideProvider.notifier).markTried(id);
    return SizedBox(
      height: 64,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: _HeroButton(
              label: s.tr(HomeText.speakTitle),
              say: s.tr(HomeText.speakSay),
              icon: Icons.mic_rounded,
              color: SutraColors.neel,
              onTap: () {
                tried('voice');
                context.go('/voice');
              },
            ),
          ),
          if (!helper) ...[
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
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
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: _HeroButton(
              label: s.tr(HomeText.all),
              say: s.tr(HomeText.everything),
              icon: Icons.apps_rounded,
              color: SutraColors.ink,
              outlined: true,
              onTap: () => context.go('/all'),
            ),
          ),
        ],
      ),
    );
  }
}

/// A button with a picture beside one word; the word shrinks rather than cuts off on a narrow phone.
class _HeroButton extends StatelessWidget {
  const _HeroButton({required this.label, required this.say, required this.icon, required this.color, required this.onTap, this.outlined = false});
  final String label;

  /// What TalkBack reads: the short label plus what the button does.
  final String say;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final fg = outlined ? color : Colors.white;
    return Semantics(
      button: true,
      label: say,
      // excludeSemantics hides the InkWell's own tap from TalkBack: give the double-tap here
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: outlined ? SutraColors.card : color,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(SutraRadius.md),
          side: outlined ? const BorderSide(color: SutraColors.rule, width: 1.5) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: fg, size: 24),
                const SizedBox(width: 8),
                Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: SutraType.display(17, color: fg)))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
