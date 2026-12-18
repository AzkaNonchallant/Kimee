import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/json.dart';
import 'analytics_models.dart';

final analyticsRepositoryProvider = Provider<AnalyticsRepository>(
  (ref) => AnalyticsRepository(ref.watch(apiProvider)),
);

class AnalyticsRepository {
  AnalyticsRepository(this._api);

  final ApiClient _api;

  Future<AnalyticsReport> fetchReport() async {
    final raw = await _api.get('/analytics');
    return AnalyticsReport.fromJson(asMap(raw));
  }
}
