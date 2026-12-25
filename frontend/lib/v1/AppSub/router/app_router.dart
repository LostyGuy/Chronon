import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:chronon/v1/AppSub/data/app_state.dart';
import 'package:chronon/v1/AppSub/pages/alerts_page.dart';
import 'package:chronon/v1/AppSub/pages/auth_pages.dart';
import 'package:chronon/v1/AppSub/pages/groups_page.dart';
import 'package:chronon/v1/AppSub/pages/settings_page.dart';
import 'package:chronon/v1/AppSub/pages/timetable_page.dart';
import 'package:chronon/v1/AppSub/theme/app_theme.dart';
import 'package:chronon/v1/AppSub/widgets/responsive_layout.dart';

GoRouter createAppRouter(AppState appState) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: appState,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (loc == '/demo') {
        appState.enterDemoMode();
        return '/timetable';
      }

      final isAuthRoute =
          loc == '/login' || loc == '/register' || loc == '/reset-password';
      final loggedIn = appState.isAuthenticated;

      if (!loggedIn && !isAuthRoute) {
        return '/login';
      }
      if (loggedIn && isAuthRoute) {
        return '/timetable';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, _) => LoginPage(appState: appState),
      ),
      GoRoute(
        path: '/register',
        builder: (_, _) => RegisterPage(appState: appState),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, _) => ResetPasswordPage(appState: appState),
      ),
      GoRoute(
        path: '/demo',
        builder: (_, _) => const SizedBox.shrink(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(
          appState: appState,
          location: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/timetable',
            builder: (_, _) => TimetablePage(appState: appState),
          ),
          GoRoute(
            path: '/groups',
            builder: (_, _) => GroupsPage(appState: appState),
          ),
          GoRoute(
            path: '/alerts',
            builder: (_, _) => AlertsPage(appState: appState),
          ),
          GoRoute(
            path: '/settings',
            builder: (_, _) => SettingsPage(appState: appState),
          ),
        ],
      ),
    ],
  );
}

class ChrononAppShellRoot extends StatefulWidget {
  const ChrononAppShellRoot({super.key});

  @override
  State<ChrononAppShellRoot> createState() => _ChrononAppShellRootState();
}

class _ChrononAppShellRootState extends State<ChrononAppShellRoot> {
  late final AppState _appState = AppState();
  late final GoRouter _router = createAppRouter(_appState);

  @override
  void dispose() {
    _router.dispose();
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        return MaterialApp.router(
          title: 'Chronon',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _appState.themeMode,
          routerConfig: _router,
        );
      },
    );
  }
}
