import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../guide/presentation/guide_controller.dart';
import 'home_text.dart';

/// The two things a maker does most, as the two biggest buttons on the page: speak a note, photograph a bill.
/// A helper (munim) only gets the voice button; bills spend money.
class HeroActions extends ConsumerWidget {
  const HeroActions({super.key, required this.strings, required this.helper});
  final AppStrings strings;
  final bool helper;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = strings;
    void tried(String id) => ref.read(guideProvider.notifier).markTried(id);
    final speak = _SpeakButton(
      title: s.tr(HomeText.speakTitle),
      hint: s.tr(HomeText.speakHint),
      onTap: () {
        tried('voice');
        context.go('/voice');
      },
    );
    if (helper) return speak;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 3, child: speak),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: _BillButton(
              title: s.tr(HomeText.billPhoto),
              hint: s.tr(HomeText.billHint),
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

class _SpeakButton extends StatelessWidget {
  const _SpeakButton({required this.title, required this.hint, required this.onTap});
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: title,
        child: Material(
          color: SutraColors.neel,
          borderRadius: const BorderRadius.all(SutraRadius.lg),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
              child: Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.mic_rounded, color: SutraColors.neel, size: 30),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(title, style: SutraType.display(22, color: Colors.white)),
                        const SizedBox(height: 2),
                        Text(
                          hint,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.88), height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _BillButton extends StatelessWidget {
  const _BillButton({required this.title, required this.hint, required this.onTap});
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: title,
        child: Material(
          color: SutraColors.sindoorWash,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(SutraRadius.lg),
            side: BorderSide(color: Color(0x33B4441F)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.document_scanner_outlined, color: SutraColors.sindoor, size: 28),
                  const SizedBox(height: 8),
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: SutraType.display(16, color: SutraColors.sindoorDeep)),
                  Text(hint, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ),
      );
}
