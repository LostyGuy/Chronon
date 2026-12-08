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
  static const String _forced = String.fromEnvironment('CHRONON_SITE');

  /// Decides which site to show.
  ///
  /// Order: build-time override, then (debug web only) `?site=` query
  /// parameter, then the host name. Android and iOS always get [app].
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
  static const String wwwUrl = 'https://www.chronon.com.pl';
  static const String collabUrl = 'https://collab.chronon.com.pl';
  static const String appUrl = 'https://app.chronon.com.pl';
  static const String repoUrl = 'https://github.com/LostyGuy/Chronon';

  static String urlFor(ChrononSite site) => switch (site) {
        ChrononSite.www => wwwUrl,
        ChrononSite.collab => collabUrl,
        ChrononSite.app => appUrl,
      };

  static String titleFor(ChrononSite site) => switch (site) {
        ChrononSite.www => 'Chronon - one live timetable for your group',
        ChrononSite.collab => 'Chronon Collaboration - under construction',
        ChrononSite.app => 'Chronon',
      };

  // ── Contact & legal copy ─────────────────────────────────────────────────
  static const String contactEmail = 'kontakt@chronon.com.pl';
  static const String copyright =
      '© 2026 Chronon (Uni-Schedule). Maksym Knasiecki (LostyGuy). Open-source.';

  // ── API ──────────────────────────────────────────────────────────────────
  /// Pass the deployed FastAPI origin at build time:
  /// `flutter build web --dart-define=CHRONON_API_BASE=https://<your-api>`
  static const String apiBaseUrl = String.fromEnvironment(
    'CHRONON_API_BASE',
    defaultValue: 'http://localhost:8000',
  );
  static const String apiPrefix = '/api/v1';
}
