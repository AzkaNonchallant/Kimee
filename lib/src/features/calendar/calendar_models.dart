import '../../core/api/json.dart';

class CalendarEvent {
  const CalendarEvent({
    required this.title,
    required this.type,
    this.status,
    this.date,
    this.startsAt,
  });

  final String title;
  final String type;
  final String? status;
  final DateTime? date;
  final DateTime? startsAt;

  factory CalendarEvent.fromJson(Map<String, dynamic> json) => CalendarEvent(
    title: asString(json['title']),
    type: asString(json['type']),
    status: asStringOrNull(json['status']),
    date: asDate(json['date']),
    startsAt: asDate(json['starts_at']),
  );
}
