import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_error.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/components.dart';
import 'finance_controller.dart';
import 'finance_models.dart';

class FinanceScreen extends ConsumerWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallets = ref.watch(walletsProvider);
    final transactions = ref.watch(transactionsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Keuangan',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Gambaran yang jernih, keputusan yang tenang.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Aksi keuangan',
                onSelected: (action) {
                  if (action == 'wallet') {
                    _addWallet(context, ref);
                  } else {
                    context.go('/imports');
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'wallet', child: Text('Tambah dompet')),
                  PopupMenuItem(
                    value: 'imports',
                    child: Text('Import transaksi'),
                  ),
                ],
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.steel,
            onRefresh: () async {
              ref.invalidate(walletsProvider);
              ref.invalidate(transactionsProvider);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
              children: [
                wallets.when(
                  loading: () => const AppCard(
                    child: SizedBox(height: 130, child: LoadingState()),
                  ),
                  error: (error, _) => AppCard(
                    child: LoadError(
                      message: apiErrorMessage(error),
                      onRetry: () => ref.invalidate(walletsProvider),
                    ),
                  ),
                  data: (items) => _WalletOverview(wallets: items),
                ),
                const SizedBox(height: 26),
                const SectionTitle(
                  'Dompet',
                  subtitle: 'Saldo dari catatan backend',
                ),
                const SizedBox(height: 12),
                wallets.when(
                  loading: () => const AppCard(
                    child: SizedBox(height: 100, child: LoadingState()),
                  ),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (items) => items.isEmpty
                      ? const AppCard(
                          child: EmptyState(
                            title: 'Belum ada dompet',
                            message: 'Tambahkan dompet untuk mulai mencatat pemasukan dan pengeluaran.',
                            icon: Icons.account_balance_wallet_outlined,
                          ),
                        )
                      : Column(
                          children: [
                            for (var i = 0; i < items.length; i++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _WalletCard(
                                  wallet: items[i],
                                  onReconcile: () =>
                                      _reconcile(context, ref, items[i]),
                                ),
                              ),
                          ],
                        ),
                ),
                const SizedBox(height: 16),
                const SectionTitle(
                  'Transaksi terbaru',
                  subtitle: 'Mutasi yang tercatat di buku keuangan',
                ),
                const SizedBox(height: 12),
                transactions.when(
                  loading: () => const AppCard(
                    child: SizedBox(height: 100, child: LoadingState()),
                  ),
                  error: (error, _) => AppCard(
                    child: LoadError(
                      message: apiErrorMessage(error),
                      onRetry: () => ref.invalidate(transactionsProvider),
                    ),
                  ),
                  data: (items) => AppCard(
                    padding: EdgeInsets.zero,
                    child: items.isEmpty
                        ? const EmptyState(
                            title: 'Belum ada transaksi',
                            message: 'Transaksi yang kamu catat akan muncul di sini.',
                            icon: Icons.receipt_long_outlined,
                          )
                        : Column(
                            children: [
                              for (var i = 0; i < items.length; i++)
                                _TransactionTile(
                                  transaction: items[i],
                                  last: i == items.length - 1,
                                ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WalletOverview extends StatelessWidget {
  const _WalletOverview({required this.wallets});
  final List<Wallet> wallets;
  @override
  Widget build(BuildContext context) {
    final totals = <String, double>{};
    for (final wallet in wallets) {
      totals[wallet.currency] =
          (totals[wallet.currency] ?? 0) + wallet.currentBalance;
    }
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navy, AppColors.analytics],
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22172B45),
            blurRadius: 22,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'TOTAL SALDO TERSIMPAN',
                  style: TextStyle(
                    color: Colors.white70,
                    letterSpacing: 1.2,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white.withValues(alpha: .7),
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (totals.isEmpty)
            const Text(
              '—',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w600,
              ),
            )
          else
            for (final entry in totals.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  _format(entry.value, entry.key),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -.8,
                  ),
                ),
              ),
          const SizedBox(height: 14),
          Container(height: 1, color: Colors.white.withValues(alpha: .15)),
          const SizedBox(height: 12),
          Text(
            '${wallets.length} dompet aktif',
            style: TextStyle(
              color: Colors.white.withValues(alpha: .73),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletCard extends StatelessWidget {
  const _WalletCard({required this.wallet, required this.onReconcile});
  final Wallet wallet;
  final VoidCallback onReconcile;
  @override
  Widget build(BuildContext context) {
    final color = switch (wallet.type) {
      'bank' => AppColors.steel,
      'ewallet' => AppColors.teal,
      _ => AppColors.sage,
    };
    final icon = switch (wallet.type) {
      'bank' => Icons.account_balance_rounded,
      'ewallet' => Icons.phone_android_rounded,
      _ => Icons.payments_outlined,
    };
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  wallet.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${wallet.type} · ${wallet.currency}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _format(wallet.currentBalance, wallet.currency),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: onReconcile,
                child: const Text(
                  'Rekonsiliasi',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.steel,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'Rekonsiliasi',
            onPressed: onReconcile,
            icon: const Icon(
              Icons.verified_outlined,
              color: AppColors.secondaryText,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.transaction, required this.last});
  final Transaction transaction;
  final bool last;
  @override
  Widget build(BuildContext context) {
    final type = transaction.type;
    final income = transaction.isIncome;
    final transfer = transaction.isTransfer;
    final color = income
        ? AppColors.success
        : transfer
        ? AppColors.steel
        : AppColors.danger;
    final date = transaction.occurredAt;
    final status = transaction.isReversed
        ? 'Dikoreksi'
        : transaction.isPending
        ? 'Menunggu'
        : 'Terkonfirmasi';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              income
                  ? Icons.south_west_rounded
                  : transfer
                  ? Icons.swap_horiz_rounded
                  : Icons.north_east_rounded,
              color: color,
              size: 18,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.merchant ??
                      (transfer
                          ? 'Transfer antar dompet'
                          : income
                          ? 'Pemasukan'
                          : 'Pengeluaran'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${transaction.category ?? (transfer ? 'Transfer' : 'Tanpa kategori')} · ${date == null ? '' : DateFormat('d MMM, HH:mm').format(date)}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 9,
                    color: status == 'Terkonfirmasi'
                        ? AppColors.success
                        : AppColors.warning,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${income
                ? '+'
                : type == 'expense'
                ? '−'
                : ''}${_format(transaction.amount, transaction.currency)}',
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _addWallet(BuildContext context, WidgetRef ref) async {
  final name = TextEditingController();
  final balance = TextEditingController(text: '0');
  var type = 'bank';
  final form = GlobalKey<FormState>();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setState) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 26),
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    'Tambah dompet',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: name,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Nama dompet',
                      hintText: 'Contoh: BCA, Tunai, GoPay',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Nama dompet wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: type,
                    decoration: const InputDecoration(
                      labelText: 'Jenis dompet',
                    ),
                    items: const [
                      DropdownMenuItem(value: 'bank', child: Text('Bank')),
                      DropdownMenuItem(
                        value: 'ewallet',
                        child: Text('E-wallet'),
                      ),
                      DropdownMenuItem(value: 'cash', child: Text('Tunai')),
                    ],
                    onChanged: (v) => setState(() => type = v ?? 'bank'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: balance,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Saldo awal',
                      prefixText: 'Rp ',
                    ),
                    validator: (v) =>
                        double.tryParse((v ?? '').replaceAll(',', '.')) == null
                        ? 'Masukkan saldo yang valid.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () async {
                      if (!form.currentState!.validate()) return;
                      try {
                        await ref
                            .read(financeActionsProvider)
                            .createWallet(
                              name: name.text.trim(),
                              type: type,
                              beginningBalance: double.parse(
                                balance.text.replaceAll(',', '.'),
                              ),
                            );
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      } catch (e) {
                        if (sheetContext.mounted)
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                            SnackBar(content: Text(apiErrorMessage(e))),
                          );
                      }
                    },
                    child: const Text('Simpan dompet'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  name.dispose();
  balance.dispose();
}

Future<void> _reconcile(
  BuildContext context,
  WidgetRef ref,
  Wallet wallet,
) async {
  try {
    final reconcile = await ref
        .read(financeActionsProvider)
        .reconcile(wallet.id);
    if (!context.mounted) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const SizedBox(height: 20),
            Text(
              'Rekonsiliasi · ${wallet.name}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 14),
            for (final item in [
              ('Saldo awal', reconcile.beginningBalance),
              ('Total masuk', reconcile.mutationsIn),
              ('Total keluar', reconcile.mutationsOut),
              ('Saldo seharusnya', reconcile.computedBalance),
              ('Saldo tersimpan', reconcile.storedBalance),
              ('Selisih', reconcile.difference),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.$1,
                        style: const TextStyle(color: AppColors.secondaryText),
                      ),
                    ),
                    Text(
                      _format(item.$2, reconcile.currency),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Pill(
              label: reconcile.matches ? 'Saldo cocok' : 'Perlu diperiksa',
              color: reconcile.matches ? AppColors.success : AppColors.danger,
              icon: reconcile.matches
                  ? Icons.verified_rounded
                  : Icons.warning_amber_rounded,
            ),
          ],
        ),
      ),
    );
  } catch (e) {
    if (context.mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
  }
}

String _format(double value, String currency) => NumberFormat.currency(
  locale: 'id_ID',
  symbol: currency == 'IDR' ? 'Rp ' : '$currency ',
  decimalDigits: currency == 'IDR' ? 0 : 2,
).format(value);
