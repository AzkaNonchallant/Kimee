import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/json.dart';
import 'calendar_models.dart';

final calendarRepositoryProvider = Provider<CalendarRepository>(
  (ref) => CalendarRepository(ref.watch(apiProvider)),
);

class CalendarRepository {
  CalendarRepository(this._api);

  final ApiClient _api;

  Future<List<CalendarEvent>> fetchMonth(DateTime month) async {
    final raw = await _api.get('/calendar/events', {
      'view': 'month',
      'date':
          '${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}-${month.day.toString().padLeft(2, '0')}',
      'types[]': ['task', 'activity', 'workout', 'transaction'],
    });
    return asMapList(raw).map(CalendarEvent.fromJson).toList();
  }
}
