import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/components.dart';
import '../auth/auth_controller.dart';
import '../calendar/calendar_controller.dart';
import '../finance/finance_controller.dart';
import '../profile/profile_controller.dart';
import '../tasks/tasks_controller.dart';
import 'dashboard_controller.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width > 760
        ? 40.0
        : width > 500
        ? 28.0
        : 20.0;
    final dashboard = ref.watch(dashboardProvider);
    final calendar = ref.watch(calendarEventsProvider(DateTime.now()));
    final tasks = ref.watch(dashboardTasksProvider);
    final transactions = ref.watch(dashboardTransactionsProvider);
    final user = ref.watch(authProvider).asData?.value;
    final name = (user?['name'] as String?)?.split(' ').first ?? 'kembali';
    return RefreshIndicator(
      color: AppColors.steel,
      onRefresh: () async {
        ref.invalidate(dashboardProvider);
        ref.invalidate(dashboardTasksProvider);
        ref.invalidate(dashboardTransactionsProvider);
        ref.invalidate(calendarEventsProvider);
        ref.invalidate(walletsProvider);
        ref.invalidate(allTasksProvider);
        await ref
            .read(dashboardProvider.future)
            .catchError((_) => <String, dynamic>{});
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 12),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat(
                            'EEEE, d MMMM',
                            'id_ID',
                          ).format(DateTime.now()),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.secondaryText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Halo, $name',
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(fontSize: 28),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Mari jalani hari dengan lebih ringan.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Notifikasi',
                    onPressed: () => onNavigate(4),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.navy,
                      fixedSize: const Size(46, 46),
                    ),
                    icon: const Icon(Icons.notifications_none_rounded),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            sliver: SliverToBoxAdapter(
              child: dashboard.when(
                loading: () => const SizedBox(
                  height: 210,
                  child: Center(child: LoadingState()),
                ),
                error: (error, _) => AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ringkasan hari ini',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ref.read(apiProvider).errorMessage(error),
                        style: const TextStyle(color: AppColors.secondaryText),
                      ),
                      const SizedBox(height: 10),
                      TextButton.icon(
                        onPressed: () => ref.invalidate(dashboardProvider),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
                data: (data) => _DailyHero(data: data),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 12),
            sliver: SliverToBoxAdapter(
              child: SectionTitle(
                'Ringkasan hari ini',
                subtitle: 'Data dari semua bagian hidupmu',
                action: 'Analitik',
                onAction: () => onNavigate(6),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            sliver: dashboard.when(
              data: (data) => SliverGrid(
                delegate: SliverChildListDelegate([
                  _MetricCard(
                    label: 'Tugas',
                    value:
                        '${_int(data['tasks']?['completed'])}/${_int(data['tasks']?['total'])}',
                    detail: 'selesai hari ini',
                    icon: Icons.check_circle_outline_rounded,
                    accent: AppColors.steel,
                    onTap: () => onNavigate(5),
                  ),
                  _MetricCard(
                    label: 'Aktivitas',
                    value:
                        '${_int(data['activities']?['successful'])}/${_int(data['activities']?['total'])}',
                    detail: 'berhasil hari ini',
                    icon: Icons.bolt_rounded,
                    accent: AppColors.warning,
                    onTap: () => onNavigate(5),
                  ),
                  _MetricCard(
                    label: 'Latihan',
                    value:
                        '${_int(data['workout']?['completed'])}/${_int(data['workout']?['scheduled'])}',
                    detail: 'sesi hari ini',
                    icon: Icons.fitness_center_rounded,
                    accent: AppColors.teal,
                    onTap: () => onNavigate(2),
                  ),
                  _MetricCard(
                    label: 'Pengeluaran',
                    value: _currency(
                      data['finance']?['expense_today'],
                      data['finance']?['currency'],
                    ),
                    detail: 'hari ini',
                    icon: Icons.account_balance_wallet_outlined,
                    accent: AppColors.sage,
                    onTap: () => onNavigate(3),
                  ),
                ]),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: width > 760 ? 4 : 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: width > 450 ? 139 : 137,
                ),
              ),
              error: (_, __) =>
                  const SliverToBoxAdapter(child: SizedBox.shrink()),
              loading: () => const SliverToBoxAdapter(
                child: SizedBox(height: 140, child: LoadingState()),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 12),
            sliver: SliverToBoxAdapter(
              child: SectionTitle('Akses cepat', onAction: null),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            sliver: SliverToBoxAdapter(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final buttons = [
                    _ActionButton(
                      icon: Icons.add_task_rounded,
                      label: 'Tambah tugas',
                      color: AppColors.steel,
                      onTap: () => _showQuickTodo(context, ref),
                    ),
                    _ActionButton(
                      icon: Icons.payments_outlined,
                      label: 'Catat biaya',
                      color: AppColors.sage,
                      onTap: () => _showQuickFinance(context, ref),
                    ),
                    _ActionButton(
                      icon: Icons.fitness_center_rounded,
                      label: 'Latihan',
                      color: AppColors.teal,
                      onTap: () => onNavigate(2),
                    ),
                  ];
                  return Row(
                    children: [
                      for (var i = 0; i < buttons.length; i++) ...[
                        Expanded(child: buttons[i]),
                        if (i < buttons.length - 1) const SizedBox(width: 10),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 12),
            sliver: SliverToBoxAdapter(
              child: SectionTitle(
                'Tugas hari ini',
                action: 'Semua',
                onAction: () => onNavigate(5),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            sliver: SliverToBoxAdapter(
              child: tasks.when(
                loading: () => const AppCard(
                  child: SizedBox(height: 80, child: LoadingState()),
                ),
                error: (_, __) => const AppCard(
                  child: EmptyState(
                    title: 'Tugas belum tersedia',
                    message: 'Tarik layar untuk memuat ulang.',
                    icon: Icons.task_alt_rounded,
                  ),
                ),
                data: (items) {
                  final now = DateTime.now();
                  final today = items
                      .where((task) {
                        final date = _date(task['due_at'] ?? task['starts_at']);
                        return date != null &&
                            date.year == now.year &&
                            date.month == now.month &&
                            date.day == now.day;
                      })
                      .take(4)
                      .toList();
                  return AppCard(
                    padding: EdgeInsets.zero,
                    child: today.isEmpty
                        ? const EmptyState(
                            title: 'Hari cukup lapang',
                            message: 'Belum ada tugas dengan jadwal hari ini.',
                            icon: Icons.wb_sunny_outlined,
                          )
                        : Column(
                            children: [
                              for (var i = 0; i < today.length; i++)
                                _TaskRow(
                                  task: today[i],
                                  last: i == today.length - 1,
                                  onTap: () => onNavigate(5),
                                ),
                            ],
                          ),
                  );
                },
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 12),
            sliver: SliverToBoxAdapter(
              child: SectionTitle(
                'Transaksi terbaru',
                action: 'Semua',
                onAction: () => onNavigate(3),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            sliver: SliverToBoxAdapter(
              child: transactions.when(
                loading: () => const AppCard(
                  child: SizedBox(height: 80, child: LoadingState()),
                ),
                error: (_, __) => const AppCard(
                  child: EmptyState(
                    title: 'Transaksi belum tersedia',
                    message: 'Tarik layar untuk memuat ulang.',
                    icon: Icons.receipt_long_outlined,
                  ),
                ),
                data: (items) => AppCard(
                  padding: EdgeInsets.zero,
                  child: items.isEmpty
                      ? const EmptyState(
                          title: 'Belum ada transaksi',
                          message:
                              'Catat pengeluaran atau pemasukan pertamamu.',
                          icon: Icons.receipt_long_outlined,
                        )
                      : Column(
                          children: [
                            for (var i = 0; i < items.take(4).length; i++)
                              _TransactionRow(
                                transaction: items[i],
                                last: i == items.take(4).length - 1,
                              ),
                          ],
                        ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 12),
            sliver: SliverToBoxAdapter(
              child: SectionTitle(
                'Jadwal hari ini',
                action: 'Kalender',
                onAction: () => onNavigate(1),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            sliver: SliverToBoxAdapter(
              child: calendar.when(
                loading: () => const AppCard(
                  child: SizedBox(height: 70, child: LoadingState()),
                ),
                error: (error, _) => AppCard(
                  child: LoadError(
                    message: ref.read(apiProvider).errorMessage(error),
                    onRetry: () =>
                        ref.invalidate(calendarEventsProvider(DateTime.now())),
                  ),
                ),
                data: (items) {
                  final now = DateTime.now();
                  final today = items.where((event) {
                    final date = _date(event['date']);
                    return date != null &&
                        date.year == now.year &&
                        date.month == now.month &&
                        date.day == now.day;
                  }).toList();
                  if (today.isEmpty) {
                    return const AppCard(
                      child: EmptyState(
                        title: 'Hari ini cukup lapang',
                        message: 'Jadwal dari tugas, aktivitas, dan latihan akan tampil di sini.',
                        icon: Icons.event_available_rounded,
                      ),
                    );
                  }
                  return AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final event in today)
                          ListTile(
                            leading: Icon(
                              _eventIcon(event['type']),
                              color: AppColors.steel,
                            ),
                            title: Text(
                              '${event['title'] ?? 'Kegiatan'}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${event['type'] ?? ''} · ${event['starts_at'] ?? 'Sepanjang hari'}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => onNavigate(
                              event['type'] == 'workout'
                                  ? 2
                                  : event['type'] == 'transaction'
                                  ? 3
                                  : 1,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 12),
            sliver: SliverToBoxAdapter(
              child: SectionTitle(
                'Aktivitas terbaru',
                action: 'Semua',
                onAction: () => onNavigate(4),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            sliver: SliverToBoxAdapter(
              child: ref
                  .watch(notificationsProvider)
                  .when(
                    loading: () => const AppCard(
                      child: SizedBox(height: 75, child: LoadingState()),
                    ),
                    error: (error, _) => AppCard(
                      child: LoadError(
                        message: ref.read(apiProvider).errorMessage(error),
                        onRetry: () => ref.invalidate(notificationsProvider),
                      ),
                    ),
                    data: (items) => items.isEmpty
                        ? const AppCard(
                            child: EmptyState(
                              title: 'Belum ada aktivitas terbaru',
                              message: 'Notifikasi dan pembaruan akan muncul di sini.',
                              icon: Icons.notifications_none_rounded,
                            ),
                          )
                        : AppCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                for (final item in items.take(3))
                                  ListTile(
                                    leading: const Icon(
                                      Icons.notifications_none_rounded,
                                      color: AppColors.steel,
                                    ),
                                    title: Text(
                                      '${item['title'] ?? 'Notifikasi'}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: item['body'] == null
                                        ? null
                                        : Text(
                                            '${item['body']}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                    onTap: () => onNavigate(4),
                                  ),
                              ],
                            ),
                          ),
                  ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 116),
          ),
        ],
      ),
    );
  }
}

class _DailyHero extends StatelessWidget {
  const _DailyHero({required this.data});
  final Map<String, dynamic> data;
  @override
  Widget build(BuildContext context) {
    final tasks = data['tasks'] as Map? ?? {};
    final total = _int(tasks['total']);
    final complete = _int(tasks['completed']);
    final progress = total == 0
        ? 0.0
        : (complete / total).clamp(0, 1).toDouble();
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navy, AppColors.steel],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x25172B45),
            blurRadius: 24,
            offset: Offset(0, 10),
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
                  'PROGRES HARIAN',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              Icon(
                Icons.auto_awesome_outlined,
                color: Colors.white.withValues(alpha: .7),
                size: 19,
              ),
            ],
          ),
          const SizedBox(height: 19),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 76,
                height: 76,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 6,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.white.withValues(alpha: .16),
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      total == 0
                          ? 'Mulai dari satu hal kecil'
                          : '$complete dari $total tugas selesai',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      total == 0 ? 'Tugas terjadwalmu akan tampil di sini.' : 'Ringkasan ini menghitung tugas hari ini yang dikirim backend.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .73),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _HeroLabel(
                icon: Icons.check_rounded,
                label: '${_int(tasks['completed'])} tugas',
              ),
              const SizedBox(width: 12),
              const Spacer(),
              Text(
                DateFormat('d MMM').format(DateTime.now()),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .65),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroLabel extends StatelessWidget {
  const _HeroLabel({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 14, color: Colors.white70),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
    ],
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    required this.accent,
    required this.onTap,
  });
  final String label, value, detail;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(15),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: .11),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accent, size: 17),
            ),
            const Spacer(),
            const Icon(
              Icons.arrow_outward_rounded,
              size: 14,
              color: AppColors.secondaryText,
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: value.length > 9 ? 18 : 23,
                fontWeight: FontWeight.w600,
                letterSpacing: -.6,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
            Text(
              detail,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 104,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .11),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 9),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.task, required this.last, required this.onTap});
  final Map<String, dynamic> task;
  final bool last;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final completed = task['status'] == 'completed';
    final date = _date(task['due_at'] ?? task['starts_at']);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: completed ? AppColors.success : Colors.transparent,
                border: Border.all(
                  color: completed ? AppColors.success : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: completed
                  ? const Icon(Icons.check, size: 13, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${task['title'] ?? 'Tugas'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      decoration: completed ? TextDecoration.lineThrough : null,
                      color: completed
                          ? AppColors.secondaryText
                          : AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${task['category']?['name'] ?? 'Umum'}${date == null ? '' : '  ·  ${DateFormat('HH:mm').format(date)}'}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            Pill(
              label: _priorityLabel(task['priority']),
              color: _priorityColor(task['priority']),
            ),
            if (!last) ...[const SizedBox(width: 10), const SizedBox(width: 1)],
          ],
        ),
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.transaction, required this.last});
  final Map<String, dynamic> transaction;
  final bool last;
  @override
  Widget build(BuildContext context) {
    final type = transaction['type'] as String? ?? '';
    final income = type == 'income';
    final date = _date(transaction['occurred_at']);
    final accent = income ? AppColors.success : AppColors.danger;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              income ? Icons.south_west_rounded : Icons.north_east_rounded,
              color: accent,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${transaction['merchant'] ?? (type == 'transfer'
                          ? 'Transfer'
                          : type == 'income'
                          ? 'Pemasukan'
                          : 'Pengeluaran')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${transaction['category'] ?? (type == 'transfer' ? 'Transfer' : 'Tanpa kategori')}${date == null ? '' : '  ·  ${DateFormat('d MMM').format(date)}'}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.secondaryText,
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
                : ''}${_currency(transaction['amount'], transaction['currency'])}',
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _NextSessionCard extends StatelessWidget {
  const _NextSessionCard({required this.session});
  final Map<String, dynamic>? session;
  @override
  Widget build(BuildContext context) {
    if (session == null)
      return const AppCard(
        child: EmptyState(
          title: 'Belum ada jadwal latihan',
          message: 'Jadwalkan latihan agar muncul di sini.',
          icon: Icons.fitness_center_rounded,
        ),
      );
    final date = DateTime.tryParse('${session!['scheduled_date']}');
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.fitness_center_rounded,
              color: AppColors.teal,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${session!['session_name'] ?? 'Latihan'}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${date == null ? '' : DateFormat('EEEE, d MMM', 'id_ID').format(date)}  ·  ${(session!['scheduled_time'] as String? ?? '').substring(0, (session!['scheduled_time'] as String? ?? '').length >= 5 ? 5 : (session!['scheduled_time'] as String? ?? '').length)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.secondaryText,
          ),
        ],
      ),
    );
  }
}

IconData _eventIcon(dynamic type) => switch (type) {
  'task' => Icons.task_alt_rounded,
  'workout' => Icons.fitness_center_rounded,
  'activity' => Icons.bolt_rounded,
  'transaction' => Icons.payments_outlined,
  _ => Icons.event_outlined,
};

Future<void> _showQuickTodo(BuildContext context, WidgetRef ref) async {
  final title = TextEditingController();
  final formKey = GlobalKey<FormState>();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _QuickSheet(
      title: 'Tambah tugas',
      icon: Icons.add_task_rounded,
      builder: (busy, setBusy) => Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: title,
              autofocus: true,
              maxLength: 180,
              decoration: const InputDecoration(
                labelText: 'Apa yang perlu dilakukan?',
                hintText: 'Contoh: Kirim laporan ke tim',
                counterText: '',
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Judul tugas wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setBusy(true);
                        try {
                          await ref.read(apiProvider).post('/quick/todo', {
                            'title': title.text.trim(),
                          });
                          ref.invalidate(dashboardProvider);
                          ref.invalidate(dashboardTasksProvider);
                          ref.invalidate(allTasksProvider);
                          if (sheetContext.mounted) Navigator.pop(sheetContext);
                          if (context.mounted)
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Tugas berhasil ditambahkan.'),
                              ),
                            );
                        } catch (e) {
                          setBusy(false);
                          if (sheetContext.mounted)
                            ScaffoldMessenger.of(sheetContext).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ref.read(apiProvider).errorMessage(e),
                                ),
                              ),
                            );
                        }
                      },
                child: busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Simpan tugas'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  title.dispose();
}

Future<void> _showQuickFinance(BuildContext context, WidgetRef ref) async {
  final walletsAsync = ref.read(walletsProvider);
  List<Map<String, dynamic>> wallets = [];
  try {
    wallets = await walletsAsync.when(
      data: (v) async => v,
      loading: () async => await ref.read(walletsProvider.future),
      error: (_, __) async => [],
    );
  } catch (_) {}
  if (!context.mounted) return;
  if (wallets.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tambahkan dompet terlebih dahulu di menu Keuangan.'),
      ),
    );
    return;
  }
  final amount = TextEditingController();
  final note = TextEditingController();
  final formKey = GlobalKey<FormState>();
  var selectedWallet = '${wallets.first['id']}';
  var selectedType = 'expense';
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, localSetState) => _QuickSheet(
        title: 'Catat transaksi',
        icon: Icons.payments_outlined,
        builder: (busy, setBusy) => Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  for (final entry in [
                    ('expense', 'Pengeluaran'),
                    ('income', 'Pemasukan'),
                  ])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(entry.$2),
                          selected: selectedType == entry.$1,
                          onSelected: (_) =>
                              localSetState(() => selectedType = entry.$1),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Nominal (Rp)',
                  prefixText: 'Rp ',
                ),
                validator: (v) {
                  final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                  return n == null || n <= 0
                      ? 'Masukkan nominal yang valid.'
                      : null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedWallet,
                decoration: const InputDecoration(
                  labelText: 'Dompet',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                ),
                items: [
                  for (final wallet in wallets)
                    DropdownMenuItem(
                      value: '${wallet['id']}',
                      child: Text('${wallet['name']} · ${wallet['currency']}'),
                    ),
                ],
                onChanged: (v) => localSetState(() {
                  if (v != null) selectedWallet = v;
                }),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: note,
                maxLength: 1000,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: busy
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setBusy(true);
                          try {
                            await ref.read(apiProvider).post('/quick/finance', {
                              'type': selectedType,
                              'amount': amount.text.replaceAll(',', '.'),
                              'wallet_id': int.parse(selectedWallet),
                              'note': note.text.trim().isEmpty
                                  ? null
                                  : note.text.trim(),
                              'idempotency_key': DateTime.now()
                                  .microsecondsSinceEpoch
                                  .toString(),
                            });
                            ref.invalidate(dashboardProvider);
                            ref.invalidate(dashboardTransactionsProvider);
                            ref.invalidate(transactionsProvider);
                            ref.invalidate(walletsProvider);
                            if (sheetContext.mounted)
                              Navigator.pop(sheetContext);
                            if (context.mounted)
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Transaksi berhasil dicatat.'),
                                ),
                              );
                          } catch (e) {
                            setBusy(false);
                            if (sheetContext.mounted)
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ref.read(apiProvider).errorMessage(e),
                                  ),
                                ),
                              );
                          }
                        },
                  child: busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan transaksi'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  amount.dispose();
  note.dispose();
}

typedef _SheetContentBuilder = Widget Function(
  bool busy,
  void Function(bool) setBusy,
);

class _QuickSheet extends StatefulWidget {
  const _QuickSheet({
    required this.title,
    required this.icon,
    required this.builder,
  });
  final String title;
  final IconData icon;
  final _SheetContentBuilder builder;
  @override
  State<_QuickSheet> createState() => _QuickSheetState();
}

class _QuickSheetState extends State<_QuickSheet> {
  bool _busy = false;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: Container(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(widget.icon, color: AppColors.steel),
                const SizedBox(width: 10),
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 18),
            widget.builder(_busy, (value) => setState(() => _busy = value)),
          ],
        ),
      ),
    ),
  );
}

int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;
DateTime? _date(dynamic value) =>
    value is String ? DateTime.tryParse(value) : null;

String _currency(dynamic value, dynamic currency) {
  final amount = double.tryParse('$value') ?? 0;
  final code = currency?.toString() ?? 'IDR';
  final formatted = NumberFormat.currency(
    locale: 'id_ID',
    symbol: code == 'IDR' ? 'Rp ' : '$code ',
    decimalDigits: code == 'IDR' ? 0 : 2,
  ).format(amount);
  return formatted;
}

String _priorityLabel(dynamic value) => switch (value) {
  'urgent' => 'Penting',
  'high' => 'Tinggi',
  'low' => 'Ringan',
  _ => 'Normal',
};
Color _priorityColor(dynamic value) => switch (value) {
  'urgent' => AppColors.danger,
  'high' => AppColors.warning,
  'low' => AppColors.success,
  _ => AppColors.steel,
};
