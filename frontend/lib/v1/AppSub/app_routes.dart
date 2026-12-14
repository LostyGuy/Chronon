import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/routing/chronon_route.dart';
import 'package:chronon/v1/AppSub/app_services.dart';
import 'package:chronon/v1/AppSub/auth/auth_gate.dart';
import 'package:chronon/v1/AppSub/shell/app_shell.dart';
import 'package:chronon/v1/AppSub/shell/app_tab.dart';

/// Route table of app.chronon.com.pl.
///
/// Every path is a tab (see [AppTab]). "/", "/login" and unknown paths land on
/// [defaultTab]. Every route sits behind the [AuthGate].
class AppRoutes {
  AppRoutes(this._services);

  final AppServices _services;

  /// Where signed-in users land. Switch to [AppTab.timetable] once it is built.
  static const AppTab defaultTab = AppTab.updates;

  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final tab = AppTab.fromPath(settings.name) ?? defaultTab;

    return ChrononRoute.page(
      RouteSettings(name: tab.path),
      (_) => AuthGate(
        auth: _services.auth,
        authenticatedBuilder: (_) => AppShell(services: _services, current: tab),
      ),
    );
  }
}
