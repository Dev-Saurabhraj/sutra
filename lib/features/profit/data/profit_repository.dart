import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/api_client.dart';
import '../domain/profit_models.dart';

String _day(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class HttpProfitRepository implements ProfitRepository {
  HttpProfitRepository(this._api);
  final ApiClient _api;

  @override
  Future<ProfitReport> profit(String? month) async => ProfitReport.fromJson(await _api.get('/profit', query: {'month': ?month}));

  @override
  Future<List<Expense>> expenses(String? month) async {
    final j = await _api.get('/expenses', query: {'month': ?month});
    return (j['expenses'] as List).map((e) => Expense.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> addExpense({required ExpenseHead head, required double amount, String? note, DateTime? paidOn}) => _api.postQueueable('/expenses', body: {
        'kind': head.code,
        'amount': amount,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        if (paidOn != null) 'paidOn': _day(paidOn),
      });

  @override
  Future<void> removeExpense(String id) => _api.delete('/expenses/$id');
}

final profitRepositoryProvider = Provider<ProfitRepository>((ref) => HttpProfitRepository(ref.watch(apiClientProvider)));

/// The month on screen; null = this month.
final profitMonthProvider = StateProvider.autoDispose<String?>((_) => null);
final profitProvider = FutureProvider.autoDispose<ProfitReport>((ref) => ref.watch(profitRepositoryProvider).profit(ref.watch(profitMonthProvider)));
final expensesProvider = FutureProvider.autoDispose<List<Expense>>((ref) => ref.watch(profitRepositoryProvider).expenses(ref.watch(profitMonthProvider)));
