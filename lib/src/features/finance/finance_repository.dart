import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/json.dart';
import 'finance_models.dart';

final financeRepositoryProvider = Provider<FinanceRepository>(
  (ref) => FinanceRepository(ref.watch(apiProvider)),
);

class FinanceRepository {
  FinanceRepository(this._api);

  final ApiClient _api;

  Future<List<Wallet>> fetchWallets() async =>
      asMapList(await _api.get('/wallets')).map(Wallet.fromJson).toList();

  Future<List<Wallet>> fetchActiveWallets() async =>
      asMapList(await _api.get('/wallets', {'active_only': true}))
          .map(Wallet.fromJson)
          .toList();

  Future<List<Transaction>> fetchTransactions({int perPage = 30}) async =>
      asMapList(await _api.get('/transactions', {'per_page': perPage}))
          .map(Transaction.fromJson)
          .toList();

  Future<List<FinanceCategory>> fetchCategories() async =>
      asMapList(await _api.get('/finance-categories', {'active_only': true}))
          .map(FinanceCategory.fromJson)
          .toList();

  Future<void> createWallet({
    required String name,
    required String type,
    required double beginningBalance,
  }) => _api.post('/wallets', {
    'name': name.trim(),
    'type': type,
    'currency': 'IDR',
    'beginning_balance': beginningBalance.toString(),
  });

  Future<void> quickFinance({
    required String type,
    required double amount,
    required int walletId,
    String? note,
    required String idempotencyKey,
  }) => _api.post('/quick/finance', {
    'type': type,
    'amount': amount.toString(),
    'wallet_id': walletId,
    'note': note,
    'idempotency_key': idempotencyKey,
  });

  Future<WalletReconcile> reconcile(int walletId) async {
    final raw = await _api.get('/wallets/$walletId/reconcile');
    return WalletReconcile.fromJson(asMap(raw is Map ? raw['data'] : null));
  }
}
