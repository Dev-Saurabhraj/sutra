import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../design/art/thread_meter.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../domain/feature_catalog.dart';
import 'guide_controller.dart';
import 'guide_sheet.dart';
import 'guide_text.dart';

/// "Learn these 5 first": a short checklist at the top of "All" for a new user. Each row opens the feature's
/// how-to; it ticks itself once the feature has been opened. Hides itself when done (or when asked).
class StarterCard extends ConsumerWidget {
  const StarterCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final guide = ref.watch(guideProvider);
    final audience = ref.watch(featureAudienceProvider);
    if (guide.starterHidden || audience.helper) return const SizedBox.shrink();
    final items = [
      for (final id in FeatureCatalog.starter) ?FeatureCatalog.byId(id),
    ].where((f) => f.offeredTo(audience)).toList();
    final done = items.where((f) => guide.hasTried(f.id)).length;
    final text = Theme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(color: SutraColors.neelWash, borderRadius: BorderRadius.all(SutraRadius.lg)),
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.tr(done == items.length ? GuideText.starterDone : GuideText.starter), style: SutraType.display(18, color: SutraColors.neelDeep)),
                    if (done < items.length) Text(s.tr(GuideText.starterSub), style: text.bodySmall),
                  ],
                ),
              ),
              TextButton(onPressed: () => ref.read(guideProvider.notifier).hideStarter(), child: Text(s.tr(GuideText.hide))),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 8, 8, 4),
            child: WovenBar(value: items.isEmpty ? 1 : done / items.length, color: SutraColors.neel),
          ),
          for (final f in items)
            ListTile(
              contentPadding: const EdgeInsets.only(right: 4),
              minTileHeight: SutraSpace.minTouch + 4,
              leading: Icon(
                guide.hasTried(f.id) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                color: guide.hasTried(f.id) ? SutraColors.neel : SutraColors.inkSoft,
              ),
              title: Text(
                s.tr(f.title),
                style: text.titleSmall?.copyWith(
                  decoration: guide.hasTried(f.id) ? TextDecoration.lineThrough : null,
                  color: guide.hasTried(f.id) ? SutraColors.inkSoft : SutraColors.ink,
                ),
              ),
              trailing: Icon(f.icon, color: f.group.color),
              onTap: () => showFeatureGuide(context, f),
            ),
        ],
      ),
    );
  }
}
