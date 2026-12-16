import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/components.dart';
import '../dashboard/dashboard_controller.dart';
import 'finance_controller.dart';
import 'imports_controller.dart';

class ImportsScreen extends ConsumerWidget {
  const ImportsScreen({super.key, required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imports = ref.watch(transactionImportsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                tooltip: 'Kembali',
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Import transaksi',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Periksa catatan sebelum masuk ke saldo.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => ref.invalidate(transactionImportsProvider),
                tooltip: 'Muat ulang',
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: imports.when(
            loading: () => const LoadingState(),
            error: (error, _) => LoadError(
              message: ref.read(apiProvider).errorMessage(error),
              onRetry: () => ref.invalidate(transactionImportsProvider),
            ),
            data: (items) {
              final pending = items
                  .where((item) => item['status'] == 'pending')
                  .toList();
              final closed = items
                  .where((item) => item['status'] != 'pending')
                  .toList();
              return RefreshIndicator(
                onRefresh: () async =>
                    ref.invalidate(transactionImportsProvider),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  children: [
                    if (pending.isEmpty && closed.isEmpty)
                      const AppCard(
                        child: EmptyState(
                          title: 'Belum ada transaksi import',
                          message: 'Transaksi yang menunggu pemeriksaan akan muncul di sini.',
                          icon: Icons.file_download_outlined,
                        ),
                      ),
                    if (pending.isNotEmpty) ...[
                      SectionTitle(
                        'Perlu ditinjau',
                        subtitle:
                            '${pending.length} transaksi menunggu konfirmasi',
                      ),
                      const SizedBox(height: 12),
                      for (final item in pending)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ImportCard(
                            item: item,
                            onReview: () => _reviewImport(context, ref, item),
                          ),
                        ),
                    ],
                    if (closed.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const SectionTitle('Riwayat import'),
                      const SizedBox(height: 12),
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (final item in closed)
                              ListTile(
                                leading: Icon(
                                  item['status'] == 'confirmed'
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.cancel_outlined,
                                  color: item['status'] == 'confirmed'
                                      ? AppColors.success
                                      : AppColors.secondaryText,
                                ),
                                title: Text(
                                  '${item['parsed_merchant'] ?? 'Transaksi import'}',
                                ),
                                subtitle: Text(
                                  '${_status(item['status'])} · ${item['source_type'] ?? ''}',
                                ),
                                trailing: item['parsed_amount'] == null
                                    ? null
                                    : Text(
                                        _money(
                                          item['parsed_amount'],
                                          item['parsed_currency'],
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ImportCard extends StatelessWidget {
  const _ImportCard({required this.item, required this.onReview});
  final Map<String, dynamic> item;
  final VoidCallback onReview;
  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse('${item['parsed_transaction_at'] ?? ''}');
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: .13),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
                  color: AppColors.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item['parsed_merchant'] ?? 'Transaksi tanpa nama'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${item['source_type'] ?? 'manual'}${date == null ? '' : ' · ${DateFormat('d MMM yyyy, HH:mm').format(date)}'}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                _money(item['parsed_amount'], item['parsed_currency']),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              TextButton(
                onPressed: onReview,
                child: const Text('Tinjau dan konfirmasi'),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _rejectImport(context),
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                child: const Text('Tolak'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _rejectImport(BuildContext context) async {
    final container = ProviderScope.containerOf(context);
    final api = container.read(apiProvider);
    try {
      await api.post('/transaction-imports/${item['id']}/reject');
      container.invalidate(transactionImportsProvider);
      if (context.mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Import ditolak.')));
    } catch (error) {
      if (context.mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(api.errorMessage(error))));
    }
  }
}

Future<void> _reviewImport(
  BuildContext context,
  WidgetRef ref,
  Map<String, dynamic> item,
) async {
  final wallets = await ref
      .read(importWalletsProvider.future)
      .catchError((_) => <Map<String, dynamic>>[]);
  final categories = await ref
      .read(importCategoriesProvider.future)
      .catchError((_) => <Map<String, dynamic>>[]);
  if (!context.mounted) return;
  if (wallets.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tambahkan dompet sebelum mengonfirmasi import.'),
      ),
    );
    return;
  }
  final amount = TextEditingController(text: '${item['parsed_amount'] ?? ''}');
  final merchant = TextEditingController(
    text: '${item['parsed_merchant'] ?? ''}',
  );
  final note = TextEditingController();
  final form = GlobalKey<FormState>();
  var type = 'expense';
  var walletId = '${wallets.first['id']}';
  String? categoryId;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 25),
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Form(
              key: form,
              child: ListView(
                shrinkWrap: true,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Konfirmasi transaksi',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: type,
                    decoration: const InputDecoration(
                      labelText: 'Jenis transaksi',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'expense',
                        child: Text('Pengeluaran'),
                      ),
                      DropdownMenuItem(
                        value: 'income',
                        child: Text('Pemasukan'),
                      ),
                    ],
                    onChanged: (value) =>
                        setState(() => type = value ?? 'expense'),
                  ),
                  const SizedBox(height: 11),
                  TextFormField(
                    controller: amount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Nominal',
                      prefixText: 'Rp ',
                    ),
                    validator: (value) =>
                        double.tryParse((value ?? '').replaceAll(',', '.')) ==
                            null
                        ? 'Masukkan nominal yang valid.'
                        : null,
                  ),
                  const SizedBox(height: 11),
                  TextFormField(
                    controller: merchant,
                    decoration: const InputDecoration(
                      labelText: 'Nama transaksi',
                    ),
                  ),
                  const SizedBox(height: 11),
                  DropdownButtonFormField<String>(
                    initialValue: walletId,
                    decoration: const InputDecoration(labelText: 'Dompet'),
                    items: [
                      for (final wallet in wallets)
                        DropdownMenuItem(
                          value: '${wallet['id']}',
                          child: Text(
                            '${wallet['name']} · ${wallet['currency']}',
                          ),
                        ),
                    ],
                    onChanged: (value) =>
                        setState(() => walletId = value ?? walletId),
                  ),
                  if (categories.isNotEmpty) ...[
                    const SizedBox(height: 11),
                    DropdownButtonFormField<String>(
                      initialValue: categoryId,
                      decoration: const InputDecoration(
                        labelText: 'Kategori (opsional)',
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Tanpa kategori'),
                        ),
                        for (final category in categories)
                          DropdownMenuItem(
                            value: '${category['id']}',
                            child: Text('${category['name']}'),
                          ),
                      ],
                      onChanged: (value) => setState(() => categoryId = value),
                    ),
                  ],
                  const SizedBox(height: 11),
                  TextFormField(
                    controller: note,
                    decoration: const InputDecoration(
                      labelText: 'Catatan (opsional)',
                    ),
                  ),
                  const SizedBox(height: 15),
                  FilledButton(
                    onPressed: () async {
                      if (!form.currentState!.validate()) return;
                      final api = ref.read(apiProvider);
                      try {
                        await api.post(
                          '/transaction-imports/${item['id']}/confirm',
                          {
                            'type': type,
                            'wallet_id': int.parse(walletId),
                            'category_id': categoryId == null
                                ? null
                                : int.parse(categoryId!),
                            'amount': amount.text.replaceAll(',', '.'),
                            'merchant': merchant.text.trim().isEmpty
                                ? null
                                : merchant.text.trim(),
                            'occurred_at': item['parsed_transaction_at'],
                            'note': note.text.trim().isEmpty
                                ? null
                                : note.text.trim(),
                          },
                        );
                        ref.invalidate(transactionImportsProvider);
                        ref.invalidate(transactionsProvider);
                        ref.invalidate(walletsProvider);
                        ref.invalidate(dashboardProvider);
                        if (sheet.mounted) Navigator.pop(sheet);
                      } catch (error) {
                        if (sheet.mounted)
                          ScaffoldMessenger.of(sheet).showSnackBar(
                            SnackBar(content: Text(api.errorMessage(error))),
                          );
                      }
                    },
                    child: const Text('Konfirmasi dan catat'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  amount.dispose();
  merchant.dispose();
  note.dispose();
}

String _status(dynamic value) => switch (value) {
  'pending' => 'Menunggu',
  'confirmed' => 'Dikonfirmasi',
  'rejected' => 'Ditolak',
  _ => '$value',
};
String _money(dynamic amount, dynamic currency) => NumberFormat.currency(
  locale: 'id_ID',
  symbol: currency == 'IDR' || currency == null ? 'Rp ' : '$currency ',
  decimalDigits: currency == 'IDR' || currency == null ? 0 : 2,
).format(double.tryParse('$amount') ?? 0);
