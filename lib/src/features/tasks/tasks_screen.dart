import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/components.dart';
import '../dashboard/dashboard_controller.dart';
import 'tasks_controller.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key, required this.onBack});
  final VoidCallback onBack;
  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  String _filter = 'all';
  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(allTasksProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PageHeader(
          title: 'Tugas',
          subtitle: 'Satu per satu, semua bisa selesai.',
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back_rounded),
                tooltip: 'Kembali',
              ),
              IconButton.filledTonal(
                onPressed: () => _addTask(context),
                icon: const Icon(Icons.add_rounded),
                tooltip: 'Tambah tugas',
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              for (final filter in [
                ('all', 'Semua'),
                ('pending', 'Belum selesai'),
                ('in_progress', 'Berjalan'),
                ('completed', 'Selesai'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter.$2),
                    selected: _filter == filter.$1,
                    onSelected: (_) => setState(() => _filter = filter.$1),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: tasks.when(
            loading: () => const LoadingState(),
            error: (error, _) => LoadError(
              message: ref.read(apiProvider).errorMessage(error),
              onRetry: () => ref.invalidate(allTasksProvider),
            ),
            data: (items) {
              final filtered = _filter == 'all'
                  ? items
                  : items.where((task) => task['status'] == _filter).toList();
              if (filtered.isEmpty)
                return const EmptyState(
                  title: 'Belum ada tugas di sini',
                  message:
                      'Tambahkan satu hal yang ingin kamu selesaikan hari ini.',
                  icon: Icons.task_alt_rounded,
                );
              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(allTasksProvider),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 100),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _TaskCard(
                    task: filtered[index],
                    onComplete: () async {
                      final api = ref.read(apiProvider);
                      try {
                        await api.post(
                          '/tasks/${filtered[index]['id']}/complete',
                        );
                        ref.invalidate(allTasksProvider);
                        ref.invalidate(dashboardProvider);
                      } catch (error) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(api.errorMessage(error))),
                          );
                        }
                      }
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _addTask(BuildContext context) async {
    final title = TextEditingController();
    final formKey = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _SimpleTaskSheet(
        title: title,
        formKey: formKey,
        onSave: () async {
          final api = ref.read(apiProvider);
          try {
            await api.post('/quick/todo', {'title': title.text.trim()});
            ref.invalidate(allTasksProvider);
            ref.invalidate(dashboardProvider);
            if (sheetContext.mounted) Navigator.pop(sheetContext);
          } catch (error) {
            if (sheetContext.mounted)
              ScaffoldMessenger.of(
                sheetContext,
              ).showSnackBar(SnackBar(content: Text(api.errorMessage(error))));
          }
        },
      ),
    );
    title.dispose();
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({
    required this.title,
    required this.subtitle,
    required this.action,
  });
  final String title, subtitle;
  final Widget action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        action,
      ],
    ),
  );
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onComplete});
  final Map<String, dynamic> task;
  final VoidCallback onComplete;
  @override
  Widget build(BuildContext context) {
    final complete = task['status'] == 'completed';
    final due = DateTime.tryParse('${task['due_at'] ?? ''}');
    final priority = task['priority'];
    final color = switch (priority) {
      'urgent' => AppColors.danger,
      'high' => AppColors.warning,
      'low' => AppColors.success,
      _ => AppColors.steel,
    };
    final label = switch (task['status']) {
      'completed' => 'Selesai',
      'in_progress' => 'Berjalan',
      'cancelled' => 'Dibatalkan',
      _ => 'Menunggu',
    };
    return AppCard(
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: complete ? null : onComplete,
            borderRadius: BorderRadius.circular(30),
            child: Container(
              width: 23,
              height: 23,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: complete ? AppColors.success : Colors.white,
                border: Border.all(
                  color: complete ? AppColors.success : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: complete
                  ? const Icon(Icons.check, size: 15, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${task['title']}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    decoration: complete ? TextDecoration.lineThrough : null,
                    color: complete ? AppColors.secondaryText : AppColors.navy,
                  ),
                ),
                if ((task['description'] as String?)?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${task['description']}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Pill(
                      label: label,
                      color: complete ? AppColors.success : AppColors.steel,
                    ),
                    Pill(label: _priority(priority), color: color),
                    if (due != null)
                      Pill(
                        label: DateFormat('d MMM, HH:mm').format(due),
                        color: AppColors.secondaryText,
                        icon: Icons.schedule_rounded,
                      ),
                    if (task['category']?['name'] != null)
                      Pill(
                        label: '${task['category']['name']}',
                        color: AppColors.analytics,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (!complete)
            IconButton(
              tooltip: 'Tandai selesai',
              onPressed: onComplete,
              icon: const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.steel,
              ),
            ),
        ],
      ),
    );
  }
}

String _priority(dynamic priority) => switch (priority) {
  'urgent' => 'Penting',
  'high' => 'Tinggi',
  'low' => 'Ringan',
  _ => 'Normal',
};

class _SimpleTaskSheet extends StatefulWidget {
  const _SimpleTaskSheet({
    required this.title,
    required this.formKey,
    required this.onSave,
  });
  final TextEditingController title;
  final GlobalKey<FormState> formKey;
  final Future<void> Function() onSave;
  @override
  State<_SimpleTaskSheet> createState() => _SimpleTaskSheetState();
}

class _SimpleTaskSheetState extends State<_SimpleTaskSheet> {
  bool _busy = false;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: Container(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: widget.formKey,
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
                'Tambah tugas',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: widget.title,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Judul tugas'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Judul wajib diisi.' : null,
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: _busy
                    ? null
                    : () async {
                        if (!widget.formKey.currentState!.validate()) return;
                        setState(() => _busy = true);
                        await widget.onSave();
                        if (mounted) setState(() => _busy = false);
                      },
                child: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
