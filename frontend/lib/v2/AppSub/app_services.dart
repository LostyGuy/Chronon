import 'package:chronon/v2/Shared/auth/token_store.dart';
import 'package:chronon/v2/Shared/network/api_client.dart';
import 'package:chronon/v2/AppSub/auth/auth_controller.dart';
import 'package:chronon/v2/AppSub/auth/auth_repository.dart';
import 'package:chronon/v2/AppSub/updates/updates_controller.dart';
import 'package:chronon/v2/AppSub/updates/updates_repository.dart';
import 'package:chronon/v2/AppSub/timetable/timetable_controller.dart';
import 'package:chronon/v2/AppSub/timetable/timetable_repository.dart';

/// Everything stateful in app.chronon.com.pl, built once at start-up and
/// handed to screens explicitly (no globals).
///
/// Adding a feature (timetable, groups, ...) means adding its controller here.
class AppServices {
  AppServices._({
    required this.api,
    required this.auth,
    required this.updates,
    required this.timetable,
  });

  final ApiClient api;
  final AuthController auth;
  final UpdatesController updates;
  final TimetableController timetable;

  factory AppServices.create() {
    final tokens = TokenStore();
    final api = ApiClient(tokens: tokens);
    final auth = AuthController(AuthRepository(api: api, tokens: tokens));
    final updates = UpdatesController(ApiUpdatesRepository(api));

    final timetable = TimetableController(TimetableRepository(api));

    // A 401 on any authenticated call ends the session.
    api.onUnauthorized = auth.expireSession;

    // Never keep one user's data around after sign-out.
    auth.addListener(() {
      if (auth.status == AuthStatus.unauthenticated) {
        updates.reset();
        timetable.reset();
      }
    });

    return AppServices._(
        api: api, auth: auth, updates: updates, timetable: timetable);
  }

  /// Restores the saved session.
  Future<void> start() => auth.restoreSession();

  void dispose() {
    auth.dispose();
    updates.dispose();
    timetable.dispose();
    api.dispose();
  }
}
