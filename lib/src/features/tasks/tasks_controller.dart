import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../calendar/calendar_controller.dart';
import '../dashboard/dashboard_controller.dart';
import 'task.dart';
import 'task_repository.dart';

final allTasksProvider = FutureProvider<List<Task>>(
  (ref) async => ref.watch(taskRepositoryProvider).fetchAll(),
);

final taskActionsProvider = Provider<TaskActions>((ref) => TaskActions(ref));

class TaskActions {
  TaskActions(this._ref);

  final Ref _ref;

  Future<void> complete(int id) async {
    await _ref.read(taskRepositoryProvider).complete(id);
    _refresh();
  }

  Future<void> quickAdd(String title, {DateTime? dueAt}) async {
    await _ref
        .read(taskRepositoryProvider)
        .quickAdd(title: title, dueAt: dueAt);
    _refresh();
  }

  void _refresh() {
    _ref.invalidate(allTasksProvider);
    _ref.invalidate(dashboardTasksProvider);
    _ref.invalidate(dashboardProvider);
    _ref.invalidate(calendarEventsProvider);
  }
}
