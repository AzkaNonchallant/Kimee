import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';

final profileProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final raw = await ref.watch(apiProvider).get('/profile');
  final data = raw is Map ? raw['data'] : null;
  return Map<String, dynamic>.from(data as Map);
});

final settingsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final raw = await ref.watch(apiProvider).get('/settings');
  final data = raw is Map ? raw['data'] : null;
  return Map<String, dynamic>.from(data as Map);
});

final analyticsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final raw = await ref.watch(apiProvider).get('/analytics');
  final data = raw is Map ? raw['data'] : null;
  if (data is! Map) return {};
  return Map<String, dynamic>.from(data);
});

final notificationsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final raw = await ref.watch(apiProvider).get('/notifications', {
    'per_page': 20,
  });
  if (raw is! Map || raw['data'] is! List) return [];
  return (raw['data'] as List)
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
});
