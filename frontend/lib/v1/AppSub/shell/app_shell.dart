import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';
import 'package:chronon/v1/Shared/widgets/chronon_logo.dart';
import 'package:chronon/v1/AppSub/app_services.dart';
import 'package:chronon/v1/AppSub/data/app_state.dart';
import 'package:chronon/v1/AppSub/data/schedule_repository.dart';
import 'package:chronon/v1/AppSub/pages/settings_tab.dart';
import 'package:chronon/v1/AppSub/pages/timetable_page.dart';
import 'package:chronon/v1/Shared/config/chronon_config.dart';
import 'package:chronon/v1/Shared/navigation/chronon_links.dart';
import 'package:chronon/v1/AppSub/shell/app_tab.dart';
import 'package:chronon/v1/AppSub/shell/placeholder_tab_page.dart';
import 'package:chronon/v1/AppSub/updates/updates_page.dart';

/// Signed-in frame: navigation rail on tablets and desktop, bottom bar on
/// phones, and the page of the [current] tab in the middle.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.services, required this.current});

  final AppServices services;
  final AppTab current;

  void _select(BuildContext context, AppTab tab) {
    if (tab != current) {
      Navigator.of(context).pushReplacementNamed(tab.path);
    }
  }

  void _signOut() => services.auth.logout();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= ChrononBreakpoints.compact;
    final extended = width >= ChrononBreakpoints.wide;
    const tabs = AppTab.values;

    final content = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: current == AppTab.timetable
              ? double.infinity
              : ChrononLayout.appContentMaxWidth,
        ),
        child: Padding(
          padding: EdgeInsets.all(
            current == AppTab.timetable
                ? 0
                : useRail ? ChrononSpacing.xl : ChrononSpacing.md,
          ),
          child: _TabBody(services: services, tab: current),
        ),
      ),
    );

    if (!useRail) {
      return Scaffold(
        // The timetable has its own top bar with the same actions.
        appBar: current == AppTab.timetable ? null : AppBar(
          // Tabs replace each other, so there is nothing to go back to.
          automaticallyImplyLeading: false,
          toolbarHeight: 52,
          title: const ChrononLogo(size: 28),
          actions: [
            const LanguageButton(),
            IconButton(
              tooltip: tr('Wyloguj się', 'Sign out'),
              icon: const Icon(Icons.logout_rounded),
              onPressed: _signOut,
            ),
          ],
        ),
        body: SafeArea(child: content),
        bottomNavigationBar: NavigationBar(
          height: 64,
          selectedIndex: current.index,
          onDestinationSelected: (i) => _select(context, tabs[i]),
          destinations: [
            for (final tab in tabs)
              NavigationDestination(
                icon: Icon(tab.icon),
                selectedIcon: Icon(tab.selectedIcon),
                label: trTab(tab.label),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            Container(
              width: extended ? 260 : 72,
              color: ChrononColors.navySurface,
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: extended
                          ? MainAxisAlignment.start
                          : MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: ChrononColors.navyBorder),
                          ),
                          child: const ChrononMark(size: 28),
                        ),
                        if (extended) ...[
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Chronon',
                                  style: ChrononTypography.title,
                                ),
                                ValueListenableBuilder<String>(
                                  valueListenable: activeGroupName,
                                  builder: (_, name, _) => Text(
                                    name.split('—').last.trim(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: ChrononTypography.caption,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Divider(),
                  const SizedBox(height: 16),
                  for (final tab in tabs)
                    _SideItem(
                      icon: tab.icon,
                      label: trTab(tab.label),
                      extended: extended,
                      selected: tab == current,
                      onTap: () => _select(context, tab),
                    ),
                  const Spacer(),
                  const Divider(),
                  const SizedBox(height: 8),
                  _SideItem(
                    icon: Icons.forum_outlined,
                    label: tr('Discord testerów', 'Testers’ Discord'),
                    extended: extended,
                    onTap: () => ChrononLinks.open(
                      ChrononConfig.discordUrl,
                      newTab: true,
                    ),
                  ),
                  const Center(child: LanguageButton()),
                  _UserItem(services: services, extended: extended),
                  _SideItem(
                    icon: Icons.logout_rounded,
                    label: tr('Wyloguj się', 'Sign out'),
                    extended: extended,
                    onTap: _signOut,
                  ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}

/// The signed-in user's nickname, from `GET /api/v1/users/profile`.
class _UserItem extends StatefulWidget {
  const _UserItem({required this.services, required this.extended});

  final AppServices services;
  final bool extended;

  @override
  State<_UserItem> createState() => _UserItemState();
}

class _UserItemState extends State<_UserItem> {
  String? _name;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await widget.services.api.get('/users/profile');
      final name = data is Map ? data['username'] : null;
      if (mounted && name is String && name.isNotEmpty) {
        setState(() => _name = name);
      }
    } catch (_) {
      // Keep the placeholder.
    }
  }

  @override
  Widget build(BuildContext context) => _SideItem(
        icon: Icons.person_outline_rounded,
        label: _name ?? tr('Użytkownik', 'User'),
        extended: widget.extended,
        selected: true,
        accent: false,
        onTap: () {},
      );
}

class _SideItem extends StatelessWidget {
  const _SideItem({
    required this.icon,
    required this.label,
    required this.extended,
    required this.onTap,
    this.selected = false,
    this.accent = true,
  });

  final IconData icon;
  final String label;
  final bool extended;
  final bool selected;
  final bool accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color =
        selected ? ChrononColors.textMain : ChrononColors.textMuted;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Tooltip(
        message: extended ? '' : label,
        child: Material(
          color: selected ? ChrononColors.navyRaised : Colors.transparent,
          borderRadius: BorderRadius.circular(ChrononRadius.sm),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(ChrononRadius.sm),
            child: Container(
              decoration: selected && accent
                  ? const BoxDecoration(
                      border: Border(
                        left: BorderSide(
                          color: ChrononColors.cyanAccent,
                          width: 3,
                        ),
                      ),
                    )
                  : null,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                mainAxisAlignment: extended
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20, color: color),
                  if (extended) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        label,
                        style: ChrononTypography.label.copyWith(color: color),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Maps a tab to its page.
class _TabBody extends StatefulWidget {
  const _TabBody({required this.services, required this.tab});

  final AppServices services;
  final AppTab tab;

  @override
  State<_TabBody> createState() => _TabBodyState();
}

class _TabBodyState extends State<_TabBody> {
  // Created once: a new one on every rebuild made the timetable reload.
  late final AppState _appState = AppState(
    repository: ApiScheduleRepository(api: widget.services.api),
  );

  @override
  Widget build(BuildContext context) {
    return switch (widget.tab) {
      AppTab.updates => UpdatesPage(controller: widget.services.updates),
      AppTab.timetable => TimetablePage(
          appState: _appState,
          onSignOut: widget.services.auth.logout,
        ),
      AppTab.groups => PlaceholderTabPage(
          tab: AppTab.groups,
          description: tr('Tu pojawią się Twoje grupy i subskrypcje.', 'Your groups and subscriptions will live here.'),
        ),
      AppTab.settings => SettingsTab(
          api: widget.services.api,
          description: tr('Tu pojawią się profil, motyw i eksport kalendarza (.ics).', 'Profile, theme and calendar (.ics) export will live here.'),
        ),
    };
  }
}

/// English names for the Polish tab labels.
String trTab(String label) => tr(
      label,
      const {
            'Plan zajęć': 'Timetable',
            'Aktualizacje': 'Updates',
            'Moje grupy': 'My groups',
            'Ustawienia': 'Settings',
          }[label] ??
          label,
    );
