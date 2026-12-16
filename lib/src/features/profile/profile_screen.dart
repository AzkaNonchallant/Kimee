import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/components.dart';
import '../auth/auth_controller.dart';
import 'profile_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final settings = ref.watch(settingsProvider);
    final notifications = ref.watch(notificationsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profil', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 4),
              const Text(
                'Pengaturan yang mengikuti ritmemu.',
                style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.steel,
            onRefresh: () async {
              ref.invalidate(profileProvider);
              ref.invalidate(settingsProvider);
              ref.invalidate(notificationsProvider);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
              children: [
                profile.when(
                  loading: () => const AppCard(
                    child: SizedBox(height: 90, child: LoadingState()),
                  ),
                  error: (e, _) => AppCard(
                    child: LoadError(
                      message: ref.read(apiProvider).errorMessage(e),
                      onRetry: () => ref.invalidate(profileProvider),
                    ),
                  ),
                  data: (user) => AppCard(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 27,
                          backgroundColor: AppColors.mist,
                          child: Text(
                            _initials('${user['name'] ?? ''}'),
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.navy,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${user['name'] ?? 'Pengguna'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${user['email'] ?? ''}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${user['time_zone'] ?? 'Asia/Jakarta'}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.steel,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _editProfile(context, ref, user),
                          tooltip: 'Ubah profil',
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: AppColors.steel,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const SectionTitle(
                  'Preferensi',
                  subtitle: 'Notifikasi dan ringkasan harian',
                ),
                const SizedBox(height: 12),
                settings.when(
                  loading: () => const AppCard(
                    child: SizedBox(height: 130, child: LoadingState()),
                  ),
                  error: (e, _) => AppCard(
                    child: LoadError(
                      message: ref.read(apiProvider).errorMessage(e),
                      onRetry: () => ref.invalidate(settingsProvider),
                    ),
                  ),
                  data: (data) => AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        _SettingSwitch(
                          title: 'Pengingat tugas',
                          subtitle: 'Untuk tugas yang mendekati jadwalnya',
                          icon: Icons.task_alt_rounded,
                          value: data['todo_reminders'] == true,
                          onChanged: (v) => _patchSetting(context, ref, {
                            'todo_reminders': v,
                          }),
                        ),
                        _SettingSwitch(
                          title: 'Pengingat latihan',
                          subtitle: 'Sesi latihan terjadwal',
                          icon: Icons.fitness_center_rounded,
                          value: data['workout_reminders'] == true,
                          onChanged: (v) => _patchSetting(context, ref, {
                            'workout_reminders': v,
                          }),
                        ),
                        _SettingSwitch(
                          title: 'Pengingat aktivitas',
                          subtitle: 'Rutinitas dan kebiasaan harian',
                          icon: Icons.bolt_rounded,
                          value: data['activity_reminders'] == true,
                          onChanged: (v) => _patchSetting(context, ref, {
                            'activity_reminders': v,
                          }),
                        ),
                        _SettingSwitch(
                          title: 'Ringkasan harian',
                          subtitle: 'Kilasan singkat setiap malam',
                          icon: Icons.summarize_outlined,
                          value: data['daily_summary'] == true,
                          onChanged: (v) =>
                              _patchSetting(context, ref, {'daily_summary': v}),
                        ),
                        _SettingSwitch(
                          title: 'Import transaksi',
                          subtitle: 'Ingatkan transaksi yang perlu ditinjau',
                          icon: Icons.file_download_outlined,
                          value: data['import_pending'] == true,
                          onChanged: (v) => _patchSetting(context, ref, {
                            'import_pending': v,
                          }),
                        ),
                        _SettingSwitch(
                          title: 'Push notification',
                          subtitle: 'Kirim notifikasi ke perangkat',
                          icon: Icons.notifications_active_outlined,
                          value: data['push_enabled'] == true,
                          onChanged: (v) =>
                              _patchSetting(context, ref, {'push_enabled': v}),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          leading: const Icon(
                            Icons.schedule_outlined,
                            color: AppColors.steel,
                          ),
                          title: const Text(
                            'Waktu ringkasan',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            'Waktu lokal · ${data['daily_summary_time'] ?? '20:00'}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.secondaryText,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.secondaryText,
                          ),
                          onTap: () => _pickSummaryTime(
                            context,
                            ref,
                            data['daily_summary_time'] as String? ?? '20:00',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SectionTitle(
                  'Notifikasi',
                  subtitle: 'Aktivitas terbaru',
                  action: 'Tandai dibaca',
                  onAction: () => _markAllRead(context, ref),
                ),
                const SizedBox(height: 12),
                notifications.when(
                  loading: () => const AppCard(
                    child: SizedBox(height: 70, child: LoadingState()),
                  ),
                  error: (e, _) => AppCard(
                    child: LoadError(
                      message: ref.read(apiProvider).errorMessage(e),
                      onRetry: () => ref.invalidate(notificationsProvider),
                    ),
                  ),
                  data: (items) => AppCard(
                    padding: EdgeInsets.zero,
                    child: items.isEmpty
                        ? const EmptyState(
                            title: 'Tidak ada notifikasi',
                            message: 'Kamu sudah mengetahui semuanya.',
                            icon: Icons.notifications_none_rounded,
                          )
                        : Column(
                            children: [
                              for (var i = 0; i < items.length; i++)
                                _NotificationRow(
                                  item: items[i],
                                  last: i == items.length - 1,
                                  onTap: () =>
                                      _markRead(context, ref, items[i]['id']),
                                ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 24),
                const SectionTitle('Tentang'),
                const SizedBox(height: 12),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.balance_rounded,
                          color: AppColors.steel,
                        ),
                        title: const Text(
                          'LIFETRACK',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: const Text(
                          'Life, in Balance.',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        trailing: const Text(
                          'v1.0',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(
                          Icons.logout_rounded,
                          color: AppColors.danger,
                        ),
                        title: const Text(
                          'Keluar dari akun',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.danger,
                          ),
                        ),
                        onTap: () => _logout(context, ref),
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

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });
  final String title, subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    secondary: Icon(icon, color: AppColors.steel, size: 19),
    title: Text(
      title,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    ),
    subtitle: Text(
      subtitle,
      style: const TextStyle(fontSize: 10, color: AppColors.secondaryText),
    ),
    value: value,
    activeTrackColor: AppColors.steel,
    onChanged: onChanged,
  );
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.item,
    required this.last,
    required this.onTap,
  });
  final Map<String, dynamic> item;
  final bool last;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final kind = '${item['kind'] ?? ''}';
    final icon = switch (kind) {
      'todo_reminder' => Icons.task_alt_rounded,
      'workout_reminder' => Icons.fitness_center_rounded,
      'activity_reminder' => Icons.bolt_rounded,
      'daily_summary' => Icons.summarize_outlined,
      _ => Icons.notifications_outlined,
    };
    final color = switch (kind) {
      'todo_reminder' => AppColors.steel,
      'workout_reminder' => AppColors.teal,
      'activity_reminder' => AppColors.sage,
      'daily_summary' => AppColors.analytics,
      _ => AppColors.warning,
    };
    final unread = item['read_at'] == null;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item['title'] ?? 'Notifikasi'}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: unread ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  if (item['body'] != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      '${item['body']}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (unread)
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: AppColors.info,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Future<void> _patchSetting(
  BuildContext context,
  WidgetRef ref,
  Map<String, dynamic> body,
) async {
  final api = ref.read(apiProvider);
  try {
    await api.patch('/settings', body);
    ref.invalidate(settingsProvider);
  } catch (e) {
    if (context.mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(api.errorMessage(e))));
  }
}

Future<void> _pickSummaryTime(
  BuildContext context,
  WidgetRef ref,
  String value,
) async {
  final parts = value.split(':');
  final initial = TimeOfDay(
    hour: int.tryParse(parts.first) ?? 20,
    minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
  );
  final selected = await showTimePicker(context: context, initialTime: initial);
  if (selected != null)
    await _patchSetting(context, ref, {
      'daily_summary_time':
          '${selected.hour.toString().padLeft(2, '0')}:${selected.minute.toString().padLeft(2, '0')}',
    });
}

Future<void> _markRead(BuildContext context, WidgetRef ref, dynamic id) async {
  if (id == null) return;
  final api = ref.read(apiProvider);
  try {
    await api.post('/notifications/$id/read');
    ref.invalidate(notificationsProvider);
  } catch (e) {
    if (context.mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(api.errorMessage(e))));
  }
}

Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
  final api = ref.read(apiProvider);
  try {
    await api.post('/notifications/read-all');
    ref.invalidate(notificationsProvider);
  } catch (e) {
    if (context.mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(api.errorMessage(e))));
  }
}

Future<void> _editProfile(
  BuildContext context,
  WidgetRef ref,
  Map<String, dynamic> user,
) async {
  final name = TextEditingController(text: '${user['name'] ?? ''}');
  final form = GlobalKey<FormState>();
  await showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Ubah nama'),
      content: Form(
        key: form,
        child: TextFormField(
          controller: name,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nama'),
          validator: (v) =>
              v == null || v.trim().isEmpty ? 'Nama wajib diisi.' : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () async {
            if (!form.currentState!.validate()) return;
            final api = ref.read(apiProvider);
            try {
              await api.patch('/profile', {'name': name.text.trim()});
              ref.invalidate(profileProvider);
              ref.invalidate(authProvider);
              if (dialog.mounted) Navigator.pop(dialog);
            } catch (e) {
              if (dialog.mounted)
                ScaffoldMessenger.of(dialog)
                    .showSnackBar(SnackBar(content: Text(api.errorMessage(e))));
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
  name.dispose();
}

Future<void> _logout(BuildContext context, WidgetRef ref) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Keluar dari akun?'),
      content: const Text('Kamu perlu masuk kembali untuk melihat datamu.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: const Text('Keluar'),
        ),
      ],
    ),
  );
  if (confirm != true) return;
  final api = ref.read(apiProvider);
  try {
    await api.post('/auth/logout');
  } catch (_) {}
  await api.clearToken();
  ref.invalidate(authProvider);
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return 'LT';
  return parts.take(2).map((value) => value[0].toUpperCase()).join();
}
