import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_error.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/components.dart';
import 'analytics_controller.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key, required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(analyticsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_rounded),
                tooltip: 'Kembali',
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Analitik',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Ringkasan dari catatanmu.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => ref.invalidate(analyticsProvider),
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Muat ulang',
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Expanded(
          child: analytics.when(
            loading: () => const LoadingState(),
            error: (error, _) => LoadError(
              message: apiErrorMessage(error),
              onRetry: () => ref.invalidate(analyticsProvider),
            ),
            data: (data) {
              if (!data.hasData) {
                return const EmptyState(
                  title: 'Belum ada data analitik',
                  message: 'Saat catatan tugas, latihan, dan keuangan bertambah, ringkasannya tampil di sini.',
                  icon: Icons.insights_rounded,
                );
              }
              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(analyticsProvider),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  children: [
                    Text(
                      '${data.from}  ·  ${data.to}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _AnalyticsSection(
                      title: 'Produktivitas',
                      icon: Icons.task_alt_rounded,
                      color: AppColors.steel,
                      metrics: [
                        (
                          'Tugas selesai',
                          '${data.tasks.completed} / ${data.tasks.total}',
                        ),
                        (
                          'Tingkat selesai',
                          '${data.tasks.completionRate.toStringAsFixed(1)}%',
                        ),
                        (
                          'Aktivitas berhasil',
                          '${data.activities.success} / ${data.activities.total}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _AnalyticsSection(
                      title: 'Latihan',
                      icon: Icons.fitness_center_rounded,
                      color: AppColors.teal,
                      metrics: [
                        (
                          'Sesi selesai',
                          '${data.workout.completed} / ${data.workout.total}',
                        ),
                        (
                          'Tingkat selesai',
                          '${data.workout.completionRate.toStringAsFixed(1)}%',
                        ),
                        (
                          'Volume latihan',
                          '${data.workout.totalVolume.toStringAsFixed(2)} kg',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _AnalyticsSection(
                      title: 'Keuangan',
                      icon: Icons.account_balance_wallet_outlined,
                      color: AppColors.sage,
                      metrics: [
                        (
                          'Pemasukan',
                          _currency(data.finance.income, data.finance.currency),
                        ),
                        (
                          'Pengeluaran',
                          _currency(
                            data.finance.expense,
                            data.finance.currency,
                          ),
                        ),
                        (
                          'Neto',
                          _currency(data.finance.net, data.finance.currency),
                        ),
                      ],
                    ),
                    if (data.finance.expenseByCategory.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      const SectionTitle('Pengeluaran per kategori'),
                      const SizedBox(height: 12),
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (final category
                                in data.finance.expenseByCategory)
                              ListTile(
                                leading: const Icon(
                                  Icons.circle,
                                  size: 9,
                                  color: AppColors.sage,
                                ),
                                title: Text(category.category),
                                trailing: Text(
                                  _currency(
                                    category.total,
                                    data.finance.currency,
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

class _AnalyticsSection extends StatelessWidget {
  const _AnalyticsSection({
    required this.title,
    required this.icon,
    required this.color,
    required this.metrics,
  });
  final String title;
  final IconData icon;
  final Color color;
  final List<(String, String)> metrics;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(17),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 19),
            const SizedBox(width: 9),
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final metric in metrics)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    metric.$1,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
                Text(
                  metric.$2,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

String _currency(double amount, String code) {
  final currency = code.isEmpty ? 'IDR' : code;
  return NumberFormat.currency(
    locale: 'id_ID',
    symbol: currency == 'IDR' ? 'Rp ' : '$currency ',
    decimalDigits: currency == 'IDR' ? 0 : 2,
  ).format(amount);
}
