import '../../core/api/json.dart';

class WorkoutPlan {
  const WorkoutPlan({
    this.id,
    required this.name,
    this.description,
    required this.days,
  });

  final int? id;
  final String name;
  final String? description;
  final List<WorkoutDay> days;

  int get movementCount => days.fold(0, (sum, day) => sum + day.movementCount);

  factory WorkoutPlan.fromJson(Map<String, dynamic> json) => WorkoutPlan(
    id: asIntOrNull(json['id']),
    name: asString(json['name']),
    description: asStringOrNull(json['description']),
    days: asMapList(json['days']).map(WorkoutDay.fromJson).toList(),
  );
}

class WorkoutDay {
  const WorkoutDay({
    this.id,
    required this.dayName,
    required this.dayType,
    this.movementCount = 0,
  });

  final int? id;
  final String dayName;
  final String dayType;
  final int movementCount;

  bool get isRest => dayType == 'rest';

  factory WorkoutDay.fromJson(Map<String, dynamic> json) => WorkoutDay(
    id: asIntOrNull(json['id']),
    dayName: asString(json['day_name']),
    dayType: asString(json['day_type']),
    movementCount: asMapList(json['movements']).length,
  );
}

class WorkoutSession {
  const WorkoutSession({
    this.id,
    required this.sessionName,
    required this.status,
    this.scheduledDate,
    this.scheduledTime,
    this.movementCount = 0,
  });

  final int? id;
  final String sessionName;
  final String status;
  final DateTime? scheduledDate;
  final String? scheduledTime;
  final int movementCount;

  String? get timeLabel {
    final value = scheduledTime;
    if (value == null || value.isEmpty) return null;
    return value.length >= 5 ? value.substring(0, 5) : value;
  }

  factory WorkoutSession.fromJson(Map<String, dynamic> json) => WorkoutSession(
    id: asIntOrNull(json['id']),
    sessionName: asString(json['session_name'], 'Latihan'),
    status: asString(json['status'], 'scheduled'),
    scheduledDate: asDate(json['scheduled_date']),
    scheduledTime: asStringOrNull(json['scheduled_time']),
    movementCount: asMapList(json['movements']).length,
  );
}

class Exercise {
  const Exercise({this.id, required this.name, this.bodyPart});

  final int? id;
  final String name;
  final String? bodyPart;

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    id: asIntOrNull(json['id']),
    name: asString(json['name']),
    bodyPart: asStringOrNull(json['body_part']),
  );
}
