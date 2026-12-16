import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';

final workoutPlansProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final raw = await ref.watch(apiProvider).get('/workout-plans', {
    'active': true,
    'per_page': 20,
    'include': 'days.movements',
  });
  return _items(raw);
});

final workoutSessionsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final raw = await ref.watch(apiProvider).get('/workout-sessions', {
    'per_page': 20,
  });
  return _items(raw);
});

final exercisesProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final raw = await ref.watch(apiProvider).get('/exercises', {
    'active': true,
    'per_page': 30,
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
