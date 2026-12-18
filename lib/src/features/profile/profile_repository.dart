import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/json.dart';
import 'profile_models.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(apiProvider)),
);

class ProfileRepository {
  ProfileRepository(this._api);

  final ApiClient _api;

  Future<AppSettings> fetchSettings() async {
    final raw = await _api.get('/settings');
    return AppSettings.fromJson(asMap(raw is Map ? raw['data'] : null));
  }

  Future<void> updateSettings(Map<String, dynamic> patch) =>
      _api.patch('/settings', patch);

  Future<List<NotificationItem>> fetchNotifications() async =>
      asMapList(await _api.get('/notifications', {'per_page': 20}))
          .map(NotificationItem.fromJson)
          .toList();

  Future<void> markNotificationRead(int id) =>
      _api.post('/notifications/$id/read');

  Future<void> markAllNotificationsRead() =>
      _api.post('/notifications/read-all');
}
