import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/components.dart';
import 'calendar_controller.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});
  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selected = DateTime.now();
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(calendarEventsProvider(_month));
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
                      'Kalender',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Semua rencana, di satu pandangan.',
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: () => _showAdd(context),
                icon: const Icon(Icons.add_rounded),
                tooltip: 'Tambah tugas',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.steel,
            onRefresh: () async =>
                ref.invalidate(calendarEventsProvider(_month)),
            child: events.when(
              loading: () => const LoadingState(),
              error: (error, _) => LoadError(
                message: ref.read(apiProvider).errorMessage(error),
                onRetry: () => ref.invalidate(calendarEventsProvider(_month)),
              ),
              data: (items) {
                final monthEvents = items
                    .where(
                      (event) =>
                          _sameMonth(_date(event['date']) ?? _month, _month),
                    )
                    .toList();
                final selectedEvents = monthEvents
                    .where(
                      (event) =>
                          _sameDay(_date(event['date']) ?? _month, _selected) &&
                          (_filter == 'all' || event['type'] == _filter),
                    )
                    .toList();
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                  children: [
                    _CalendarCard(
                      month: _month,
                      selected: _selected,
                      events: monthEvents,
                      onPrevious: () => setState(
                        () => _month = DateTime(_month.year, _month.month - 1),
                      ),
                      onNext: () => setState(
                        () => _month = DateTime(_month.year, _month.month + 1),
                      ),
                      onSelect: (date) => setState(() => _selected = date),
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final entry in [
                            ('all', 'Semua'),
                            ('task', 'Tugas'),
                            ('activity', 'Aktivitas'),
                            ('workout', 'Latihan'),
                            ('transaction', 'Transaksi'),
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 7),
                              child: ChoiceChip(
                                label: Text(entry.$2),
                                selected: _filter == entry.$1,
                                onSelected: (_) =>
                                    setState(() => _filter = entry.$1),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SectionTitle(
                      DateFormat('EEEE, d MMMM', 'id_ID').format(_selected),
                      subtitle: '${selectedEvents.length} kegiatan terjadwal',
                    ),
                    const SizedBox(height: 12),
                    if (selectedEvents.isEmpty)
                      const AppCard(
                        child: EmptyState(
                          title: 'Hari ini cukup lapang',
                          message: 'Belum ada kegiatan di tanggal ini.',
                          icon: Icons.event_available_rounded,
                        ),
                      )
                    else
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (var i = 0; i < selectedEvents.length; i++)
                              _EventRow(
                                event: selectedEvents[i],
                                last: i == selectedEvents.length - 1,
                              ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showAdd(BuildContext context) async {
    final title = TextEditingController();
    final form = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheet) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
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
                    'Tambah tugas ke kalender',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: title,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Judul tugas'),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Judul wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () async {
                      if (!form.currentState!.validate()) return;
                      final api = ref.read(apiProvider);
                      try {
                        await api.post('/quick/todo', {
                          'title': title.text.trim(),
                          'due_at': DateTime(
                            _selected.year,
                            _selected.month,
                            _selected.day,
                            9,
                          ).toIso8601String(),
                        });
                        ref.invalidate(calendarEventsProvider(_month));
                        if (sheet.mounted) Navigator.pop(sheet);
                      } catch (e) {
                        if (sheet.mounted)
                          ScaffoldMessenger.of(sheet).showSnackBar(
                            SnackBar(content: Text(api.errorMessage(e))),
                          );
                      }
                    },
                    child: const Text('Simpan tugas'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    title.dispose();
  }
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard({
    required this.month,
    required this.selected,
    required this.events,
    required this.onPrevious,
    required this.onNext,
    required this.onSelect,
  });
  final DateTime month, selected;
  final List<Map<String, dynamic>> events;
  final VoidCallback onPrevious, onNext;
  final ValueChanged<DateTime> onSelect;
  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month, 1);
    final start = first.subtract(Duration(days: (first.weekday + 6) % 7));
    final days = List.generate(42, (i) => start.add(Duration(days: i)));
    final counts = <String, int>{};
    for (final event in events) {
      final date = '${event['date']}';
      counts[date] = (counts[date] ?? 0) + 1;
    }
    return AppCard(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onPrevious,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  DateFormat('MMMM yyyy', 'id_ID').format(month),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                onPressed: onNext,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final day in ['S', 'S', 'R', 'K', 'J', 'S', 'M'])
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        day,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.secondaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          for (var row = 0; row < 6; row++)
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  _DayCell(
                    date: days[row * 7 + col],
                    month: month,
                    selected: selected,
                    count: counts[_dateKey(days[row * 7 + col])] ?? 0,
                    onTap: onSelect,
                  ),
              ],
            ),
          const SizedBox(height: 11),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Legend(color: AppColors.steel, label: 'Tugas'),
              const SizedBox(width: 14),
              _Legend(color: AppColors.teal, label: 'Latihan'),
              const SizedBox(width: 14),
              _Legend(color: AppColors.sage, label: 'Aktivitas'),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.month,
    required this.selected,
    required this.count,
    required this.onTap,
  });
  final DateTime date, month, selected;
  final int count;
  final ValueChanged<DateTime> onTap;
  @override
  Widget build(BuildContext context) {
    final current = date.month == month.month;
    final active = _sameDay(date, selected);
    return Expanded(
      child: InkWell(
        onTap: () => onTap(date),
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: 48,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: active ? AppColors.navy : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  color: active
                      ? Colors.white
                      : current
                      ? AppColors.navy
                      : AppColors.secondaryText.withValues(alpha: .45),
                ),
              ),
              const SizedBox(height: 4),
              if (count > 0)
                Container(
                  width: 4 + count.clamp(0, 3) * 2.0,
                  height: 4,
                  decoration: BoxDecoration(
                    color: active ? Colors.white : AppColors.steel,
                    borderRadius: BorderRadius.circular(5),
                  ),
                )
              else
                const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 5),
      Text(
        label,
        style: const TextStyle(fontSize: 9, color: AppColors.secondaryText),
      ),
    ],
  );
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event, required this.last});
  final Map<String, dynamic> event;
  final bool last;
  @override
  Widget build(BuildContext context) {
    final type = '${event['type']}';
    final color = switch (type) {
      'task' => AppColors.steel,
      'activity' => AppColors.sage,
      'workout' => AppColors.teal,
      'transaction' => AppColors.warning,
      _ => AppColors.info,
    };
    final icon = switch (type) {
      'task' => Icons.check_circle_outline_rounded,
      'activity' => Icons.bolt_rounded,
      'workout' => Icons.fitness_center_rounded,
      'transaction' => Icons.payments_outlined,
      _ => Icons.event_outlined,
    };
    final start = DateTime.tryParse('${event['starts_at'] ?? ''}');
    final label = switch (type) {
      'task' => 'Tugas',
      'activity' => 'Aktivitas',
      'workout' => 'Latihan',
      'transaction' => 'Transaksi',
      _ => type,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .11),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${event['title'] ?? label}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${start == null ? 'Sepanjang hari' : DateFormat('HH:mm').format(start)} · $label',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          if (event['status'] != null)
            Pill(label: '${event['status']}', color: color),
        ],
      ),
    );
  }
}

String _dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
DateTime? _date(dynamic value) =>
    value is String ? DateTime.tryParse(value) : null;
bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
bool _sameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;
