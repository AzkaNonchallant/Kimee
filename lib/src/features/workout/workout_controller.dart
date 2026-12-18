import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../dashboard/dashboard_controller.dart';
import 'workout_models.dart';
import 'workout_repository.dart';

final workoutPlansProvider = FutureProvider<List<WorkoutPlan>>(
  (ref) async => ref.watch(workoutRepositoryProvider).fetchPlans(),
);

final workoutSessionsProvider = FutureProvider<List<WorkoutSession>>(
  (ref) async => ref.watch(workoutRepositoryProvider).fetchSessions(),
);

final exercisesProvider = FutureProvider<List<Exercise>>(
  (ref) async => ref.watch(workoutRepositoryProvider).fetchExercises(),
);

final workoutActionsProvider = Provider<WorkoutActions>(
  (ref) => WorkoutActions(ref),
);

class WorkoutActions {
  WorkoutActions(this._ref);

  final Ref _ref;

  Future<void> startSession({required int dayId}) async {
    await _ref
        .read(workoutRepositoryProvider)
        .startSession(dayId: dayId, date: DateTime.now());
    _ref.invalidate(workoutSessionsProvider);
    _ref.invalidate(dashboardProvider);
  }
}
