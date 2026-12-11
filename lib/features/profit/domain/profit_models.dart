import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';

/// The cost heads a small business pays for, besides material and wages (K2).
enum ExpenseHead {
  rent('RENT', Icons.store_mall_directory_outlined, T('किराया', 'Rent')),
  electricity('ELECTRICITY', Icons.bolt_rounded, T('बिजली', 'Electricity')),
  transport('TRANSPORT', Icons.local_shipping_outlined, T('भाड़ा', 'Transport')),
  repair('REPAIR', Icons.build_outlined, T('मरम्मत', 'Repairs')),
  packing('PACKING', Icons.inventory_outlined, T('पैकिंग', 'Packing')),
  phone('PHONE', Icons.phone_android_rounded, T('फ़ोन', 'Phone')),
  interest('INTEREST', Icons.account_balance_outlined, T('ब्याज', 'Interest')),
  other('OTHER', Icons.more_horiz_rounded, T('अन्य', 'Other'));

  const ExpenseHead(this.code, this.icon, this.name);
  final String code;
  final IconData icon;
  final T name;

  static ExpenseHead of(String code) => values.firstWhere((h) => h.code == code, orElse: () => other);
}

class Expense {
  const Expense({required this.id, required this.head, required this.amount, required this.note, required this.paidOn, required this.byVoice});
  final String id;
  final ExpenseHead head;
  final double amount;
  final String? note;
  final DateTime paidOn;
  final bool byVoice;

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
        id: j['id'] as String,
        head: ExpenseHead.of(j['kind'] as String),
        amount: (j['amount'] as num).toDouble(),
        note: j['note'] as String?,
        paidOn: DateTime.parse(j['paidOn'] as String),
        byVoice: j['source'] == 'VOICE',
      );
}

class MonthKey {
  const MonthKey(this.key, this.label);
  final String key;
  final String label;
  factory MonthKey.fromJson(Map<String, dynamic> j) => MonthKey(j['key'] as String, j['label'] as String);
}

/// A month's profit: sales − material in what was sold − wages − running costs (K3).
class ProfitReport {
  const ProfitReport({
    required this.month,
    required this.months,
    required this.inProgress,
    required this.sales,
    required this.materials,
    required this.materialsBought,
    required this.traderBasis,
    required this.wages,
    required this.expenses,
    required this.expensesTotal,
    required this.profit,
    required this.marginPct,
    required this.previousLabel,
    required this.previousProfit,
    required this.profitChange,
  });

  final MonthKey month;
  final List<MonthKey> months;
  final bool inProgress;
  final double sales;
  final double materials;
  final double materialsBought;

  /// Traders keep no recipes, so their material line is what they bought.
  final bool traderBasis;
  final double wages;
  final List<(ExpenseHead, double)> expenses;
  final double expensesTotal;
  final double profit;
  final double? marginPct;
  final String previousLabel;
  final double previousProfit;
  final double? profitChange;

  bool get isLoss => profit < 0;

  factory ProfitReport.fromJson(Map<String, dynamic> j) {
    final prev = j['previous'] as Map<String, dynamic>;
    return ProfitReport(
      month: MonthKey.fromJson(j['month'] as Map<String, dynamic>),
      months: (j['months'] as List).map((e) => MonthKey.fromJson(e as Map<String, dynamic>)).toList(),
      inProgress: j['inProgress'] as bool,
      sales: (j['sales'] as num).toDouble(),
      materials: (j['materials'] as num).toDouble(),
      materialsBought: (j['materialsBought'] as num? ?? 0).toDouble(),
      traderBasis: j['materialBasis'] == 'BOUGHT',
      wages: (j['wages'] as num).toDouble(),
      expenses: [
        for (final e in (j['expenses'] as List).cast<Map<String, dynamic>>()) (ExpenseHead.of(e['kind'] as String), (e['amount'] as num).toDouble()),
      ],
      expensesTotal: (j['expensesTotal'] as num).toDouble(),
      profit: (j['profit'] as num).toDouble(),
      marginPct: (j['marginPct'] as num?)?.toDouble(),
      previousLabel: prev['label'] as String,
      previousProfit: (prev['profit'] as num).toDouble(),
      profitChange: ((j['change'] as Map<String, dynamic>)['profit'] as num?)?.toDouble(),
    );
  }
}

abstract interface class ProfitRepository {
  Future<ProfitReport> profit(String? month);
  Future<List<Expense>> expenses(String? month);
  Future<void> addExpense({required ExpenseHead head, required double amount, String? note, DateTime? paidOn});
  Future<void> removeExpense(String id);
}
