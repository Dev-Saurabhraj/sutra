/// A2: what to buy, grouped by supplier.
class PlanLine {
  const PlanLine({required this.materialId, required this.name, required this.nameHi, required this.unit, required this.qty, required this.rate, required this.daysLeft, required this.critical});
  final String materialId;
  final String name;
  final String nameHi;
  final String unit;
  final double qty;
  final double rate;
  final double? daysLeft;
  final bool critical;

  factory PlanLine.fromJson(Map<String, dynamic> j) => PlanLine(
        materialId: j['materialId'] as String,
        name: j['name'] as String,
        nameHi: j['nameHi'] as String,
        unit: j['unit'] as String,
        qty: (j['qty'] as num).toDouble(),
        rate: (j['rate'] as num).toDouble(),
        daysLeft: (j['daysLeft'] as num?)?.toDouble(),
        critical: j['status'] == 'CRITICAL',
      );
}

class SupplierPlan {
  const SupplierPlan({required this.supplierId, required this.supplierName, required this.leadTimeDays, required this.eta, required this.etaHi, required this.lines, required this.critical});
  final String supplierId;
  final String supplierName;
  final int leadTimeDays;
  final String eta;
  final String etaHi;
  final List<PlanLine> lines;
  final bool critical;

  factory SupplierPlan.fromJson(Map<String, dynamic> j) {
    final s = j['supplier'] as Map<String, dynamic>;
    return SupplierPlan(
      supplierId: s['id'] as String,
      supplierName: s['name'] as String,
      leadTimeDays: (s['leadTimeDays'] as num).toInt(),
      eta: j['eta'] as String,
      etaHi: j['etaHi'] as String,
      critical: j['critical'] as bool,
      lines: (j['lines'] as List).map((e) => PlanLine.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}

class PurchasePlan {
  const PurchasePlan({required this.suppliers, required this.withoutSupplier});
  final List<SupplierPlan> suppliers;
  final List<PlanLine> withoutSupplier;

  bool get isEmpty => suppliers.isEmpty && withoutSupplier.isEmpty;

  factory PurchasePlan.fromJson(Map<String, dynamic> j) => PurchasePlan(
        suppliers: (j['suppliers'] as List).map((e) => SupplierPlan.fromJson(e as Map<String, dynamic>)).toList(),
        withoutSupplier: (j['withoutSupplier'] as List).map((e) => PlanLine.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class PlanOrderResult {
  const PlanOrderResult({required this.whatsappUrl, required this.eta});
  final String whatsappUrl;
  final String eta;
}
