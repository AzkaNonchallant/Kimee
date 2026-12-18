import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'calendar_models.dart';
import 'calendar_repository.dart';

final calendarEventsProvider =
    FutureProvider.family<List<CalendarEvent>, DateTime>(
      (ref, date) async =>
          ref.watch(calendarRepositoryProvider).fetchMonth(date),
    );
