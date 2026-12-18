import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_models.dart';
import 'auth_repository.dart';

final authProvider = FutureProvider<UserProfile?>((ref) async {
  final repo = ref.watch(authRepositoryProvider);
  if (!await repo.hasSession()) return null;
  try {
    return await repo.fetchProfile();
  } catch (_) {
    await repo.clearToken();
    return null;
  }
});

final authActionsProvider = Provider<AuthActions>((ref) => AuthActions(ref));

class AuthActions {
  AuthActions(this._ref);

  final Ref _ref;

  Future<void> login({required String email, required String password}) async {
    await _ref
        .read(authRepositoryProvider)
        .login(email: email, password: password);
    _ref.invalidate(authProvider);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _ref
        .read(authRepositoryProvider)
        .register(
          name: name,
          email: email,
          password: password,
          passwordConfirmation: passwordConfirmation,
        );
    _ref.invalidate(authProvider);
  }

  Future<void> logout() async {
    await _ref.read(authRepositoryProvider).logout();
    _ref.invalidate(authProvider);
  }
}
