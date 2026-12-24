import 'package:flutter/foundation.dart';

import 'package:chronon/v2/Shared/network/api_client.dart';
import 'package:chronon/v2/AppSub/timetable/timetable_models.dart';
import 'package:chronon/v2/AppSub/timetable/timetable_repository.dart';

class TimetableController extends ChangeNotifier {
  TimetableController(this._repository);

  final TimetableRepository _repository;

  List<Schedule> schedules = [];
  List<ClassEvent> events = [];
  Schedule? selected;
  bool busy = false;
  String? error;

  /// Bumped on reset so late responses from an old session are dropped.
  int _generation = 0;

  Future<void> load() => _run(() async {});

  Future<void> select(Schedule schedule) {
    selected = schedule;
    events = [];
    return _run(() async {});
  }

  Future<void> createSchedule(String name) => _run(() async {
        final id = await _repository.createSchedule(name);
        final all = await _repository.schedules();
        selected = all.firstWhere((s) => s.id == id);
      });

  Future<void> deleteSchedule() => _run(() async {
        await _repository.deleteSchedule(selected!.id);
        selected = null;
      });

  Future<void> saveEvent(ClassEvent event) =>
      _run(() => _repository.saveEvent(selected!.id, event));

  Future<void> deleteEvent(ClassEvent event) =>
      _run(() => _repository.deleteEvent(selected!.id, event.id!));

  /// Runs [action], then reloads so the screen matches the server.
  Future<void> _run(Future<void> Function() action) async {
    if (busy) return;
    final generation = _generation;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      final all = await _repository.schedules();
      if (generation != _generation) return;
      schedules = all;
      final matches = all.where((s) => s.id == selected?.id);
      selected = matches.isNotEmpty ? matches.first : all.firstOrNull;
      final loaded = selected == null
          ? <ClassEvent>[]
          : await _repository.events(selected!.id);
      if (generation != _generation) return;
      events = loaded;
    } on ApiException catch (e) {
      if (generation == _generation) error = e.message;
    } catch (_) {
      if (generation == _generation) error = 'Coś poszło nie tak. Spróbuj ponownie.';
    } finally {
      if (generation == _generation) {
        busy = false;
        notifyListeners();
      }
    }
  }

  void reset() {
    _generation++;
    schedules = [];
    events = [];
    selected = null;
    busy = false;
    error = null;
    notifyListeners();
  }
}
