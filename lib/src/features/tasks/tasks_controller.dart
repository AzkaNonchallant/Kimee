import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';

final allTasksProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final raw = await ref.watch(apiProvider).get('/tasks', {
    'view': 'all',
    'per_page': 100,
  });
  if (raw is! Map || raw['data'] is! List) return [];
  return (raw['data'] as List)
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
});
