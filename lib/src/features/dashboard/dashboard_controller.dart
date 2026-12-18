import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../finance/finance_models.dart';
import '../finance/finance_repository.dart';
import '../tasks/task.dart';
import '../tasks/task_repository.dart';
import 'dashboard_models.dart';
import 'dashboard_repository.dart';

final dashboardProvider = FutureProvider<DashboardSummary>(
  (ref) async => ref.watch(dashboardRepositoryProvider).fetchSummary(),
);

final dashboardTasksProvider = FutureProvider<List<Task>>(
  (ref) async => ref.watch(taskRepositoryProvider).fetchDashboardTasks(),
);

final dashboardTransactionsProvider = FutureProvider<List<Transaction>>(
  (ref) async =>
      ref.watch(financeRepositoryProvider).fetchTransactions(perPage: 6),
);
