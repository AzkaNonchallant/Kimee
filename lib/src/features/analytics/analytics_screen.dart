import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/components.dart';
import '../profile/profile_controller.dart';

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
              message: ref.read(apiProvider).errorMessage(error),
              onRetry: () => ref.invalidate(analyticsProvider),
            ),
            data: (data) {
              final tasks = _map(data['tasks']);
              final activities = _map(data['activities']);
              final workout = _map(data['workout']);
              final finance = _map(data['finance']);
              final hasData = [
                tasks['total'],
                activities['total'],
                workout['total'],
                finance['income'],
                finance['expense'],
              ].any((value) => _number(value) > 0);
              if (!hasData) {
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
                      '${data['from'] ?? ''}  ·  ${data['to'] ?? ''}',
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
                          '${_int(tasks['completed'])} / ${_int(tasks['total'])}',
                        ),
                        (
                          'Tingkat selesai',
                          '${_number(tasks['completion_rate']).toStringAsFixed(1)}%',
                        ),
                        (
                          'Aktivitas berhasil',
                          '${_int(activities['success'])} / ${_int(activities['total'])}',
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
                          '${_int(workout['completed'])} / ${_int(workout['total'])}',
                        ),
                        (
                          'Tingkat selesai',
                          '${_number(workout['completion_rate']).toStringAsFixed(1)}%',
                        ),
                        (
                          'Volume latihan',
                          '${workout['total_volume'] ?? '0.00'} kg',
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
                          _currency(finance['income'], finance['currency']),
                        ),
                        (
                          'Pengeluaran',
                          _currency(finance['expense'], finance['currency']),
                        ),
                        (
                          'Neto',
                          _currency(finance['net'], finance['currency']),
                        ),
                      ],
                    ),
                    if (finance['expense_by_category'] is List &&
                        (finance['expense_by_category'] as List)
                            .isNotEmpty) ...[
                      const SizedBox(height: 24),
                      const SectionTitle('Pengeluaran per kategori'),
                      const SizedBox(height: 12),
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (final category
                                in finance['expense_by_category'] as List)
                              if (category is Map)
                                ListTile(
                                  leading: const Icon(
                                    Icons.circle,
                                    size: 9,
                                    color: AppColors.sage,
                                  ),
                                  title: Text(
                                    '${category['category'] ?? 'Tanpa kategori'}',
                                  ),
                                  trailing: Text(
                                    _currency(
                                      category['total'],
                                      finance['currency'],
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

Map _map(dynamic value) => value is Map ? value : {};
int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;
double _number(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
String _currency(dynamic amount, dynamic code) => NumberFormat.currency(
  locale: 'id_ID',
  symbol: code == 'IDR' ? 'Rp ' : '${code ?? 'IDR'} ',
  decimalDigits: code == 'IDR' ? 0 : 2,
).format(_number(amount));
