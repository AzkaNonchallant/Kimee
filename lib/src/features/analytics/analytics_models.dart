import '../../core/api/json.dart';

class AnalyticsReport {
  const AnalyticsReport({
    required this.from,
    required this.to,
    required this.tasks,
    required this.activities,
    required this.workout,
    required this.finance,
  });

  final String from;
  final String to;
  final TaskAnalytics tasks;
  final ActivityAnalytics activities;
  final WorkoutAnalytics workout;
  final FinanceAnalytics finance;

  bool get hasData =>
      tasks.total > 0 ||
      activities.total > 0 ||
      workout.total > 0 ||
      finance.income > 0 ||
      finance.expense > 0;

  factory AnalyticsReport.fromJson(Map<String, dynamic> json) =>
      AnalyticsReport(
        from: asString(json['from']),
        to: asString(json['to']),
        tasks: TaskAnalytics.fromJson(asMap(json['tasks'])),
        activities: ActivityAnalytics.fromJson(asMap(json['activities'])),
        workout: WorkoutAnalytics.fromJson(asMap(json['workout'])),
        finance: FinanceAnalytics.fromJson(asMap(json['finance'])),
      );
}

class TaskAnalytics {
  const TaskAnalytics({
    required this.total,
    required this.completed,
    required this.completionRate,
  });

  final int total;
  final int completed;
  final double completionRate;

  factory TaskAnalytics.fromJson(Map<String, dynamic> json) => TaskAnalytics(
    total: asInt(json['total']),
    completed: asInt(json['completed']),
    completionRate: asDouble(json['completion_rate']),
  );
}

class ActivityAnalytics {
  const ActivityAnalytics({required this.total, required this.success});

  final int total;
  final int success;

  factory ActivityAnalytics.fromJson(Map<String, dynamic> json) =>
      ActivityAnalytics(
        total: asInt(json['total']),
        success: asInt(json['success']),
      );
}

class WorkoutAnalytics {
  const WorkoutAnalytics({
    required this.total,
    required this.completed,
    required this.completionRate,
    required this.totalVolume,
  });

  final int total;
  final int completed;
  final double completionRate;
  final double totalVolume;

  factory WorkoutAnalytics.fromJson(Map<String, dynamic> json) =>
      WorkoutAnalytics(
        total: asInt(json['total']),
        completed: asInt(json['completed']),
        completionRate: asDouble(json['completion_rate']),
        totalVolume: asDouble(json['total_volume']),
      );
}

class FinanceAnalytics {
  const FinanceAnalytics({
    required this.income,
    required this.expense,
    required this.net,
    required this.currency,
    required this.expenseByCategory,
  });

  final double income;
  final double expense;
  final double net;
  final String currency;
  final List<CategoryExpense> expenseByCategory;

  factory FinanceAnalytics.fromJson(Map<String, dynamic> json) =>
      FinanceAnalytics(
        income: asDouble(json['income']),
        expense: asDouble(json['expense']),
        net: asDouble(json['net']),
        currency: asString(json['currency'], 'IDR'),
        expenseByCategory: asMapList(json['expense_by_category'])
            .map(CategoryExpense.fromJson)
            .toList(),
      );
}

class CategoryExpense {
  const CategoryExpense({required this.category, required this.total});

  final String category;
  final double total;

  factory CategoryExpense.fromJson(Map<String, dynamic> json) =>
      CategoryExpense(
        category: asString(json['category'], 'Tanpa kategori'),
        total: asDouble(json['total']),
      );
}
