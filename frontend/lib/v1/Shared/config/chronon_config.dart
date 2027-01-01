import 'package:flutter/foundation.dart';

/// The three surfaces served by the one Flutter build.
enum ChrononSite {
  /// www.chronon.com.pl - public entry page.
  www,

  /// collab.chronon.com.pl - university / partner portal (under construction).
  collab,

  /// app.chronon.com.pl - the authenticated student / class-rep app.
  app;

  /// Force a site at build time:
  /// `flutter run -d chrome --dart-define=CHRONON_SITE=collab`
  ///
  /// Don't use this while testing links between the sites: the forced site
  /// would stay the same after a link opens another host.
  static const String _forced = String.fromEnvironment('CHRONON_SITE');

  /// Decides which site to show.
  ///
  /// Order: build-time override, then (debug web only) `?site=` query
  /// parameter, then the host name. Android and iOS always get [app].
  /// `app.localhost`, `collab.localhost` and `www.localhost` resolve like the
  /// real subdomains, which is what makes local testing of the links work.
  static ChrononSite resolve({Uri? uri}) {
    final forced = _byName(_forced);
    if (forced != null) return forced;
    if (!kIsWeb) return ChrononSite.app;

    final url = uri ?? Uri.base;
    if (kDebugMode) {
      final fromQuery = _byName(url.queryParameters['site']);
      if (fromQuery != null) return fromQuery;
    }

    final host = url.host.toLowerCase();
    if (host.startsWith('app.')) return ChrononSite.app;
    if (host.startsWith('collab.')) return ChrononSite.collab;
    return ChrononSite.www;
  }

  static ChrononSite? _byName(String? name) {
    for (final site in ChrononSite.values) {
      if (site.name == name) return site;
    }
    return null;
  }
}

/// Every URL, address and deployment-time setting lives here, so changing a
/// domain or the contact address is a one-line edit.
class ChrononConfig {
  ChrononConfig._();

  // ── Sites ────────────────────────────────────────────────────────────────
  static const String _productionWww = 'https://www.chronon.com.pl';
  static const String _productionCollab = 'https://collab.chronon.com.pl';
  static const String _productionApp = 'https://app.chronon.com.pl';
  static const String repoUrl = 'https://github.com/LostyGuy/Chronon';

  /// These resolve per environment (see [urlFor]), so every link in the UI
  /// stays on localhost during local development.
  static String get wwwUrl => urlFor(ChrononSite.www);
  static String get collabUrl => urlFor(ChrononSite.collab);
  static String get appUrl => urlFor(ChrononSite.app);

  /// Where [site] lives.
  ///
  /// Release builds: the production domains.
  /// Debug builds served from `localhost` or `*.localhost`: the same port on
  /// `www.localhost`, `collab.localhost` or `app.localhost`. Chrome and
  /// Firefox resolve those names to your own machine, so no setup is needed.
  static String urlFor(ChrononSite site) {
    if (_isLocalDevelopment) {
      final current = Uri.base;
      return Uri(
        scheme: current.scheme,
        host: '${site.name}.localhost',
        port: current.hasPort ? current.port : null,
      ).toString();
    }
    return switch (site) {
      ChrononSite.www => _productionWww,
      ChrononSite.collab => _productionCollab,
      ChrononSite.app => _productionApp,
    };
  }

  static bool get _isLocalDevelopment {
    if (!kDebugMode || !kIsWeb) return false;
    final host = Uri.base.host.toLowerCase();
    return host == 'localhost' || host.endsWith('.localhost');
  }

  static String titleFor(ChrononSite site) => switch (site) {
        ChrononSite.www => 'Chronon - one live timetable for your group',
        ChrononSite.collab => 'Chronon Collaboration - under construction',
        ChrononSite.app => 'Chronon',
      };

  // ── Contact & legal copy ─────────────────────────────────────────────────
  static const String contactEmail = 'kontakt@chronon.com.pl';

  /// Testers' community. Also linked in the backend's invite_email.py.
  static const String discordUrl = 'https://discord.gg/QQK7a5KCK6';
  static const String copyright =
      '© 2026 Chronon (Uni-Schedule). Maksym Knasiecki (LostyGuy). Open-source.';

  // ── API ──────────────────────────────────────────────────────────────────
  /// Pass the deployed FastAPI origin at build time:
  /// `flutter build web --dart-define=CHRONON_API_BASE=https://<your-api>`
  static const String apiBaseUrl = String.fromEnvironment(
    'CHRONON_API_BASE',
    defaultValue: kDebugMode
        ? 'http://127.0.0.1:8000'
        : 'https://chronon-backend.vercel.app',
  );
  static const String apiPrefix = '/api/v1';
}