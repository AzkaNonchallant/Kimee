import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/json.dart';
import 'task.dart';

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => TaskRepository(ref.watch(apiProvider)),
);

class TaskRepository {
  TaskRepository(this._api);

  final ApiClient _api;

  Future<List<Task>> fetchAll() async {
    final raw = await _api.get('/tasks', {'view': 'all', 'per_page': 100});
    return _tasks(raw);
  }

  Future<List<Task>> fetchDashboardTasks() async {
    final raw = await _api.get('/tasks', {'view': 'all', 'per_page': 8});
    return _tasks(raw);
  }

  Future<void> complete(int id) => _api.post('/tasks/$id/complete');

  Future<void> quickAdd({required String title, DateTime? dueAt}) =>
      _api.post('/quick/todo', {
        'title': title.trim(),
        if (dueAt != null) 'due_at': dueAt.toIso8601String(),
      });

  List<Task> _tasks(dynamic raw) => asMapList(raw).map(Task.fromJson).toList();
}
