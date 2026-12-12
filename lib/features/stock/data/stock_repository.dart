import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/api_client.dart';
import '../domain/purchase_plan_models.dart';
import '../domain/stock_models.dart';

class HttpStockRepository implements StockRepository {
  HttpStockRepository(this._api);
  final ApiClient _api;

  @override
  Future<List<MaterialHealth>> materials() async {
    final j = await _api.get('/stock/materials');
    return (j['materials'] as List).map((e) => MaterialHealth.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<ProductStock>> products() async {
    final j = await _api.get('/stock/products');
    return (j['products'] as List).map((e) => ProductStock.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<ReorderResult> reorder(String materialId, double qty) async {
    final j = await _api.post('/stock/materials/$materialId/reorder', body: {'qty': qty}, idempotent: true);
    return ReorderResult.fromJson(j);
  }

  @override
  Future<PurchasePlan> purchasePlan() async => PurchasePlan.fromJson(await _api.get('/stock/purchase-plan'));

  /// The owner approved these quantities for one supplier.
  @override
  Future<PlanOrderResult> sendPlanOrder(String supplierId, Map<String, double> qtyByMaterial) async {
    final j = await _api.post('/stock/purchase-plan/$supplierId', idempotent: true, body: {
      'lines': [for (final e in qtyByMaterial.entries) {'materialId': e.key, 'qty': e.value}],
    });
    return PlanOrderResult(whatsappUrl: j['whatsappUrl'] as String, eta: j['eta'] as String);
  }
}

final stockRepositoryProvider = Provider<StockRepository>((ref) => HttpStockRepository(ref.watch(apiClientProvider)));
final purchasePlanProvider = FutureProvider.autoDispose<PurchasePlan>((ref) => ref.watch(stockRepositoryProvider).purchasePlan());

final materialsProvider = FutureProvider.autoDispose<List<MaterialHealth>>((ref) => ref.watch(stockRepositoryProvider).materials());
final productsProvider = FutureProvider.autoDispose<List<ProductStock>>((ref) => ref.watch(stockRepositoryProvider).products());
