// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kime_fe/main.dart';
import 'package:kime_fe/src/features/auth/auth_controller.dart';

void main() {
  testWidgets('app opens the LIFETRACK sign-in shell', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authProvider.overrideWith((ref) async => null)],
        child: const LifeTrackApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('LIFETRACK'), findsOneWidget);
    expect(find.text('Masuk ke akun'), findsOneWidget);
  });
}
