import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/widgets/chronon_logo.dart';
import 'package:chronon/v1/AppSub/app_services.dart';
import 'package:chronon/v1/AppSub/data/app_state.dart';
import 'package:chronon/v1/AppSub/data/schedule_repository.dart';
import 'package:chronon/v1/AppSub/pages/timetable_page.dart';
import 'package:chronon/v1/Shared/config/chronon_config.dart';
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
        constraints: const BoxConstraints(
          maxWidth: ChrononLayout.appContentMaxWidth,
        ),
        child: Padding(
          padding: EdgeInsets.all(
            useRail ? ChrononSpacing.xl : ChrononSpacing.md,
          ),
          child: _TabBody(services: services, tab: current),
        ),
      ),
    );

    if (!useRail) {
      return Scaffold(
        appBar: AppBar(
          title: const ChrononLogo(size: 28),
          actions: [
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout_rounded),
              onPressed: _signOut,
            ),
          ],
        ),
        body: SafeArea(child: content),
        bottomNavigationBar: NavigationBar(
          selectedIndex: current.index,
          onDestinationSelected: (i) => _select(context, tabs[i]),
          destinations: [
            for (final tab in tabs)
              NavigationDestination(
                icon: Icon(tab.icon),
                selectedIcon: Icon(tab.selectedIcon),
                label: tab.label,
              ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              extended: extended,
              selectedIndex: current.index,
              onDestinationSelected: (i) => _select(context, tabs[i]),
              labelType: extended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: ChrononSpacing.md),
                child: ChrononLogo(size: 32, showWordmark: extended),
              ),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: ChrononSpacing.md),
                    child: extended
                        ? TextButton.icon(
                            onPressed: _signOut,
                            icon: const Icon(Icons.logout_rounded, size: 18),
                            label: const Text('Sign out'),
                          )
                        : IconButton(
                            tooltip: 'Sign out',
                            icon: const Icon(Icons.logout_rounded),
                            onPressed: _signOut,
                          ),
                  ),
                ),
              ),
              destinations: [
                for (final tab in tabs)
                  NavigationRailDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.selectedIcon),
                    label: Text(tab.label),
                  ),
              ],
            ),
            const VerticalDivider(),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}

/// Maps a tab to its page.
class _TabBody extends StatelessWidget {
  const _TabBody({required this.services, required this.tab});

  final AppServices services;
  final AppTab tab;

  @override
  Widget build(BuildContext context) {
    return switch (tab) {
      AppTab.updates => UpdatesPage(controller: services.updates),
      AppTab.timetable => TimetablePage(
          appState: AppState(
            repository: ApiScheduleRepository(
              baseUrl: ChrononConfig.apiBaseUrl,
              authToken: services.auth.session?.accessToken ?? '',
            ),
          ),
        ),
      AppTab.groups => const PlaceholderTabPage(
          tab: AppTab.groups,
          description: 'Your groups and subscriptions will live here.',
        ),
      AppTab.settings => const PlaceholderTabPage(
          tab: AppTab.settings,
          description: 'Profile, theme and calendar (.ics) export will live here.',
        ),
    };
  }
}
