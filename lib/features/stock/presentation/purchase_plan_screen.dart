import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/format/formatters.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/network/api_exception.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../../design/widgets/async_view.dart';
import '../../../design/widgets/form_bits.dart';
import '../../../design/widgets/stamp.dart';
import '../../guide/presentation/guide_sheet.dart';
import '../../home/data/home_repository.dart';
import '../../inventory/presentation/inventory_screen.dart';
import '../data/stock_repository.dart';
import '../domain/purchase_plan_models.dart';

abstract final class PlanText {
  static const title = T('क्या मँगवाना है?', 'What should I order?');
  static const intro = T('Sutra ने हर सप्लायर का ऑर्डर तैयार किया है। मात्रा देखें, बदलें, फिर भेजें।', 'Sutra has drafted one order per supplier. Check the quantities, change them if needed, then send.');
  static const allFine = T('सब माल ठीक है। अभी कुछ मँगवाने की ज़रूरत नहीं।', 'Everything is in stock. Nothing to order right now.');
  static const urgent = T('जल्दी', 'Urgent');
  static const daysLeft = T('दिन बचे', 'days left');
  static const arrives = T('पहुँचेगा', 'arrives');
  static const send = T('WhatsApp पर ऑर्डर भेजें', 'Send order on WhatsApp');
  static const sent = T('ऑर्डर तैयार है, WhatsApp में भेज दें', 'Order ready: send it in WhatsApp');
  static const noSupplier = T('इनका सप्लायर नहीं जुड़ा', 'No supplier added for these');
  static const addSupplier = T('सप्लायर जोड़ें', 'Add a supplier');
  static const total = T('कुल', 'Total');
}

/// A2: one draft order per supplier. The owner checks every line, can change or drop it, and sends.
/// Nothing goes out without that tap (AI drafts, people decide).
class PurchasePlanScreen extends ConsumerWidget {
  const PurchasePlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s.tr(PlanText.title)), actions: const [HelpButton('purchase-plan')]),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: SutraSpace.maxWidth),
            child: AsyncView<PurchasePlan>(
              value: ref.watch(purchasePlanProvider),
              strings: s,
              onRetry: () => ref.invalidate(purchasePlanProvider),
              data: (plan) => ListView(
                padding: SutraSpace.page,
                children: [
                  if (plan.isEmpty)
                    Padding(padding: const EdgeInsets.only(top: 40), child: Text(s.tr(PlanText.allFine), textAlign: TextAlign.center, style: SutraType.display(18)))
                  else
                    Text(s.tr(PlanText.intro), style: Theme.of(context).textTheme.bodyMedium),
                  for (final sp in plan.suppliers) ...[const SizedBox(height: 14), _SupplierCard(plan: sp, strings: s)],
                  if (plan.withoutSupplier.isNotEmpty) ...[const SizedBox(height: 14), _Orphans(lines: plan.withoutSupplier, strings: s)],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SupplierCard extends ConsumerStatefulWidget {
  const _SupplierCard({required this.plan, required this.strings});
  final SupplierPlan plan;
  final AppStrings strings;

  @override
  ConsumerState<_SupplierCard> createState() => _SupplierCardState();
}

class _SupplierCardState extends ConsumerState<_SupplierCard> {
  late final Map<String, double> _qty = {for (final l in widget.plan.lines) l.materialId: l.qty};
  bool _busy = false;

  double get _total => widget.plan.lines.fold(0, (a, l) => a + (_qty[l.materialId] ?? 0) * l.rate);
  double _step(double v) => v >= 50 ? 5 : (v >= 5 ? 1 : 0.5);

  Future<void> _send() async {
    final s = widget.strings;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final r = await ref.read(stockRepositoryProvider).sendPlanOrder(widget.plan.supplierId, {for (final e in _qty.entries) if (e.value > 0) e.key: e.value});
      await ref.read(linkLauncherProvider).open(r.whatsappUrl);
      ref
        ..invalidate(purchasePlanProvider)
        ..invalidate(homeProvider)
        ..invalidate(materialsProvider);
      messenger.showSnackBar(SnackBar(content: Text(s.tr(PlanText.sent))));
    } catch (e) {
      final err = ApiException.from(e);
      messenger.showSnackBar(SnackBar(content: Text(s.isHindi ? (err.messageHi ?? err.message) : err.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final p = widget.plan;
    final text = Theme.of(context).textTheme;
    return Material(
      color: SutraColors.card,
      shape: RoundedRectangleBorder(borderRadius: const BorderRadius.all(SutraRadius.lg), side: BorderSide(color: p.critical ? SutraColors.kumkum : SutraColors.rule)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.local_shipping_outlined, color: SutraColors.neel),
                const SizedBox(width: 8),
                Expanded(child: Text(p.supplierName, style: SutraType.display(18))),
                if (p.critical) Stamp(s.tr(PlanText.urgent), tone: Tone.critical, size: 10),
              ],
            ),
            Text('${s.tr(PlanText.arrives)} ${s.pick(p.etaHi, p.eta)}', style: text.bodySmall),
            const Divider(height: 20),
            for (final l in p.lines) ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.pick(l.nameHi, l.name), style: text.titleSmall),
                        Text(
                          [if (l.daysLeft != null) '${l.daysLeft!.round()} ${s.tr(PlanText.daysLeft)}', '${Fmt.inr(l.rate)}/${l.unit}'].join(' · '),
                          style: text.bodySmall?.copyWith(color: l.critical ? SutraColors.kumkum : null),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              QtyStepper(value: _qty[l.materialId] ?? 0, unit: l.unit, step: _step(_qty[l.materialId] ?? 0), onChanged: (v) => setState(() => _qty[l.materialId] = v)),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Text(s.tr(PlanText.total), style: text.titleSmall),
                const Spacer(),
                Text(Fmt.inr(_total), style: SutraType.figure(20, color: SutraColors.sindoor)),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: SutraColors.neel),
              onPressed: _busy || _total <= 0 ? null : _send,
              icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.send_rounded),
              label: Text(s.tr(PlanText.send)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Orphans extends ConsumerWidget {
  const _Orphans({required this.lines, required this.strings});
  final List<PlanLine> lines;
  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = strings;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(color: SutraColors.haldiWash, borderRadius: BorderRadius.all(SutraRadius.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.tr(PlanText.noSupplier), style: SutraType.display(16, color: SutraColors.haldiDeep)),
          const SizedBox(height: 6),
          Text(lines.map((l) => s.pick(l.nameHi, l.name)).join(', ')),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                ref.read(selectedStationProvider.notifier).state = Station.supplier;
                context.go('/inventory');
              },
              icon: const Icon(Icons.add_rounded),
              label: Text(s.tr(PlanText.addSupplier)),
            ),
          ),
        ],
      ),
    );
  }
}
