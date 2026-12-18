import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../dashboard/dashboard_controller.dart';
import 'finance_controller.dart';
import 'finance_models.dart';
import 'finance_repository.dart';
import 'import_repository.dart';

final transactionImportsProvider = FutureProvider<List<TransactionImport>>(
  (ref) async => ref.watch(importRepositoryProvider).fetchAll(),
);

final importWalletsProvider = FutureProvider<List<Wallet>>(
  (ref) async => ref.watch(financeRepositoryProvider).fetchActiveWallets(),
);

final importCategoriesProvider = FutureProvider<List<FinanceCategory>>(
  (ref) async => ref.watch(financeRepositoryProvider).fetchCategories(),
);

final importActionsProvider = Provider<ImportActions>(
  (ref) => ImportActions(ref),
);

class ImportActions {
  ImportActions(this._ref);

  final Ref _ref;

  Future<void> confirm({
    required int importId,
    required String type,
    required int walletId,
    int? categoryId,
    required double amount,
    String? merchant,
    DateTime? occurredAt,
    String? note,
  }) async {
    await _ref
        .read(importRepositoryProvider)
        .confirm(
          importId: importId,
          type: type,
          walletId: walletId,
          categoryId: categoryId,
          amount: amount,
          merchant: merchant,
          occurredAt: occurredAt,
          note: note,
        );
    _ref.invalidate(transactionImportsProvider);
    _ref.invalidate(transactionsProvider);
    _ref.invalidate(walletsProvider);
    _ref.invalidate(dashboardProvider);
    _ref.invalidate(dashboardTransactionsProvider);
  }

  Future<void> reject(int importId) async {
    await _ref.read(importRepositoryProvider).reject(importId);
    _ref.invalidate(transactionImportsProvider);
  }
}
