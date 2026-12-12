import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../../design/widgets/bits.dart';
import '../../../design/widgets/form_bits.dart';
import '../domain/feature_catalog.dart';
import 'guide_controller.dart';
import 'guide_text.dart';

/// "How does it work?" for one feature: what it is for, three numbered steps, read aloud on request.
/// [canOpen] is false when the sheet is opened from the feature's own screen.
Future<void> showFeatureGuide(BuildContext context, AppFeature feature, {bool canOpen = true}) =>
    showSutraSheet<void>(context, _GuideSheet(feature: feature, canOpen: canOpen));

class _GuideSheet extends ConsumerWidget {
  const _GuideSheet({required this.feature, required this.canOpen});
  final AppFeature feature;
  final bool canOpen;

  String _spoken(AppStrings s) => [s.tr(feature.title), s.tr(feature.what), for (final step in feature.steps) s.tr(step)].join('. ');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            FeatureIcon(feature: feature, size: 48),
            const SizedBox(width: 12),
            Expanded(child: Text(s.tr(feature.title), style: SutraType.display(22))),
          ],
        ),
        const SizedBox(height: 10),
        Text(s.tr(feature.what), style: text.bodyLarge),
        const SizedBox(height: 14),
        for (final (i, step) in feature.steps.indexed) _Step(number: i + 1, text: s.tr(step), color: feature.group.color),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerLeft,
          child: ListenChip(label: s.listen, onTap: () => ref.read(speakerProvider).say(_spoken(s), hindi: s.isHindi)),
        ),
        const SizedBox(height: 16),
        if (canOpen)
          FilledButton(
            onPressed: () {
              ref.read(speakerProvider).stop();
              Navigator.of(context).pop();
              openFeature(context, ref, feature);
            },
            child: Text(s.tr(GuideText.tryIt)),
          ),
        TextButton(
          onPressed: () {
            ref.read(speakerProvider).stop();
            Navigator.of(context).pop();
          },
          child: Text(canOpen ? s.cancel : 'OK'),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text, required this.color});
  final int number;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: 1.6)),
              child: Text('$number', style: SutraType.figure(14, color: color)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Padding(padding: const EdgeInsets.only(top: 3), child: Text(text, style: Theme.of(context).textTheme.bodyMedium))),
          ],
        ),
      );
}

/// A feature's icon on a wash of its shelf colour.
class FeatureIcon extends StatelessWidget {
  const FeatureIcon({super.key, required this.feature, this.size = 44});
  final AppFeature feature;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: feature.group.color.withValues(alpha: 0.12), shape: BoxShape.circle),
        child: Icon(feature.icon, color: feature.group.color, size: size * 0.52),
      );
}

/// The "?" on a screen's title: opens that screen's own three-step guide.
class HelpButton extends ConsumerWidget {
  const HelpButton(this.featureId, {super.key});
  final String featureId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feature = FeatureCatalog.byId(featureId);
    if (feature == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: ref.watch(stringsProvider).tr(GuideText.howTo),
      onPressed: () => showFeatureGuide(context, feature, canOpen: false),
      icon: const Icon(Icons.help_outline_rounded, color: SutraColors.neel),
    );
  }
}

/// A screen title (a question the user would ask) with its "?" beside it.
class TitleWithHelp extends StatelessWidget {
  const TitleWithHelp(this.title, {super.key, required this.featureId});
  final String title;
  final String featureId;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(child: Text(title, style: SutraType.display(28))),
          HelpButton(featureId),
        ],
      );
}
