import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/l10n/app_strings.dart';
import '../../design/tokens.dart';
import '../../design/widgets/woven_nav_bar.dart';
import '../guide/presentation/guide_text.dart';
import 'reach.dart';

/// Router branch order: 0 home · 1 inventory · 2 voice (charkha) · 3 khata · 4 labour · 5 profile (from the avatar) · 6 all features.
/// The bar keeps four plain tabs; the team is one tap from home (roll call) and from "All".
const voiceBranch = 2;
const _tabBranches = [0, 1, 3, 6];
const _helperBranches = [0, 1];

const _navGoods = T('माल', 'Goods');

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    // helper (munim) mode: only Today and Goods, plus the charkha
    final helper = ref.watch(helperModeProvider);
    final branches = helper ? _helperBranches : _tabBranches;
    final tabIndex = branches.indexOf(shell.currentIndex);
    return Scaffold(
      body: ReachWatcher(
        child: Center(
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: SutraSpace.maxWidth), child: shell),
        ),
      ),
      bottomNavigationBar: WovenNavBar(
        items: [
          WovenNavItem(icon: Icons.wb_sunny_outlined, label: s.navHome),
          WovenNavItem(icon: Icons.inventory_2_outlined, label: s.tr(_navGoods)),
          if (!helper) WovenNavItem(icon: Icons.menu_book_outlined, label: s.navKhata),
          if (!helper) WovenNavItem(icon: Icons.apps_rounded, label: s.tr(GuideText.navAll)),
        ],
        currentIndex: tabIndex < 0 ? null : tabIndex,
        onSelect: (i) => shell.goBranch(branches[i], initialLocation: branches[i] == shell.currentIndex),
        onCharkha: () => shell.goBranch(voiceBranch),
        charkhaLabel: s.navVoice,
        charkhaActive: shell.currentIndex == voiceBranch,
      ),
    );
  }
}
