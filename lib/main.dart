import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/app.dart';
import 'src/core/api/api_client.dart';
import 'src/core/theme/app_theme.dart';
import 'src/features/auth/auth_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: LifeTrackApp()));
}

class LifeTrackApp extends ConsumerWidget {
  const LifeTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    return MaterialApp(
      title: 'LIFETRACK',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: auth.when(
        loading: () => const _StartupScreen(),
        error: (_, __) => const AppBootstrapScreen(),
        data: (session) =>
            session == null ? const AppBootstrapScreen() : const AppShell(),
      ),
    );
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
