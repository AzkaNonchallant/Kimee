import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/analytics/analytics_screen.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/login_screen.dart';
import 'features/calendar/calendar_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/finance/finance_screen.dart';
import 'features/finance/imports_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/tasks/tasks_screen.dart';
import 'features/workout/workout_screen.dart';

class AppBootstrapScreen extends ConsumerStatefulWidget {
  const AppBootstrapScreen({super.key});
  @override
  ConsumerState<AppBootstrapScreen> createState() => _AppBootstrapScreenState();
}

class _AppBootstrapScreenState extends ConsumerState<AppBootstrapScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    return auth.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => const LoginScreen(),
      data: (session) =>
          session == null ? const LoginScreen() : const AppShell(),
    );
  }
}

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});
  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _selected = 0;
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < 700;
    return Scaffold(
      body: Stack(
        children: [
          if (!compact)
            Row(
              children: [
                _SideNavigation(
                  selected: _selected,
                  onSelect: (index) => setState(() => _selected = index),
                ),
                Expanded(
                  child: IndexedStack(
                    index: _selected,
                    children: [
                      DashboardScreen(
                        onNavigate: (index) =>
                            setState(() => _selected = index),
                      ),
                      const CalendarScreen(),
                      const WorkoutScreen(),
                      const FinanceScreen(),
                      const ProfileScreen(),
                      TasksScreen(onBack: () => setState(() => _selected = 0)),
                      AnalyticsScreen(
                        onBack: () => setState(() => _selected = 0),
                      ),
                      ImportsScreen(
                        onBack: () => setState(() => _selected = 3),
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            IndexedStack(
              index: _selected,
              children: [
                DashboardScreen(
                  onNavigate: (index) => setState(() => _selected = index),
                ),
                const CalendarScreen(),
                const WorkoutScreen(),
                const FinanceScreen(),
                const ProfileScreen(),
                TasksScreen(onBack: () => setState(() => _selected = 0)),
                AnalyticsScreen(onBack: () => setState(() => _selected = 0)),
                ImportsScreen(onBack: () => setState(() => _selected = 3)),
              ],
            ),
          if (compact)
            Positioned(
              left: 16,
              right: 16,
              bottom: 8 + MediaQuery.paddingOf(context).bottom,
              child: _FloatingNavigation(
                selected: _selected < 5 ? _selected : 0,
                onSelect: (index) => setState(() => _selected = index),
              ),
            ),
        ],
      ),
    );
  }
}

class _FloatingNavigation extends StatelessWidget {
  const _FloatingNavigation({required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;
  static const _items = [
    (Icons.grid_view_rounded, 'Home'),
    (Icons.calendar_month_rounded, 'Kalender'),
    (Icons.fitness_center_rounded, 'Latihan'),
    (Icons.account_balance_wallet_rounded, 'Uang'),
    (Icons.person_rounded, 'Profil'),
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(23),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .86),
          borderRadius: BorderRadius.circular(23),
          border: Border.all(color: Colors.white.withValues(alpha: .8)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14172B45),
              blurRadius: 26,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: _NavItem(
                  icon: _items[i].$1,
                  label: _items[i].$2,
                  selected: selected == i,
                  onTap: () => onSelect(i),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.navy.withValues(alpha: .08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.navy : AppColors.secondaryText,
              size: 20,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 9,
                color: selected ? AppColors.navy : AppColors.secondaryText,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SideNavigation extends StatelessWidget {
  const _SideNavigation({required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;
  static const _items = [
    (Icons.grid_view_rounded, 'Beranda'),
    (Icons.calendar_month_rounded, 'Kalender'),
    (Icons.fitness_center_rounded, 'Latihan'),
    (Icons.account_balance_wallet_rounded, 'Keuangan'),
    (Icons.person_rounded, 'Profil'),
  ];
  @override
  Widget build(BuildContext context) => Container(
    width: 224,
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(right: BorderSide(color: AppColors.border)),
    ),
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 30, 24, 36),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.navy, AppColors.steel],
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.balance_rounded,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 11),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LIFETRACK',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      'Life, in Balance.',
                      style: TextStyle(
                        fontSize: 9,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          for (var i = 0; i < _items.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              child: ListTile(
                selected: selected == i,
                selectedTileColor: AppColors.mist.withValues(alpha: .45),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: Icon(
                  _items[i].$1,
                  color: selected == i
                      ? AppColors.navy
                      : AppColors.secondaryText,
                  size: 20,
                ),
                title: Text(
                  _items[i].$2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected == i
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: selected == i
                        ? AppColors.navy
                        : AppColors.secondaryText,
                  ),
                ),
                onTap: () => onSelect(i),
              ),
            ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'LIFETRACK · v1.0',
              style: TextStyle(
                fontSize: 10,
                color: AppColors.secondaryText.withValues(alpha: .7),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
