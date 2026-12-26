import 'package:chronon/v1/Shared/auth/token_store.dart';
import 'package:chronon/v1/Shared/network/api_client.dart';
import 'package:chronon/v1/AppSub/auth/auth_controller.dart';
import 'package:chronon/v1/AppSub/auth/auth_repository.dart';
import 'package:chronon/v1/AppSub/data/schedule_cache.dart';
import 'package:chronon/v1/AppSub/updates/updates_controller.dart';
import 'package:chronon/v1/AppSub/updates/updates_repository.dart';

/// Everything stateful in app.chronon.com.pl, built once at start-up and
/// handed to screens explicitly (no globals).
///
/// Adding a feature (timetable, groups, ...) means adding its controller here.
class AppServices {
  AppServices._({
    required this.api,
    required this.auth,
    required this.updates,
  });

  final ApiClient api;
  final AuthController auth;
  final UpdatesController updates;

  factory AppServices.create() {
    final tokens = TokenStore();
    final api = ApiClient(tokens: tokens);
    final auth = AuthController(AuthRepository(api: api, tokens: tokens));
    final updates = UpdatesController(ApiUpdatesRepository(api));

    // A 401 on any authenticated call ends the session.
    api.onUnauthorized = auth.expireSession;

    // Never keep one user's data around after sign-out.
    auth.addListener(() {
      if (auth.status == AuthStatus.unauthenticated) {
        updates.reset();
        ScheduleCache.clear();
      }
    });

    return AppServices._(api: api, auth: auth, updates: updates);
  }

  /// Restores the saved session.
  Future<void> start() async {
    await ScheduleCache.purgeExpired();
    await auth.restoreSession();
  }

  void dispose() {
    auth.dispose();
    updates.dispose();
    api.dispose();
  }
}
