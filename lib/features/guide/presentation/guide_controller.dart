import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../auth/presentation/session_controller.dart';
import '../../shell/reach.dart';
import '../domain/feature_catalog.dart';

/// What this phone's user has already seen: the welcome tour, and which features they have opened.
/// Kept on the phone (not the account) because it is about learning the app, not about the business.
class GuideState {
  const GuideState({required this.tourSeen, required this.tried, required this.starterHidden});
  final bool tourSeen;
  final Set<String> tried;
  final bool starterHidden;

  bool hasTried(String id) => tried.contains(id);
}

class GuideController extends Notifier<GuideState> {
  static const _tour = 'sutra.guide.tourSeen';
  static const _tried = 'sutra.guide.tried';
  static const _starter = 'sutra.guide.starterHidden';

  @override
  GuideState build() {
    final prefs = ref.watch(sharedPrefsProvider);
    return GuideState(
      tourSeen: prefs.getBool(_tour) ?? false,
      tried: (prefs.getStringList(_tried) ?? const []).toSet(),
      starterHidden: prefs.getBool(_starter) ?? false,
    );
  }

  Future<void> finishTour() async {
    state = GuideState(tourSeen: true, tried: state.tried, starterHidden: state.starterHidden);
    await ref.read(sharedPrefsProvider).setBool(_tour, true);
  }

  Future<void> markTried(String id) async {
    if (state.tried.contains(id)) return;
    final tried = {...state.tried, id};
    state = GuideState(tourSeen: state.tourSeen, tried: tried, starterHidden: state.starterHidden);
    await ref.read(sharedPrefsProvider).setStringList(_tried, tried.toList());
  }

  Future<void> hideStarter() async {
    state = GuideState(tourSeen: state.tourSeen, tried: state.tried, starterHidden: true);
    await ref.read(sharedPrefsProvider).setBool(_starter, true);
  }
}

final guideProvider = NotifierProvider<GuideController, GuideState>(GuideController.new);

/// Who the feature list is for right now.
final featureAudienceProvider = Provider<FeatureAudience>((ref) {
  final p = ref.watch(meProvider)?.producer;
  return FeatureAudience(
    helper: ref.watch(helperModeProvider),
    trader: p?.isTrader ?? false,
    gstRegistered: p != null && p.gstScheme != 'UNREGISTERED',
    inCluster: p?.clusterName != null,
  );
});

/// Open a feature the same way from anywhere: tabs switch in place, tasks open on top (back returns).
void openFeature(BuildContext context, WidgetRef ref, AppFeature f) {
  ref.read(guideProvider.notifier).markTried(f.id);
  if (f.tab) {
    context.go(f.route);
  } else {
    context.push(f.route);
  }
}
