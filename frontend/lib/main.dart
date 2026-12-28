import 'package:flutter/material.dart';
import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'package:chronon/v1/main.dart';
import 'package:chronon/v1/Shared/config/chronon_config.dart';

/// Single entry point for every Chronon surface.
///
/// The same build is deployed to www., collab. and app.chronon.com.pl; the
/// host name decides which site is shown (see [ChrononSite.resolve]).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Clean URLs (/updates instead of /#/updates). Needs the SPA rewrite in
  // vercel.json. No-op on Android and iOS.
  await loadLanguage();
  usePathUrlStrategy();

  runApp(ChrononApp(site: ChrononSite.resolve()));
}