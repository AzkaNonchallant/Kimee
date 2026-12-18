import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../auth/auth_models.dart';
import '../auth/auth_repository.dart';
import 'profile_models.dart';
import 'profile_repository.dart';

final profileProvider = FutureProvider<UserProfile>(
  (ref) async => ref.watch(authRepositoryProvider).fetchProfile(),
);

final settingsProvider = FutureProvider<AppSettings>(
  (ref) async => ref.watch(profileRepositoryProvider).fetchSettings(),
);

final notificationsProvider = FutureProvider<List<NotificationItem>>(
  (ref) async => ref.watch(profileRepositoryProvider).fetchNotifications(),
);

final profileActionsProvider = Provider<ProfileActions>(
  (ref) => ProfileActions(ref),
);

class ProfileActions {
  ProfileActions(this._ref);

  final Ref _ref;

  Future<void> updateName(String name) async {
    await _ref.read(authRepositoryProvider).updateProfile(name: name);
    _ref.invalidate(profileProvider);
    _ref.invalidate(authProvider);
  }

  Future<void> updateSettings(Map<String, dynamic> patch) async {
    await _ref.read(profileRepositoryProvider).updateSettings(patch);
    _ref.invalidate(settingsProvider);
  }

  Future<void> markNotificationRead(int id) async {
    await _ref.read(profileRepositoryProvider).markNotificationRead(id);
    _ref.invalidate(notificationsProvider);
  }

  Future<void> markAllNotificationsRead() async {
    await _ref.read(profileRepositoryProvider).markAllNotificationsRead();
    _ref.invalidate(notificationsProvider);
  }

  Future<void> logout() => _ref.read(authActionsProvider).logout();
}
