import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../../design/widgets/bits.dart';
import '../../../design/widgets/stamp.dart';
import '../domain/feature_catalog.dart';
import 'guide_controller.dart';
import 'guide_sheet.dart';
import 'guide_text.dart';
import 'starter_card.dart';
import 'welcome_tour.dart';

/// "Everything": every feature on one page, grouped like a day's work, searchable in the user's own words.
/// This is the answer to "I didn't know the app could do that".
class FeaturesScreen extends ConsumerStatefulWidget {
  const FeaturesScreen({super.key});

  @override
  ConsumerState<FeaturesScreen> createState() => _FeaturesScreenState();
}

class _FeaturesScreenState extends ConsumerState<FeaturesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final guide = ref.watch(guideProvider);
    final audience = ref.watch(featureAudienceProvider);
    final everything = FeatureCatalog.offered(audience);
    final shown = FeatureCatalog.offered(audience, query: _query);
    final triedCount = everything.where((f) => guide.hasTried(f.id)).length;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: SutraSpace.page,
          children: [
            Text(s.tr(GuideText.title), style: SutraType.display(26)),
            const SizedBox(height: 4),
            Text('$triedCount / ${everything.length} ${s.tr(GuideText.tried)}', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            // a new user's first five, above the shelves (it hides itself once done)
            if (_query.isEmpty) ...[const StarterCard(), const SizedBox(height: 12)],
            TextField(
              onChanged: (v) => setState(() => _query = v),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: s.tr(GuideText.search)),
            ),
            if (shown.isEmpty) Padding(padding: const EdgeInsets.only(top: 32), child: Center(child: Text(s.tr(GuideText.nothing)))),
            for (final group in FeatureGroup.values)
              if (shown.any((f) => f.group == group)) ...[
                SectionHeader(s.tr(group.title)),
                _Shelf(features: [for (final f in shown) if (f.group == group) f], guide: guide, strings: s),
              ],
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: () => showWelcomeTour(context),
              icon: const Icon(Icons.play_circle_outline_rounded),
              label: Text(s.tr(GuideText.replayTour)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Shelf extends StatelessWidget {
  const _Shelf({required this.features, required this.guide, required this.strings});
  final List<AppFeature> features;
  final GuideState guide;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) => Material(
        color: SutraColors.card,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(SutraRadius.lg), side: BorderSide(color: SutraColors.rule)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (final (i, f) in features.indexed) ...[
              if (i > 0) const Divider(height: 1, indent: 72, color: SutraColors.rule),
              FeatureRow(feature: f, isNew: !guide.hasTried(f.id), strings: strings),
            ],
          ],
        ),
      );
}

/// One feature: tap the row to open it, tap "?" to learn it first.
class FeatureRow extends ConsumerWidget {
  const FeatureRow({super.key, required this.feature, required this.isNew, required this.strings});
  final AppFeature feature;
  final bool isNew;
  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => openFeature(context, ref, feature),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
        child: Row(
          children: [
            FeatureIcon(feature: feature),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: Text(strings.tr(feature.title), style: text.titleMedium)),
                      if (isNew) ...[const SizedBox(width: 8), Stamp(strings.tr(GuideText.isNew), tone: Tone.due, size: 9)],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(strings.tr(feature.what), style: text.bodySmall),
                ],
              ),
            ),
            IconButton(
              tooltip: strings.tr(GuideText.howTo),
              onPressed: () => showFeatureGuide(context, feature),
              icon: const Icon(Icons.help_outline_rounded, color: SutraColors.neel),
            ),
          ],
        ),
      ),
    );
  }
}
