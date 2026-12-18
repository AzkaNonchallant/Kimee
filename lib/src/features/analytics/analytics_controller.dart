import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'analytics_models.dart';
import 'analytics_repository.dart';

final analyticsProvider = FutureProvider<AnalyticsReport>(
  (ref) async => ref.watch(analyticsRepositoryProvider).fetchReport(),
);
