import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/components.dart';
import '../dashboard/dashboard_controller.dart';
import 'workout_controller.dart';

class WorkoutScreen extends ConsumerWidget {
  const WorkoutScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(workoutPlansProvider);
    final sessions = ref.watch(workoutSessionsProvider);
    final exercises = ref.watch(exercisesProvider);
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
                      'Latihan',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Kuat dengan caramu sendiri.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: () => _newSession(context, ref),
                tooltip: 'Mulai latihan',
                icon: const Icon(Icons.play_arrow_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.steel,
            onRefresh: () async {
              ref.invalidate(workoutPlansProvider);
              ref.invalidate(workoutSessionsProvider);
              ref.invalidate(exercisesProvider);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
              children: [
                plans.when(
                  loading: () => const AppCard(
                    child: SizedBox(height: 75, child: LoadingState()),
                  ),
                  error: (e, _) => AppCard(
                    child: LoadError(
                      message: ref.read(apiProvider).errorMessage(e),
                      onRetry: () => ref.invalidate(workoutPlansProvider),
                    ),
                  ),
                  data: (items) => _WeekSummary(
                    plans: items,
                    sessions: sessions.asData?.value ?? [],
                  ),
                ),
                const SizedBox(height: 24),
                SectionTitle(
                  'Program aktif',
                  subtitle: 'Rencana latihan mingguan',
                ),
                const SizedBox(height: 12),
                plans.when(
                  loading: () => const AppCard(
                    child: SizedBox(height: 90, child: LoadingState()),
                  ),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (items) => items.isEmpty
                      ? const AppCard(
                          child: EmptyState(
                            title: 'Belum ada program latihan',
                            message: 'Program latihanmu yang aktif akan muncul di sini.',
                            icon: Icons.fitness_center_rounded,
                          ),
                        )
                      : Column(
                          children: [
                            for (final plan in items)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _PlanCard(
                                  plan: plan,
                                  onTap: () =>
                                      _newSession(context, ref, plan: plan),
                                ),
                              ),
                          ],
                        ),
                ),
                const SizedBox(height: 14),
                SectionTitle(
                  'Riwayat sesi',
                  subtitle: 'Sesi yang sudah dan akan kamu jalani',
                ),
                const SizedBox(height: 12),
                sessions.when(
                  loading: () => const AppCard(
                    child: SizedBox(height: 90, child: LoadingState()),
                  ),
                  error: (e, _) => AppCard(
                    child: LoadError(
                      message: ref.read(apiProvider).errorMessage(e),
                      onRetry: () => ref.invalidate(workoutSessionsProvider),
                    ),
                  ),
                  data: (items) => items.isEmpty
                      ? const AppCard(
                          child: EmptyState(
                            title: 'Belum ada sesi',
                            message: 'Mulai sesi latihan pertamamu untuk membangun riwayat.',
                            icon: Icons.timeline_rounded,
                          ),
                        )
                      : AppCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (var i = 0; i < items.length; i++)
                                _SessionRow(
                                  session: items[i],
                                  last: i == items.length - 1,
                                ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 14),
                SectionTitle(
                  'Perpustakaan gerakan',
                  subtitle: 'Gerakan global dan gerakan milikmu',
                ),
                const SizedBox(height: 12),
                exercises.when(
                  loading: () => const AppCard(
                    child: SizedBox(height: 70, child: LoadingState()),
                  ),
                  error: (e, _) => AppCard(
                    child: LoadError(
                      message: ref.read(apiProvider).errorMessage(e),
                      onRetry: () => ref.invalidate(exercisesProvider),
                    ),
                  ),
                  data: (items) => items.isEmpty
                      ? const AppCard(
                          child: EmptyState(
                            title: 'Perpustakaan masih kosong',
                            message:
                                'Gerakan yang tersedia akan muncul di sini.',
                            icon: Icons.sports_gymnastics_rounded,
                          ),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final exercise in items)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: AppColors.border),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.fitness_center_rounded,
                                      size: 13,
                                      color: AppColors.teal,
                                    ),
                                    const SizedBox(width: 7),
                                    Text(
                                      '${exercise['name']}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    if (exercise['body_part'] != null)
                                      Text(
                                        ' · ${exercise['body_part']}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: AppColors.secondaryText,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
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

class _WeekSummary extends StatelessWidget {
  const _WeekSummary({required this.plans, required this.sessions});
  final List<Map<String, dynamic>> plans, sessions;
  @override
  Widget build(BuildContext context) {
    final week = DateTime.now().subtract(
      Duration(days: DateTime.now().weekday - 1),
    );
    final weekSessions = sessions.where((s) {
      final d = DateTime.tryParse('${s['scheduled_date'] ?? ''}');
      return d != null &&
          !d.isBefore(DateTime(week.year, week.month, week.day)) &&
          d.isBefore(
            DateTime(
              week.year,
              week.month,
              week.day,
            ).add(const Duration(days: 7)),
          );
    }).toList();
    final complete = weekSessions
        .where((s) => s['status'] == 'completed')
        .length;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'MINGGU INI',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.3,
                    color: AppColors.secondaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Pill(
                label: '$complete/${weekSessions.length} selesai',
                color: AppColors.teal,
                icon: Icons.fitness_center_rounded,
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        ['S', 'S', 'R', 'K', 'J', 'S', 'M'][i],
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: i == DateTime.now().weekday % 7
                              ? AppColors.navy
                              : AppColors.background,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${DateTime.now().subtract(Duration(days: DateTime.now().weekday - 1)).add(Duration(days: i)).day}',
                          style: TextStyle(
                            fontSize: 10,
                            color: i == DateTime.now().weekday % 7
                                ? Colors.white
                                : AppColors.navy,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: i == 1 || i == 3 || i == 5
                              ? AppColors.teal
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            '${plans.length} program aktif · ${weekSessions.length} sesi dalam 7 hari',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.onTap});
  final Map<String, dynamic> plan;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final days = (plan['days'] as List? ?? []).whereType<Map>().toList();
    final count = days.fold<int>(
      0,
      (sum, d) => sum + ((d['movements'] as List?)?.length ?? 0),
    );
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.fitness_center_rounded,
                  color: AppColors.teal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${plan['name']}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${days.length} hari latihan · $count gerakan',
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
          if ((plan['description'] as String?)?.isNotEmpty ?? false) ...[
            const SizedBox(height: 12),
            Text(
              '${plan['description']}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.secondaryText,
              ),
            ),
          ],
          if (days.isNotEmpty) ...[
            const SizedBox(height: 13),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final day in days)
                  Pill(
                    label: '${day['day_name']}',
                    color: day['day_type'] == 'rest'
                        ? AppColors.secondaryText
                        : AppColors.teal,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session, required this.last});
  final Map<String, dynamic> session;
  final bool last;
  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse('${session['scheduled_date'] ?? ''}');
    final status = '${session['status'] ?? 'scheduled'}';
    final complete = status == 'completed';
    final color = complete
        ? AppColors.success
        : status == 'skipped'
        ? AppColors.secondaryText
        : AppColors.teal;
    final movements = (session['movements'] as List? ?? []);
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
              complete ? Icons.check_rounded : Icons.fitness_center_rounded,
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
                  '${session['session_name'] ?? 'Latihan'}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${date == null ? '' : DateFormat('EEE, d MMM', 'id_ID').format(date)} · ${movements.length} gerakan',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Pill(
            label: switch (status) {
              'completed' => 'Selesai',
              'skipped' => 'Dilewati',
              'rest_day' => 'Istirahat',
              _ => 'Terjadwal',
            },
            color: color,
          ),
        ],
      ),
    );
  }
}

Future<void> _newSession(
  BuildContext context,
  WidgetRef ref, {
  Map<String, dynamic>? plan,
}) async {
  final plans = ref.read(workoutPlansProvider).asData?.value ?? [];
  if (plans.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Belum ada program latihan aktif.')),
    );
    return;
  }
  final selectedPlan = plan ?? plans.first;
  final days = (selectedPlan['days'] as List? ?? [])
      .whereType<Map>()
      .where((d) => d['day_type'] != 'rest')
      .toList();
  if (days.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Program ini belum memiliki hari latihan.')),
    );
    return;
  }
  Map<String, dynamic> selectedDay = Map<String, dynamic>.from(days.first);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) => Container(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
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
              const SizedBox(height: 20),
              Text(
                'Mulai latihan',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 15),
              Text(
                '${selectedPlan['name']}',
                style: const TextStyle(color: AppColors.secondaryText),
              ),
              const SizedBox(height: 11),
              DropdownButtonFormField<Map<String, dynamic>>(
                value: selectedDay,
                decoration: const InputDecoration(labelText: 'Hari latihan'),
                items: [
                  for (final day in days)
                    DropdownMenuItem(
                      value: Map<String, dynamic>.from(day),
                      child: Text('${day['day_name']}'),
                    ),
                ],
                onChanged: (v) =>
                    setState(() => selectedDay = v ?? selectedDay),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () async {
                  final api = ref.read(apiProvider);
                  try {
                    final date = DateFormat('yyyy-MM-dd')
                        .format(DateTime.now());
                    await api.post('/workout-sessions', {
                      'scheduled_date': date,
                      'exercise_program_day_id': selectedDay['id'],
                    });
                    ref.invalidate(workoutSessionsProvider);
                    ref.invalidate(dashboardProvider);
                    if (sheet.mounted) Navigator.pop(sheet);
                    if (context.mounted)
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sesi latihan dimulai.')),
                      );
                  } catch (e) {
                    if (sheet.mounted)
                      ScaffoldMessenger.of(sheet).showSnackBar(
                        SnackBar(content: Text(api.errorMessage(e))),
                      );
                  }
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Mulai sesi'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
