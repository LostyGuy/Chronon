import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:chronon/v1/AppSub/data/app_state.dart';
import 'package:chronon/v1/AppSub/data/schedule_models.dart';
import 'package:chronon/v1/AppSub/theme/app_theme.dart';
import 'package:chronon/v1/Shared/widgets/chronon_logo.dart';

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.phone,
    required this.tablet,
    required this.desktop,
  });

  final Widget phone;
  final Widget tablet;
  final Widget desktop;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 600) return phone;
    if (width <= 1024) return tablet;
    return desktop;
  }
}

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.appState,
    required this.location,
    required this.child,
  });

  final AppState appState;
  final String location;
  final Widget child;

  int get _selectedIndex {
    if (location.startsWith('/groups')) return 1;
    if (location.startsWith('/alerts')) return 2;
    if (location.startsWith('/settings')) return 3;
    return 0;
  }

  void _onDestinationSelected(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/timetable');
      case 1:
        context.go('/groups');
      case 2:
        context.go('/alerts');
      case 3:
        context.go('/settings');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = appState.strings;
    final destinations = [
      (icon: Icons.calendar_today_rounded, label: s.navPlan),
      (icon: Icons.group_rounded, label: s.navGroups),
      (icon: Icons.notifications_rounded, label: s.navAlerts),
      (icon: Icons.settings_rounded, label: s.navSettings),
    ];

    return ResponsiveLayout(
      phone: Scaffold(
        body: SafeArea(child: child),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: NavigationBar(
              height: 64,
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => _onDestinationSelected(context, i),
              destinations: [
                for (final d in destinations)
                  NavigationDestination(
                    icon: Icon(d.icon),
                    label: d.label,
                  ),
              ],
            ),
          ),
        ),
      ),
      tablet: Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (i) => _onDestinationSelected(context, i),
                labelType: NavigationRailLabelType.all,
                backgroundColor: AppColors.card,
                indicatorColor: AppColors.primarySoft,
                leading: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: ChrononLogo(size: 28),
                ),
                destinations: [
                  for (final d in destinations)
                    NavigationRailDestination(
                      icon: Icon(d.icon),
                      label: Text(d.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1, thickness: 1),
              Expanded(child: child),
            ],
          ),
        ),
      ),
      desktop: Scaffold(
        body: Row(
          children: [
            _DesktopSidebar(
              appState: appState,
              selectedIndex: _selectedIndex,
              onSelect: (i) => _onDestinationSelected(context, i),
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.appState,
    required this.selectedIndex,
    required this.onSelect,
  });

  final AppState appState;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final s = appState.strings;
    final destinations = [
      (icon: Icons.calendar_today_rounded, label: s.navPlan),
      (icon: Icons.group_rounded, label: s.navGroups),
      (icon: Icons.notifications_rounded, label: s.navAlerts),
      (icon: Icons.settings_rounded, label: s.navSettings),
    ];

    return Container(
      width: 240,
      color: AppColors.card,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: ChrononLogo(size: 26),
          ),
          const SizedBox(height: 18),
          FutureBuilder<List<ScheduleGroup>>(
            future: appState.repository.fetchGroups(),
            builder: (context, snapshot) {
              final groups = snapshot.data ?? [];
              if (groups.isEmpty) return const SizedBox.shrink();
              final active = groups.firstWhere(
                (g) => g.id == appState.activeGroupId,
                orElse: () => groups.first,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: active.id,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                    ),
                    items: [
                      for (final g in groups)
                        DropdownMenuItem(
                          value: g.id,
                          child: Text(
                            g.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                    ],
                    onChanged: (id) {
                      if (id != null) appState.setActiveGroup(id);
                    },
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final sub in active.subgroups)
                        ChoiceChip(
                          label: Text(sub, style: const TextStyle(fontSize: 11)),
                          selected: appState.selectedSubgroup == sub,
                          onSelected: (_) => appState.setSelectedSubgroup(sub),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < destinations.length; i++) ...[
            _SidebarNavItem(
              icon: destinations[i].icon,
              label: destinations[i].label,
              selected: i == selectedIndex,
              onTap: () => onSelect(i),
            ),
            const SizedBox(height: 4),
          ],
          const Spacer(),
          OutlinedButton.icon(
            onPressed: () async {
              await appState.signOut();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: Text(s.signOut),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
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
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? AppColors.textPrimary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
