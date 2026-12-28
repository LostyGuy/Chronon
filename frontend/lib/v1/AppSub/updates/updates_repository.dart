import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:chronon/v1/Shared/network/api_client.dart';
import 'package:chronon/v1/AppSub/updates/schedule_update.dart';

/// Source of the updates feed. Swap the implementation in
/// `AppServices.create()` to change where updates come from.
abstract class UpdatesRepository {
  /// Newest first.
  Future<List<ScheduleUpdate>> fetchUpdates();
}

/// Reads the feed from the FastAPI backend.
///
/// Contract the backend has to provide (the notifications router currently
/// only has `/send_push`):
///
///     GET /api/v1/notifications        (Bearer token)
///     -> 200  [ {notification_id, event_id, message, destination,
///                created_by, created_at}, ... ]
///        or   { "items": [ ...same objects... ] }
///
/// The result should be limited to groups the signed-in user belongs to.
class ApiUpdatesRepository implements UpdatesRepository {
  ApiUpdatesRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ScheduleUpdate>> fetchUpdates() async {
    final json = await _api.get('/notifications');

    final list = switch (json) {
      List() => json,
      Map() => json['items'] ?? json['notifications'],
      _ => null,
    };
    if (list is! List) {
      throw ApiException(500, tr('Nieoczekiwana odpowiedź serwera.', 'Unexpected response from the server.'));
    }

    final updates = <ScheduleUpdate>[
      for (final item in list)
        ScheduleUpdate.fromJson(Map<String, dynamic>.from(item as Map)),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return updates;
  }
}
