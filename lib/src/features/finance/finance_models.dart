import '../../core/api/json.dart';

class Wallet {
  const Wallet({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.currentBalance,
  });

  final int id;
  final String name;
  final String type;
  final String currency;
  final double currentBalance;

  factory Wallet.fromJson(Map<String, dynamic> json) => Wallet(
    id: asInt(json['id']),
    name: asString(json['name']),
    type: asString(json['type'], 'cash'),
    currency: asString(json['currency'], 'IDR'),
    currentBalance: asDouble(json['current_balance']),
  );
}

class Transaction {
  const Transaction({
    this.id,
    required this.type,
    required this.amount,
    required this.currency,
    this.merchant,
    this.category,
    this.status,
    this.occurredAt,
  });

  final int? id;
  final String type;
  final double amount;
  final String currency;
  final String? merchant;
  final String? category;
  final String? status;
  final DateTime? occurredAt;

  bool get isIncome => type == 'income';
  bool get isTransfer => type == 'transfer';
  bool get isReversed => status == 'reversed';
  bool get isPending => status == 'pending';

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    id: asIntOrNull(json['id']),
    type: asString(json['type'], 'expense'),
    amount: asDouble(json['amount'], 0),
    currency: asString(json['currency'], 'IDR'),
    merchant: asStringOrNull(json['merchant']),
    category: _categoryName(json['category']),
    status: asStringOrNull(json['status']),
    occurredAt: asDate(json['occurred_at']),
  );
}

class FinanceCategory {
  const FinanceCategory({required this.id, required this.name});

  final int id;
  final String name;

  factory FinanceCategory.fromJson(Map<String, dynamic> json) =>
      FinanceCategory(id: asInt(json['id']), name: asString(json['name']));
}

class WalletReconcile {
  const WalletReconcile({
    required this.currency,
    required this.beginningBalance,
    required this.mutationsIn,
    required this.mutationsOut,
    required this.computedBalance,
    required this.storedBalance,
    required this.difference,
    required this.matches,
  });

  final String currency;
  final double beginningBalance;
  final double mutationsIn;
  final double mutationsOut;
  final double computedBalance;
  final double storedBalance;
  final double difference;
  final bool matches;

  factory WalletReconcile.fromJson(Map<String, dynamic> json) =>
      WalletReconcile(
        currency: asString(json['currency'], 'IDR'),
        beginningBalance: asDouble(json['beginning_balance']),
        mutationsIn: asDouble(json['mutations_in']),
        mutationsOut: asDouble(json['mutations_out']),
        computedBalance: asDouble(json['computed_balance']),
        storedBalance: asDouble(json['stored_balance']),
        difference: asDouble(json['difference']),
        matches: asBool(json['matches']),
      );
}

class TransactionImport {
  const TransactionImport({
    required this.id,
    required this.status,
    this.sourceType,
    this.parsedMerchant,
    this.parsedAmount,
    this.parsedCurrency,
    this.parsedTransactionAt,
  });

  final int id;
  final String status;
  final String? sourceType;
  final String? parsedMerchant;
  final double? parsedAmount;
  final String? parsedCurrency;
  final DateTime? parsedTransactionAt;

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';

  factory TransactionImport.fromJson(Map<String, dynamic> json) =>
      TransactionImport(
        id: asInt(json['id']),
        status: asString(json['status'], 'pending'),
        sourceType: asStringOrNull(json['source_type']),
        parsedMerchant: asStringOrNull(json['parsed_merchant']),
        parsedAmount: asDoubleOrNull(json['parsed_amount']),
        parsedCurrency: asStringOrNull(json['parsed_currency']),
        parsedTransactionAt: asDate(json['parsed_transaction_at']),
      );
}

String? _categoryName(dynamic value) {
  if (value is Map) return asStringOrNull(value['name']);
  return asStringOrNull(value);
}
