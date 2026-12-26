import 'package:flutter/material.dart';

/// The tabs of the app. To add a tab: add a value here and a case in
/// `AppShell` - routing and navigation pick it up automatically.
enum AppTab {
  timetable(
    path: '/timetable',
    label: 'Plan zajęć',
    icon: Icons.calendar_month_outlined,
    selectedIcon: Icons.calendar_month_rounded,
  ),
  updates(
    path: '/updates',
    label: 'Aktualizacje',
    icon: Icons.notifications_none_rounded,
    selectedIcon: Icons.notifications_rounded,
  ),
  groups(
    path: '/groups',
    label: 'Moje grupy',
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups_rounded,
  ),
  settings(
    path: '/settings',
    label: 'Ustawienia',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings_rounded,
  );

  const AppTab({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Matches a route name such as "/updates" or "/updates?x=1".
  static AppTab? fromPath(String? name) {
    if (name == null) return null;
    final path = Uri.tryParse(name)?.path ?? name;
    for (final tab in values) {
      if (tab.path == path) return tab;
    }
    return null;
  }
}
