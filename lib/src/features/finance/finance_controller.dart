import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../dashboard/dashboard_controller.dart';
import 'finance_models.dart';
import 'finance_repository.dart';

final walletsProvider = FutureProvider<List<Wallet>>(
  (ref) async => ref.watch(financeRepositoryProvider).fetchWallets(),
);

final transactionsProvider = FutureProvider<List<Transaction>>(
  (ref) async =>
      ref.watch(financeRepositoryProvider).fetchTransactions(perPage: 30),
);

final financeCategoriesProvider = FutureProvider<List<FinanceCategory>>(
  (ref) async => ref.watch(financeRepositoryProvider).fetchCategories(),
);

final financeActionsProvider = Provider<FinanceActions>(
  (ref) => FinanceActions(ref),
);

class FinanceActions {
  FinanceActions(this._ref);

  final Ref _ref;

  Future<void> createWallet({
    required String name,
    required String type,
    required double beginningBalance,
  }) async {
    await _ref
        .read(financeRepositoryProvider)
        .createWallet(
          name: name,
          type: type,
          beginningBalance: beginningBalance,
        );
    _ref.invalidate(walletsProvider);
    _ref.invalidate(dashboardProvider);
  }

  Future<void> quickFinance({
    required String type,
    required double amount,
    required int walletId,
    String? note,
  }) async {
    await _ref
        .read(financeRepositoryProvider)
        .quickFinance(
          type: type,
          amount: amount,
          walletId: walletId,
          note: note,
          idempotencyKey: DateTime.now().microsecondsSinceEpoch.toString(),
        );
    _ref.invalidate(dashboardProvider);
    _ref.invalidate(dashboardTransactionsProvider);
    _ref.invalidate(transactionsProvider);
    _ref.invalidate(walletsProvider);
  }

  Future<WalletReconcile> reconcile(int walletId) =>
      _ref.read(financeRepositoryProvider).reconcile(walletId);
}
