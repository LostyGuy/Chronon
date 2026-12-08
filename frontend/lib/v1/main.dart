import 'dart:async';

import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/config/chronon_config.dart';
import 'package:chronon/v1/Shared/theme/chronon_theme.dart';
import 'package:chronon/v1/AppSub/app_routes.dart';
import 'package:chronon/v1/AppSub/app_services.dart';
import 'package:chronon/v1/CollabSub/collab_routes.dart';
import 'package:chronon/v1/HomeSub/home_routes.dart';

/// Root widget. Picks the route table for the resolved [ChrononSite] and
/// applies the one shared theme.
class ChrononApp extends StatefulWidget {
  const ChrononApp({super.key, required this.site});

  final ChrononSite site;

  @override
  State<ChrononApp> createState() => _ChrononAppState();
}

class _ChrononAppState extends State<ChrononApp> {
  /// Only the app. site has state (session, updates); the public sites are
  /// stateless and never touch the API.
  AppServices? _services;

  late final RouteFactory _onGenerateRoute = switch (widget.site) {
    ChrononSite.www => WwwRoutes.onGenerateRoute,
    ChrononSite.collab => CollabRoutes.onGenerateRoute,
    ChrononSite.app => AppRoutes(_services!).onGenerateRoute,
  };

  @override
  void initState() {
    super.initState();
    if (widget.site == ChrononSite.app) {
      final services = AppServices.create();
      _services = services;
      unawaited(services.start());
    }
  }

  @override
  void dispose() {
    _services?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: ChrononConfig.titleFor(widget.site),
      debugShowCheckedModeBanner: false,
      theme: ChrononTheme.dark(),
      onGenerateRoute: _onGenerateRoute,
    );
  }
}
