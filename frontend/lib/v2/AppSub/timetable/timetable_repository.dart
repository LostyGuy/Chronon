import 'package:chronon/v2/Shared/network/api_client.dart';
import 'package:chronon/v2/AppSub/timetable/timetable_models.dart';

class TimetableRepository {
  TimetableRepository(this._api);

  final ApiClient _api;

  /// Must exist in the `colors` table (the seed file uses 2 = blue).
  static const _colorId = 2;

  Future<List<Schedule>> schedules() async {
    final json = await _api.get('/schedules/mine') as List;
    return [for (final s in json) Schedule.fromJson(s as Map<String, dynamic>)];
  }

  Future<int> createSchedule(String name) async {
    final json = await _api.post('/schedules/create', body: {'name': name});
    return (json as Map<String, dynamic>)['schedule_id'] as int;
  }

  Future<void> deleteSchedule(int id) =>
      _api.post('/schedules/delete', body: {'schedule_id': id});

  Future<List<ClassEvent>> events(int scheduleId) async {
    final json = await _api.get('/schedules/$scheduleId/events') as List;
    return [
      for (final e in json) ClassEvent.fromJson(e as Map<String, dynamic>),
    ];
  }

  /// Creates the event, or updates it when it already has an id.
  Future<void> saveEvent(int scheduleId, ClassEvent e) {
    final send = e.id == null ? _api.post : _api.patch;
    return send(
        e.id == null ? '/events/create' : '/events/update',
        body: {
          if (e.id != null) 'event_id': e.id,
          'schedule_id': scheduleId,
          'title': e.title,
          'description': e.description,
          'start_at': e.start.toUtc().toIso8601String(),
          'end_at': e.end.toUtc().toIso8601String(),
          'color_id': _colorId,
          'is_repeating': e.weekly,
          'repeat_pattern': e.weekly ? 'weekly' : 'none',
          'created_by': null, // required by the schema; server uses the token
        },
      );
  }

  Future<void> deleteEvent(int scheduleId, int eventId) => _api.post(
        '/events/delete',
        body: {'schedule_id': scheduleId, 'event_id': eventId},
      );
}
