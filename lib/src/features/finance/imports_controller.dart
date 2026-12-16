import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';

final transactionImportsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final response = await ref.watch(apiProvider).get('/transaction-imports', {
    'per_page': 50,
  });
  if (response is! Map || response['data'] is! List) return [];
  return (response['data'] as List)
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
});

final importWalletsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final response = await ref.watch(apiProvider).get('/wallets', {
    'active_only': true,
  });
  if (response is! Map || response['data'] is! List) return [];
  return (response['data'] as List)
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
});

final importCategoriesProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final response = await ref.watch(apiProvider).get('/finance-categories', {
    'active_only': true,
  });
  if (response is! Map || response['data'] is! List) return [];
  return (response['data'] as List)
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
});
