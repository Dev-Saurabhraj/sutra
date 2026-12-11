import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/network/api_client.dart';
import '../../design/tokens.dart';
import '../../design/typography.dart';
import '../../design/widgets/async_view.dart';
import '../../design/widgets/bits.dart';
import '../../design/widgets/parchi.dart';
import '../guide/presentation/guide_sheet.dart';

// A1: the morning summary. Small enough that domain, data and screen share one file.

class BriefLine {
  const BriefLine({required this.kind, required this.text, required this.route});
  final String kind;
  final T text;
  final String route;
}

class MorningBrief {
  const MorningBrief({required this.text, required this.lines, required this.shareUrl});
  final T text;
  final List<BriefLine> lines;
  final T shareUrl;

  factory MorningBrief.fromJson(Map<String, dynamic> j) {
    final share = j['shareUrl'] as Map<String, dynamic>;
    return MorningBrief(
      text: T(j['hi'] as String, j['en'] as String),
      shareUrl: T(share['hi'] as String, share['en'] as String),
      lines: [
        for (final l in (j['lines'] as List).cast<Map<String, dynamic>>())
          BriefLine(kind: l['kind'] as String, text: T(l['hi'] as String, l['en'] as String), route: l['route'] as String),
      ],
    );
  }
}

Future<MorningBrief> _load(ApiClient api) async => MorningBrief.fromJson(await api.get('/brief'));
final briefProvider = FutureProvider.autoDispose<MorningBrief>((ref) => _load(ref.watch(apiClientProvider)));

const _title = T('सुबह का हिसाब', 'Morning summary');
const _share = T('WhatsApp पर भेजें', 'Share on WhatsApp');
const _tabs = {'/inventory', '/khata', '/labour'};

class BriefScreen extends ConsumerWidget {
  const BriefScreen({super.key});

  IconData _icon(String kind) => switch (kind) {
        'SALES' => Icons.trending_up_rounded,
        'COSTS' => Icons.receipt_outlined,
        'ORDERS' => Icons.shopping_bag_outlined,
        'COLLECT' => Icons.south_west_rounded,
        'STOCK' => Icons.inventory_2_outlined,
        'WAGES' => Icons.groups_2_outlined,
        _ => Icons.savings_outlined,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s.tr(_title)), actions: const [HelpButton('brief')]),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: SutraSpace.maxWidth),
            child: AsyncView<MorningBrief>(
              value: ref.watch(briefProvider),
              strings: s,
              onRetry: () => ref.invalidate(briefProvider),
              data: (b) => ListView(
                padding: SutraSpace.page,
                children: [
                  Parchi(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(s.tr(_title), style: SutraType.display(22)),
                        const SizedBox(height: 10),
                        for (final l in b.lines)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            minTileHeight: SutraSpace.minTouch + 8,
                            leading: Icon(_icon(l.kind), color: SutraColors.neel),
                            title: Text(s.tr(l.text), style: Theme.of(context).textTheme.bodyLarge),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _tabs.contains(l.route) ? context.go(l.route) : context.push(l.route),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ListenChip(label: s.listen, onTap: () => ref.read(speakerProvider).say(s.tr(b.text), hindi: s.isHindi)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: SutraColors.neel),
                          onPressed: () => ref.read(linkLauncherProvider).open(s.tr(b.shareUrl)),
                          icon: const Icon(Icons.share_rounded),
                          label: Text(s.tr(_share)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
