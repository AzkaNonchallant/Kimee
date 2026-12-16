import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';

final calendarEventsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, DateTime>((
      ref,
      date,
    ) async {
      final raw = await ref.watch(apiProvider).get('/calendar/events', {
        'view': 'month',
        'date':
            '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        'types[]': ['task', 'activity', 'workout', 'transaction'],
      });
      if (raw is! Map || raw['data'] is! List) return [];
      return (raw['data'] as List)
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    });
