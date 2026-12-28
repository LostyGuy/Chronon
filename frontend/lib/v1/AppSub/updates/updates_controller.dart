import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter/foundation.dart';

import 'package:chronon/v1/Shared/network/api_client.dart';
import 'package:chronon/v1/AppSub/updates/schedule_update.dart';
import 'package:chronon/v1/AppSub/updates/updates_repository.dart';

enum UpdatesStatus { idle, loading, loaded, error }

/// State of the Updates tab. Lives in [AppServices], so switching tabs does
/// not reload the feed.
class UpdatesController extends ChangeNotifier {
  UpdatesController(this._repository);

  final UpdatesRepository _repository;

  UpdatesStatus _status = UpdatesStatus.idle;
  List<ScheduleUpdate> _items = const [];
  String? _error;
  DateTime? _lastSyncedAt;

  /// Bumped by [reset] so a request that finishes after sign-out is ignored.
  int _generation = 0;
  bool _disposed = false;

  UpdatesStatus get status => _status;
  List<ScheduleUpdate> get items => _items;
  String? get error => _error;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  bool get isLoading => _status == UpdatesStatus.loading;

  /// Loads the feed the first time the tab is opened.
  Future<void> ensureLoaded() async {
    if (_status == UpdatesStatus.idle) await refresh();
  }

  Future<void> refresh() async {
    if (isLoading) return;
    final generation = _generation;

    _status = UpdatesStatus.loading;
    _error = null;
    notifyListeners();

    UpdatesStatus status;
    String? error;
    List<ScheduleUpdate>? items;
    try {
      items = await _repository.fetchUpdates();
      status = UpdatesStatus.loaded;
    } on ApiException catch (e) {
      status = UpdatesStatus.error;
      error = e.message;
    } catch (_) {
      status = UpdatesStatus.error;
      error = tr('Nie udało się wczytać aktualizacji.', 'Something went wrong while loading updates.');
    }

    if (_disposed || generation != _generation) return;

    _status = status;
    _error = error;
    if (items != null) {
      _items = items;
      _lastSyncedAt = DateTime.now();
    }
    notifyListeners();
  }

  /// Forgets everything (on sign-out).
  void reset() {
    _generation++;
    if (_status == UpdatesStatus.idle && _items.isEmpty && _error == null) {
      return;
    }
    _status = UpdatesStatus.idle;
    _items = const [];
    _error = null;
    _lastSyncedAt = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
