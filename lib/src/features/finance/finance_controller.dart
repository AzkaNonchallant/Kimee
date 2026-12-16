import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';

final walletsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final raw = await ref.watch(apiProvider).get('/wallets');
  return _items(raw);
});

final transactionsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final raw = await ref.watch(apiProvider).get('/transactions', {
    'per_page': 30,
  });
  return _items(raw);
});

final financeCategoriesProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final raw = await ref.watch(apiProvider).get('/finance-categories', {
    'active_only': true,
  });
  return _items(raw);
});

List<Map<String, dynamic>> _items(dynamic value) {
  if (value is! Map || value['data'] is! List) return [];
  return (value['data'] as List)
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
}
