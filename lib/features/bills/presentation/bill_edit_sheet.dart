import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/format/formatters.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design/tokens.dart';
import '../../../design/typography.dart';
import '../../../design/widgets/form_bits.dart';
import '../../../design/widgets/sheet_form.dart';
import '../domain/bill_models.dart';
import 'bill_controller.dart';
import 'bill_text.dart';

/// Correct what was read off the bill (a misread figure, a GSTIN, a missing line). Nothing is saved to the
/// books here: the corrected bill goes back to the draft, where the server has checked it again.
Future<void> showBillEditSheet(BuildContext context, BillDraft draft, List<String?> choices) =>
    showSutraSheet<void>(context, _BillEditSheet(draft: draft, choices: choices));

String _num(double v) {
  if (v == v.roundToDouble()) return v.toInt().toString();
  return v.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');
}

double? _parse(String s) => double.tryParse(s.replaceAll(',', '').trim());

class _Line {
  _Line(BillLine l, this.materialId)
      : hsn = l.hsn,
        description = TextEditingController(text: l.description),
        qty = TextEditingController(text: _num(l.qty)),
        unit = TextEditingController(text: l.unit),
        rate = TextEditingController(text: _num(l.rate));

  _Line.blank(String unitGuess)
      : hsn = '',
        materialId = '',
        description = TextEditingController(),
        qty = TextEditingController(),
        unit = TextEditingController(text: unitGuess),
        rate = TextEditingController();

  final String hsn;
  final String materialId;
  final TextEditingController description, qty, unit, rate;

  double get amount => (_parse(qty.text) ?? 0) * (_parse(rate.text) ?? 0);

  BillLine toLine() => BillLine(
        description: description.text.trim(),
        hsn: hsn,
        qty: _parse(qty.text) ?? 0,
        unit: unit.text.trim(),
        rate: _parse(rate.text) ?? 0,
        materialId: materialId,
      );

  void dispose() {
    for (final c in [description, qty, unit, rate]) {
      c.dispose();
    }
  }
}

class _BillEditSheet extends ConsumerStatefulWidget {
  const _BillEditSheet({required this.draft, required this.choices});
  final BillDraft draft;
  final List<String?> choices;

  @override
  ConsumerState<_BillEditSheet> createState() => _BillEditSheetState();
}

class _BillEditSheetState extends ConsumerState<_BillEditSheet> {
  late final _supplier = TextEditingController(text: widget.draft.supplierName);
  late final _gstin = TextEditingController(text: widget.draft.supplierGstin);
  late final _billNo = TextEditingController(text: widget.draft.billNo);
  late String _date = widget.draft.billDate;
  late final _lines = [for (final (i, l) in widget.draft.lines.indexed) _Line(l, widget.choices[i] ?? '')];
  late final _taxable = TextEditingController(text: _num(widget.draft.taxable));
  late final _cgst = TextEditingController(text: _num(widget.draft.cgst));
  late final _sgst = TextEditingController(text: _num(widget.draft.sgst));
  late final _igst = TextEditingController(text: _num(widget.draft.igst));
  late final _total = TextEditingController(text: _num(widget.draft.total));

  /// Inter-state bills carry IGST; local ones CGST + SGST. Show the fields the bill has.
  late final bool _interState = widget.draft.igst > 0;

  @override
  void dispose() {
    for (final c in [_supplier, _gstin, _billNo, _taxable, _cgst, _sgst, _igst, _total]) {
      c.dispose();
    }
    for (final l in _lines) {
      l.dispose();
    }
    super.dispose();
  }

  bool get _valid =>
      _supplier.text.trim().isNotEmpty &&
      _lines.every((l) => l.description.text.trim().isNotEmpty && (_parse(l.qty.text) ?? 0) > 0 && _parse(l.rate.text) != null) &&
      [_taxable, _cgst, _sgst, _igst, _total].every((c) => _parse(c.text) != null);

  /// Taxable = the lines added up; tax keeps the bill's own rate; total = taxable + tax.
  void _fillFromLines() {
    final d = widget.draft;
    final taxable = _lines.fold<double>(0, (a, l) => a + l.amount);
    final rate = d.taxable > 0 ? (d.cgst + d.sgst + d.igst) / d.taxable : 0.0;
    final tax = double.parse((taxable * rate).toStringAsFixed(2));
    setState(() {
      _taxable.text = _num(taxable);
      if (_interState) {
        _igst.text = _num(tax);
      } else {
        _cgst.text = _num(double.parse((tax / 2).toStringAsFixed(2)));
        _sgst.text = _cgst.text;
      }
      _total.text = _num(taxable + (_parse(_cgst.text) ?? 0) + (_parse(_sgst.text) ?? 0) + (_parse(_igst.text) ?? 0));
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(_date) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(2017, 7), // GST began
      lastDate: now,
    );
    if (picked != null) setState(() => _date = picked.toIso8601String().substring(0, 10));
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final text = Theme.of(context).textTheme;
    return SheetForm(
      title: s.tr(BillText.correctTitle),
      subtitle: s.tr(BillText.correctSub),
      saveLabel: s.tr(BillText.checkAndKeep),
      canSave: _valid,
      onSave: () async {
        await ref.read(billControllerProvider.notifier).revise(widget.draft.toBill(
              supplierName: _supplier.text.trim(),
              supplierGstin: _gstin.text.trim().toUpperCase(),
              billNo: _billNo.text.trim(),
              billDate: _date,
              lines: [for (final l in _lines) l.toLine()],
              taxable: _parse(_taxable.text),
              cgst: _parse(_cgst.text),
              sgst: _parse(_sgst.text),
              igst: _parse(_igst.text),
              total: _parse(_total.text),
            ));
        return null;
      },
      children: [
        _field(_supplier, s.tr(BillText.supplier)),
        Row(
          children: [
            Expanded(flex: 3, child: _field(_gstin, 'GSTIN', caps: true, figure: true)),
            const SizedBox(width: 10),
            Expanded(flex: 2, child: _field(_billNo, s.tr(BillText.billNo))),
          ],
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: _pickDate,
          child: InputDecorator(
            decoration: InputDecoration(labelText: s.tr(BillText.date), suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20)),
            child: Text(_date, style: SutraType.figure(16)),
          ),
        ),
        const SizedBox(height: 16),
        Text(s.tr(BillText.items), style: text.titleSmall),
        for (final (i, l) in _lines.indexed) _lineCard(s, i, l),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _lines.add(_Line.blank(_lines.isEmpty ? 'kg' : _lines.last.unit.text))),
            icon: const Icon(Icons.add_rounded),
            label: Text(s.tr(BillText.addLine)),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: Text(s.tr(BillText.taxable), style: text.titleSmall)),
            TextButton(onPressed: _lines.isEmpty ? null : _fillFromLines, child: Text(s.tr(BillText.fromLines))),
          ],
        ),
        _money(_taxable, s.tr(BillText.taxable)),
        if (_interState)
          _money(_igst, 'IGST')
        else
          Row(
            children: [
              Expanded(child: _money(_cgst, 'CGST')),
              const SizedBox(width: 10),
              Expanded(child: _money(_sgst, 'SGST')),
            ],
          ),
        _money(_total, s.tr(BillText.total), big: true),
      ],
    );
  }

  Widget _lineCard(AppStrings s, int i, _Line l) => Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 10),
        decoration: const BoxDecoration(color: SutraColors.paper, borderRadius: BorderRadius.all(SutraRadius.sm)),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _field(l.description, s.tr(BillText.item))),
                IconButton(
                  tooltip: s.tr(BillText.removeLine),
                  onPressed: () => setState(() => _lines.removeAt(i).dispose()),
                  icon: const Icon(Icons.close_rounded, color: SutraColors.inkSoft),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Row(
                children: [
                  Expanded(flex: 3, child: _number(l.qty, s.tr(BillText.qty))),
                  const SizedBox(width: 8),
                  Expanded(flex: 2, child: _field(l.unit, s.tr(BillText.unit))),
                  const SizedBox(width: 8),
                  Expanded(flex: 4, child: _number(l.rate, s.tr(BillText.rate), prefix: '₹')),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 8),
              child: Align(alignment: Alignment.centerRight, child: Text('= ${Fmt.inr(l.amount)}', style: SutraType.figure(14, color: SutraColors.inkSoft))),
            ),
          ],
        ),
      );

  Widget _field(TextEditingController c, String label, {bool caps = false, bool figure = false}) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: TextField(
          controller: c,
          textCapitalization: caps ? TextCapitalization.characters : TextCapitalization.sentences,
          style: figure ? SutraType.figure(15).copyWith(letterSpacing: 1) : null,
          decoration: InputDecoration(labelText: label, isDense: true),
          onChanged: (_) => setState(() {}),
        ),
      );

  Widget _number(TextEditingController c, String label, {String? prefix}) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
          style: SutraType.figure(16),
          decoration: InputDecoration(labelText: label, prefixText: prefix, isDense: true),
          onChanged: (_) => setState(() {}),
        ),
      );

  Widget _money(TextEditingController c, String label, {bool big = false}) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
          style: SutraType.figure(big ? 20 : 16),
          decoration: InputDecoration(labelText: label, prefixText: '₹ ', isDense: true),
          onChanged: (_) => setState(() {}),
        ),
      );
}
