import '../../core/api/json.dart';

class Task {
  const Task({
    this.id,
    required this.title,
    required this.status,
    this.description,
    this.priority,
    this.dueAt,
    this.startsAt,
    this.categoryName,
  });

  final int? id;
  final String title;
  final String status;
  final String? description;
  final String? priority;
  final DateTime? dueAt;
  final DateTime? startsAt;
  final String? categoryName;

  bool get isCompleted => status == 'completed';
  DateTime? get scheduledAt => dueAt ?? startsAt;

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: asIntOrNull(json['id']),
    title: asString(json['title']),
    status: asString(json['status'], 'pending'),
    description: asStringOrNull(json['description']),
    priority: asStringOrNull(json['priority']),
    dueAt: asDate(json['due_at']),
    startsAt: asDate(json['starts_at']),
    categoryName: _categoryName(json['category']),
  );
}

String? _categoryName(dynamic value) {
  if (value is Map) return asStringOrNull(value['name']);
  return asStringOrNull(value);
}
