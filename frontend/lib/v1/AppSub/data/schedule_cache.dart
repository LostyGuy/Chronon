import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:chronon/v1/AppSub/data/schedule_models.dart';

/// One week of the timetable.
class CachedWeek {
  const CachedWeek(this.groups, this.events);

  final List<ScheduleGroup> groups;
  final List<ScheduleEvent> events;
}

/// Weeks kept in localStorage (through shared_preferences) for [ttl].
class ScheduleCache {
  ScheduleCache._();

  static const Duration ttl = Duration(minutes: 15);
  static const String _prefix = 'chronon.week.';
  static final Map<String, Timer> _timers = {};

  static String _key(DateTime week) =>
      '$_prefix${week.year}-${week.month}-${week.day}';

  static Future<CachedWeek?> read(DateTime week) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _key(week);
    final raw = prefs.getString(key);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      if (_remaining(json) <= Duration.zero) {
        await prefs.remove(key);
        return null;
      }
      return CachedWeek(
        [for (final g in json['groups'] as List) _group(g)],
        [for (final e in json['events'] as List) _event(e)],
      );
    } catch (_) {
      await prefs.remove(key);
      return null;
    }
  }

  static Future<void> write(
    DateTime week,
    List<ScheduleGroup> groups,
    List<ScheduleEvent> events,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _key(week);
    await prefs.setString(
      key,
      jsonEncode({
        'savedAt': DateTime.now().millisecondsSinceEpoch,
        'groups': [
          for (final g in groups)
            {
              'id': g.id,
              'name': g.name,
              'university': g.university,
              'inviteCode': g.inviteCode,
              'isCreator': g.isCreator,
              'subgroups': g.subgroups,
            },
        ],
        'events': [
          for (final e in events)
            {
              'id': e.id,
              'groupId': e.groupId,
              'title': e.title,
              'type': e.type.name,
              'subgroup': e.subgroup,
              'start': e.start.toIso8601String(),
              'end': e.end.toIso8601String(),
              'room': e.room,
              'building': e.building,
              'instructor': e.instructor,
              'notes': e.notes,
              'repeat': e.repeatPattern,
              'color': e.colorId,
              'status': e.changeStatus.name,
              'audit': [
                for (final a in e.auditLog)
                  {
                    'at': a.timestamp.toIso8601String(),
                    'author': a.author,
                    'summary': a.summary,
                  },
              ],
            },
        ],
      }),
    );
    _expireIn(key, ttl);
  }

  /// Removes everything, e.g. on sign-out or after a change.
  static Future<void> clear() async {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith(_prefix)) await prefs.remove(key);
    }
  }

  /// Run at start-up: drops old weeks left by a closed tab and schedules
  /// the removal of the rest.
  static Future<void> purgeExpired() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().toList()) {
      if (!key.startsWith(_prefix)) continue;
      var left = Duration.zero;
      try {
        left = _remaining(
          jsonDecode(prefs.getString(key)!) as Map<String, dynamic>,
        );
      } catch (_) {}
      if (left <= Duration.zero) {
        await prefs.remove(key);
      } else {
        _expireIn(key, left);
      }
    }
  }

  static Duration _remaining(Map<String, dynamic> json) =>
      ttl -
      DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(json['savedAt'] as int),
      );

  static void _expireIn(String key, Duration delay) {
    _timers.remove(key)?.cancel();
    _timers[key] = Timer(delay, () async {
      _timers.remove(key);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
    });
  }

  static ScheduleGroup _group(dynamic g) => ScheduleGroup(
        id: g['id'] as String,
        name: g['name'] as String,
        university: g['university'] as String,
        inviteCode: g['inviteCode'] as String,
        isCreator: (g['isCreator'] as bool?) ?? false,
        subgroups: (g['subgroups'] as List).cast<String>(),
      );

  static ScheduleEvent _event(dynamic e) => ScheduleEvent(
        id: e['id'] as String,
        groupId: e['groupId'] as String,
        title: e['title'] as String,
        type: ClassType.values.byName(e['type'] as String),
        subgroup: e['subgroup'] as String,
        start: DateTime.parse(e['start'] as String),
        end: DateTime.parse(e['end'] as String),
        room: e['room'] as String,
        building: e['building'] as String,
        instructor: e['instructor'] as String,
        notes: e['notes'] as String,
        repeatPattern: e['repeat'] as String? ?? '',
        colorId: e['color'] as int? ?? 0,
        changeStatus: ClassChangeStatus.values.byName(e['status'] as String),
        auditLog: [
          for (final a in e['audit'] as List)
            AuditEntry(
              timestamp: DateTime.parse(a['at'] as String),
              author: a['author'] as String,
              summary: a['summary'] as String,
            ),
        ],
      );
}
