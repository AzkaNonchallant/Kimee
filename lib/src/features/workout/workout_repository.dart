import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_client.dart';
import '../../core/api/json.dart';
import 'workout_models.dart';

final workoutRepositoryProvider = Provider<WorkoutRepository>(
  (ref) => WorkoutRepository(ref.watch(apiProvider)),
);

class WorkoutRepository {
  WorkoutRepository(this._api);

  final ApiClient _api;

  Future<List<WorkoutPlan>> fetchPlans() async => asMapList(
    await _api.get('/workout-plans', {
      'active': true,
      'per_page': 20,
      'include': 'days.movements',
    }),
  ).map(WorkoutPlan.fromJson).toList();

  Future<List<WorkoutSession>> fetchSessions() async =>
      asMapList(await _api.get('/workout-sessions', {'per_page': 20}))
          .map(WorkoutSession.fromJson)
          .toList();

  Future<List<Exercise>> fetchExercises() async =>
      asMapList(await _api.get('/exercises', {'active': true, 'per_page': 30}))
          .map(Exercise.fromJson)
          .toList();

  Future<void> startSession({required int dayId, required DateTime date}) =>
      _api.post('/workout-sessions', {
        'scheduled_date': DateFormat('yyyy-MM-dd').format(date),
        'exercise_program_day_id': dayId,
      });
}
