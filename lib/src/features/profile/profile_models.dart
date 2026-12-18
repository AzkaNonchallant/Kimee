import '../../core/api/json.dart';

class AppSettings {
  const AppSettings({
    required this.todoReminders,
    required this.workoutReminders,
    required this.activityReminders,
    required this.dailySummary,
    required this.importPending,
    required this.pushEnabled,
    required this.dailySummaryTime,
  });

  final bool todoReminders;
  final bool workoutReminders;
  final bool activityReminders;
  final bool dailySummary;
  final bool importPending;
  final bool pushEnabled;
  final String dailySummaryTime;

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    todoReminders: asBool(json['todo_reminders']),
    workoutReminders: asBool(json['workout_reminders']),
    activityReminders: asBool(json['activity_reminders']),
    dailySummary: asBool(json['daily_summary']),
    importPending: asBool(json['import_pending']),
    pushEnabled: asBool(json['push_enabled']),
    dailySummaryTime: asString(json['daily_summary_time'], '20:00'),
  );
}

class NotificationItem {
  const NotificationItem({
    this.id,
    this.title,
    this.body,
    this.kind,
    this.readAt,
  });

  final int? id;
  final String? title;
  final String? body;
  final String? kind;
  final DateTime? readAt;

  bool get isUnread => readAt == null;

  factory NotificationItem.fromJson(Map<String, dynamic> json) =>
      NotificationItem(
        id: asIntOrNull(json['id']),
        title: asStringOrNull(json['title']),
        body: asStringOrNull(json['body']),
        kind: asStringOrNull(json['kind']),
        readAt: asDate(json['read_at']),
      );
}
