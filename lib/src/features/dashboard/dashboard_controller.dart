import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';

final dashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final raw = await ref.watch(apiProvider).get('/dashboard');
  return Map<String, dynamic>.from(raw as Map);
});

final dashboardTasksProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final raw = await ref.watch(apiProvider).get('/tasks', {
    'view': 'all',
    'per_page': 8,
  });
  return _items(raw);
});

final dashboardTransactionsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
      final raw = await ref.watch(apiProvider).get('/transactions', {
        'per_page': 6,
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
