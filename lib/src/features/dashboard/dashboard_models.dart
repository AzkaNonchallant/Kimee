import '../../core/api/json.dart';

class DashboardSummary {
  const DashboardSummary({
    required this.tasks,
    required this.activities,
    required this.workout,
    required this.finance,
  });

  final DashboardTasks tasks;
  final DashboardActivities activities;
  final DashboardWorkout workout;
  final DashboardFinance finance;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) =>
      DashboardSummary(
        tasks: DashboardTasks.fromJson(asMap(json['tasks'])),
        activities: DashboardActivities.fromJson(asMap(json['activities'])),
        workout: DashboardWorkout.fromJson(asMap(json['workout'])),
        finance: DashboardFinance.fromJson(asMap(json['finance'])),
      );
}

class DashboardTasks {
  const DashboardTasks({required this.total, required this.completed});

  final int total;
  final int completed;

  double get progress =>
      total == 0 ? 0 : (completed / total).clamp(0.0, 1.0).toDouble();

  factory DashboardTasks.fromJson(Map<String, dynamic> json) => DashboardTasks(
    total: asInt(json['total']),
    completed: asInt(json['completed']),
  );
}

class DashboardActivities {
  const DashboardActivities({required this.total, required this.successful});

  final int total;
  final int successful;

  factory DashboardActivities.fromJson(Map<String, dynamic> json) =>
      DashboardActivities(
        total: asInt(json['total']),
        successful: asInt(json['successful']),
      );
}

class DashboardWorkout {
  const DashboardWorkout({required this.scheduled, required this.completed});

  final int scheduled;
  final int completed;

  factory DashboardWorkout.fromJson(Map<String, dynamic> json) =>
      DashboardWorkout(
        scheduled: asInt(json['scheduled']),
        completed: asInt(json['completed']),
      );
}

class DashboardFinance {
  const DashboardFinance({required this.expenseToday, required this.currency});

  final double expenseToday;
  final String currency;

  factory DashboardFinance.fromJson(Map<String, dynamic> json) =>
      DashboardFinance(
        expenseToday: asDouble(json['expense_today']),
        currency: asString(json['currency'], 'IDR'),
      );
}
