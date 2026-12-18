import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/json.dart';
import 'finance_models.dart';

final importRepositoryProvider = Provider<ImportRepository>(
  (ref) => ImportRepository(ref.watch(apiProvider)),
);

class ImportRepository {
  ImportRepository(this._api);

  final ApiClient _api;

  Future<List<TransactionImport>> fetchAll() async =>
      asMapList(await _api.get('/transaction-imports', {'per_page': 50}))
          .map(TransactionImport.fromJson)
          .toList();

  Future<void> confirm({
    required int importId,
    required String type,
    required int walletId,
    int? categoryId,
    required double amount,
    String? merchant,
    DateTime? occurredAt,
    String? note,
  }) => _api.post('/transaction-imports/$importId/confirm', {
    'type': type,
    'wallet_id': walletId,
    'category_id': categoryId,
    'amount': amount.toString(),
    'merchant': merchant,
    'occurred_at': occurredAt?.toIso8601String(),
    'note': note,
  });

  Future<void> reject(int importId) =>
      _api.post('/transaction-imports/$importId/reject');
}
