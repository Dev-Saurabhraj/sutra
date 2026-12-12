import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../orders/data/order_repository.dart';
import '../../orders/domain/order_models.dart';

/// The open orders, for today's jobs on home: new requests first, then running ones, newest first.
final homeOrdersProvider = FutureProvider.autoDispose<List<Order>>((ref) async {
  final repo = ref.watch(orderRepositoryProvider);
  final boxes = await Future.wait([repo.inbox(OrderTab.fresh), repo.inbox(OrderTab.active)]);
  final fresh = [...boxes[0].orders]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final active = [...boxes[1].orders]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return [...fresh, ...active];
});
