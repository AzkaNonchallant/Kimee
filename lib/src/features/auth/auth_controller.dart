import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';

final authProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final api = ref.watch(apiProvider);
  final token = await api.token;
  if (token == null) return null;
  try {
    final response = await api.get('/profile');
    final profile = response is Map ? (response['data'] ?? response) : null;
    if (profile is Map<String, dynamic>) return profile;
    if (profile is Map) return Map<String, dynamic>.from(profile);
    return null;
  } catch (_) {
    await api.clearToken();
    return null;
  }
});
