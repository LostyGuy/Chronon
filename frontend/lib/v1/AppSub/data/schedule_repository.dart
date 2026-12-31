import 'package:chronon/v1/AppSub/data/schedule_models.dart';
import 'package:chronon/v1/Shared/network/api_client.dart';

abstract class ScheduleRepository {
  Future<List<ScheduleGroup>> fetchGroups();
  Future<List<ScheduleEvent>> fetchEvents(String groupId, DateTime weekStart);
  Future<List<ScheduleAlert>> fetchAlerts(String groupId);
  Future<List<GroupMember>> fetchMembers(String groupId);
  Future<ScheduleEvent> updateEvent(
    ScheduleEvent event, {
    bool sendNotification = true,
  });
  Future<ScheduleEvent> createEvent(
    ScheduleEvent event, {
    bool sendNotification = true,
  });
  Future<ScheduleGroup> createSchedule(String name, String description);
  Future<ScheduleGroup> joinSchedule(String inviteCode);
  Future<List<InviteCode>> fetchInvites(String groupId);
  Future<void> createInvite(String groupId, {int? maxUses, required int days});
  Future<void> revokeInvite(String groupId, int inviteId);
  Future<void> leaveSchedule(String groupId);

  /// Removes the event for good. To keep it on the timetable marked as
  /// cancelled, use [updateEvent] instead.
  Future<void> deleteEvent(ScheduleEvent event);
}

/// Offline/demo repository with realistic Polish university schedule data
/// anchored relative to [DateTime.now()].
class MockScheduleRepository implements ScheduleRepository {
  MockScheduleRepository() {
    final now = DateTime.now();
    final monday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));

    DateTime at(int dayOffset, int hour, int minute) =>
        monday.add(Duration(days: dayOffset, hours: hour, minutes: minute));

    _events = [
      ScheduleEvent(
        id: 'ev-1',
        groupId: 'pp-inf-4',
        title: 'Analiza Matematyczna II',
        type: ClassType.lecture,
        subgroup: 'Wykład',
        start: at(0, 8, 15),
        end: at(0, 9, 45),
        room: 'Sala 112 (była 204)',
        building: 'Centrum Wykładowe PP',
        instructor: 'dr hab. Marek Kowalski',
        notes: 'Kolokwium z całek wielokrotnych za 2 tygodnie.',
        changeStatus: ClassChangeStatus.roomChanged,
        auditLog: [
          AuditEntry(
            timestamp: now.subtract(const Duration(hours: 2)),
            author: 'Starosta (Anna N.)',
            summary: 'Zmiana sali: 204 → 112',
          ),
        ],
      ),
      ScheduleEvent(
        id: 'ev-2',
        groupId: 'pp-inf-4',
        title: 'Algorytmy i Struktury Danych',
        type: ClassType.lab,
        subgroup: 'Lab 1',
        start: at(0, 10, 15),
        end: at(0, 11, 45),
        room: 'Lab 208',
        building: 'Budynek BMiE',
        instructor: 'mgr inż. Piotr Zieliński',
        notes: 'Przynieść laptopy z zainstalowanym Python 3.12.',
      ),
      ScheduleEvent(
        id: 'ev-3',
        groupId: 'pp-inf-4',
        title: 'Systemy Operacyjne',
        type: ClassType.lab,
        subgroup: 'Lab 2',
        start: at(1, 9, 45),
        end: at(1, 11, 15),
        room: 'Lab 104',
        building: 'Budynek BMiE',
        instructor: 'dr Tomasz Nowak',
      ),
      ScheduleEvent(
        id: 'ev-4',
        groupId: 'pp-inf-4',
        title: 'Fizyka Techniczna',
        type: ClassType.exercise,
        subgroup: 'Ćw. A',
        start: at(2, 12, 15),
        end: at(2, 13, 45),
        room: 'Sala 301',
        building: 'Wydział Fizyki',
        instructor: 'dr hab. Ewa Wiśniewska',
        changeStatus: ClassChangeStatus.cancelled,
        notes: 'Zajęcia odwołane z powodu konferencji prowadzącej.',
        auditLog: [
          AuditEntry(
            timestamp: now.subtract(const Duration(hours: 18)),
            author: 'Starosta (Anna N.)',
            summary: 'Zajęcia odwołane',
          ),
        ],
      ),
      ScheduleEvent(
        id: 'ev-5',
        groupId: 'pp-inf-4',
        title: 'Inżynieria Oprogramowania',
        type: ClassType.project,
        subgroup: 'Lab 1',
        start: at(3, 14, 0),
        end: at(3, 15, 30),
        room: 'Sala 412',
        building: 'Centrum Wykładowe PP',
        instructor: 'dr inż. Janusz Kaczmarek',
        notes: 'Prezentacja sprintu #2.',
      ),
      ScheduleEvent(
        id: 'ev-6',
        groupId: 'pp-inf-4',
        title: 'Bazy Danych',
        type: ClassType.lecture,
        subgroup: 'Wykład',
        start: at(4, 10, 15),
        end: at(4, 11, 45),
        room: 'Aula Magna',
        building: 'Centrum Wykładowe PP',
        instructor: 'prof. dr hab. Wojciech Mazur',
      ),
    ];

    _alerts = [
      ScheduleAlert(
        id: 'al-1',
        title: 'Zmiana sali: Analiza Matematyczna II',
        message: 'Przeniesiono z sali 204 do sali 112 (Centrum Wykładowe PP).',
        timestamp: now.subtract(const Duration(hours: 2)),
        status: ClassChangeStatus.roomChanged,
        unread: true,
      ),
      ScheduleAlert(
        id: 'al-2',
        title: 'Odwołane: Fizyka Techniczna (Ćw. A)',
        message: 'Środa 12:15–13:45 odwołana przez Starostę.',
        timestamp: now.subtract(const Duration(hours: 18)),
        status: ClassChangeStatus.cancelled,
        unread: true,
      ),
      ScheduleAlert(
        id: 'al-3',
        title: 'Nowe zajęcia: Inżynieria Oprogramowania',
        message: 'Dodano termin prezentacji sprintu #2 w czwartek o 14:00.',
        timestamp: now.subtract(const Duration(days: 2)),
        status: ClassChangeStatus.none,
        unread: false,
      ),
    ];
  }

  late final List<ScheduleEvent> _events;
  late final List<ScheduleAlert> _alerts;

  static const _groups = <ScheduleGroup>[
    ScheduleGroup(
      id: 'pp-inf-4',
      name: 'PP — Informatyka Sem. 4',
      university: 'Politechnika Poznańska',
      inviteCode: 'PP-INF-4',
      subgroups: ['Wszystkie', 'Wykład', 'Lab 1', 'Lab 2', 'Ćw. A'],
    ),
    ScheduleGroup(
      id: 'pw-eiti-2',
      name: 'PW — EiTI Sem. 2',
      university: 'Politechnika Warszawska',
      inviteCode: 'PW-EITI-2',
      subgroups: ['Wszystkie', 'Wykład', 'Lab 1', 'Ćw. A'],
    ),
  ];

  static const _members = <GroupMember>[
    GroupMember(
      id: 'm-1',
      name: 'Anna Nowak',
      email: 'anna.nowak@student.put.poznan.pl',
      role: UserRole.admin,
    ),
    GroupMember(
      id: 'm-2',
      name: 'Kacper Kowalczyk',
      email: 'kacper.k@student.put.poznan.pl',
      role: UserRole.moderator,
    ),
    GroupMember(
      id: 'm-3',
      name: 'Zuzanna Wójcik',
      email: 'zuzanna.w@student.put.poznan.pl',
      role: UserRole.viewer,
    ),
  ];

  @override
  Future<List<ScheduleGroup>> fetchGroups() async => _groups;

  @override
  Future<List<ScheduleEvent>> fetchEvents(
    String groupId,
    DateTime weekStart,
  ) async {
    return _events.where((e) => e.groupId == groupId).toList();
  }

  @override
  Future<List<ScheduleAlert>> fetchAlerts(String groupId) async => _alerts;

  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async => _members;

  @override
  Future<ScheduleEvent> updateEvent(
    ScheduleEvent event, {
    bool sendNotification = true,
  }) async {
    final idx = _events.indexWhere((e) => e.id == event.id);
    if (idx != -1) {
      final stored = _events[idx];
      // Editing one occurrence must not move the start of the series.
      _events[idx] = stored.repeatPattern.isEmpty
          ? event
          : event.copyWith(start: stored.start, end: stored.end);
    }
    return event;
  }

  @override
  Future<ScheduleEvent> createEvent(
    ScheduleEvent event, {
    bool sendNotification = true,
  }) async {
    _events.add(event);
    return event;
  }

  @override
  Future<ScheduleGroup> createSchedule(String name, String description) async {
    final group = ScheduleGroup(
      id: 'grp-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      university: description,
      inviteCode: '',
      subgroups: const ['Wszystkie'],
    );
    _groups.add(group);
    return group;
  }

  @override
  Future<ScheduleGroup> joinSchedule(String inviteCode) async {
    return _groups.first;
  }

  @override
  Future<List<InviteCode>> fetchInvites(String groupId) async => [];

  @override
  Future<void> createInvite(String groupId,
      {int? maxUses, required int days}) async {}

  @override
  Future<void> revokeInvite(String groupId, int inviteId) async {}

  @override
  Future<void> leaveSchedule(String groupId) async {
    _groups.removeWhere((g) => g.id == groupId);
    _events.removeWhere((e) => e.groupId == groupId);
  }

  @override
  Future<void> deleteEvent(ScheduleEvent event) async {
    _events.removeWhere((e) => e.id == event.id);
  }
}

/// Live FastAPI `/api/v1/...` repository using [ApiClient] for auth & 401 handling.
class ApiScheduleRepository implements ScheduleRepository {
  ApiScheduleRepository({required ApiClient api}) : _api = api;

  final ApiClient _api;

  @override
  Future<List<ScheduleGroup>> fetchGroups() async {
    final list = await _api.get('/groups') as List<dynamic>;
    return list
        .map(
          (e) => ScheduleGroup(
            id: e['id'] as String,
            name: e['name'] as String,
            university: (e['university'] as String?) ?? '',
            inviteCode: (e['invite_code'] as String?) ?? '',
            subgroups: ((e['subgroups'] as List<dynamic>?) ?? ['Wszystkie'])
                .cast<String>(),
            isCreator: (e['is_creator'] as bool?) ?? false,
          ),
        )
        .toList();
  }

  @override
  Future<List<ScheduleEvent>> fetchEvents(
    String groupId,
    DateTime weekStart,
  ) async {
    final list = await _api.get(
      '/groups/$groupId/events?week_start=${weekStart.toIso8601String()}',
    ) as List<dynamic>;
    return list.map(_eventFromJson).toList();
  }

  @override
  Future<List<ScheduleAlert>> fetchAlerts(String groupId) async {
    final list = await _api.get('/groups/$groupId/alerts') as List<dynamic>;
    return list
        .map(
          (e) => ScheduleAlert(
            id: e['id'] as String,
            title: e['title'] as String,
            message: e['message'] as String,
            timestamp: DateTime.parse(e['timestamp'] as String),
            status: ClassChangeStatus.none,
            unread: (e['unread'] as bool?) ?? false,
          ),
        )
        .toList();
  }

  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async {
    final list = await _api.get('/groups/$groupId/members') as List<dynamic>;
    return list
        .map(
          (e) => GroupMember(
            id: e['id'] as String,
            name: e['name'] as String,
            email: e['email'] as String,
            role: UserRole.values.firstWhere(
              (r) => r.name == e['role'],
              orElse: () => UserRole.viewer,
            ),
          ),
        )
        .toList();
  }

  @override
  Future<ScheduleEvent> updateEvent(
    ScheduleEvent event, {
    bool sendNotification = true,
  }) async {
    await _api.patch(
      '/events/${event.id}',
      body: {
        'title': event.title,
        'type': event.type.name,
        'subgroup': event.subgroup,
        'building': event.building,
        'instructor': event.instructor,
        'room': event.room,
        'change_status': event.changeStatus.name,
        'notes': event.notes,
        'color_id': event.colorId,
        'is_repeating': event.repeatPattern.isNotEmpty,
        'repeat_pattern':
            event.repeatPattern.isEmpty ? 'none' : event.repeatPattern,
        'send_notification': sendNotification,
      },
    );
    return event;
  }

  @override
  Future<ScheduleEvent> createEvent(
    ScheduleEvent event, {
    bool sendNotification = true,
  }) async {
    await _api.post(
      '/groups/${event.groupId}/events',
      body: {
        'title': event.title,
        'type': event.type.name,
        'subgroup': event.subgroup,
        'start': event.start.toIso8601String(),
        'end': event.end.toIso8601String(),
        'room': event.room,
        'building': event.building,
        'instructor': event.instructor,
        'notes': event.notes,
        'color_id': event.colorId,
        'is_repeating': event.repeatPattern.isNotEmpty,
        'repeat_pattern':
            event.repeatPattern.isEmpty ? 'none' : event.repeatPattern,
        'send_notification': sendNotification,
      },
    );
    return event;
  }

  ScheduleEvent _eventFromJson(dynamic e) {
    final map = e as Map<String, dynamic>;
    return ScheduleEvent(
      id: map['id'] as String,
      groupId: map['group_id'] as String,
      title: map['title'] as String,
      type: ClassType.values.firstWhere(
        (t) => t.name == map['type'],
        orElse: () => ClassType.lecture,
      ),
      subgroup: (map['subgroup'] as String?) ?? 'Wszystkie',
      start: DateTime.parse(map['start'] as String),
      end: DateTime.parse(map['end'] as String),
      room: (map['room'] as String?) ?? '',
      building: (map['building'] as String?) ?? '',
      instructor: (map['instructor'] as String?) ?? '',
      notes: (map['notes'] as String?) ?? '',
      changeStatus: ClassChangeStatus.values.firstWhere(
        (c) => c.name == map['change_status'],
        orElse: () => ClassChangeStatus.none,
      ),
      colorId: int.tryParse(
            '${map['color_id'] ?? map['highlight_color_id']}',
          ) ??
          0,
      repeatPattern: map['is_repeating'] == false ||
              map['repeat_pattern'] == 'none'
          ? ''
          : (map['repeat_pattern'] as String?) ?? '',
    );
  }

  @override
  Future<ScheduleGroup> createSchedule(String name, String description) async {
    final data = await _api.post(
      '/schedules/create',
      body: {'name': name, 'description': description},
    ) as Map<String, dynamic>;
    return ScheduleGroup(
      id: (data['id'] as String?) ?? '',
      name: (data['name'] as String?) ?? name,
      university: (data['description'] as String?) ?? description,
      inviteCode: (data['invite_code'] as String?) ?? '',
      isCreator: true,
      subgroups: const ['Wszystkie'],
    );
  }

  @override
  Future<ScheduleGroup> joinSchedule(String inviteCode) async {
    final data = await _api.post(
      '/groups/join',
      body: {'invite_code': inviteCode},
    ) as Map<String, dynamic>;
    return ScheduleGroup(
      id: (data['id'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      university: (data['university'] as String?) ?? '',
      inviteCode: (data['invite_code'] as String?) ?? inviteCode,
      subgroups: const ['Wszystkie'],
    );
  }

  @override
  Future<List<InviteCode>> fetchInvites(String groupId) async {
    final list = await _api.get('/groups/$groupId/invites') as List<dynamic>;
    return list
        .map(
          (e) => InviteCode(
            id: e['id'] as int,
            code: e['code'] as String,
            maxUses: e['max_uses'] as int?,
            currentUses: e['current_uses'] as int,
            expiresAt: DateTime.parse(e['expires_at'] as String).toLocal(),
          ),
        )
        .toList();
  }

  @override
  Future<void> createInvite(String groupId,
      {int? maxUses, required int days}) async {
    await _api.post(
      '/groups/$groupId/invite',
      body: {'max_uses': maxUses, 'days': days},
    );
  }

  @override
  Future<void> revokeInvite(String groupId, int inviteId) async {
    await _api.post('/groups/$groupId/invites/$inviteId/revoke');
  }

  @override
  Future<void> leaveSchedule(String groupId) async {
    await _api.post('/groups/$groupId/leave');
  }

  @override
  Future<void> deleteEvent(ScheduleEvent event) async {
    await _api.post(
      '/events/delete',
      body: {
        'schedule_id': int.tryParse(event.groupId) ?? event.groupId,
        'event_id': int.tryParse(event.id) ?? event.id,
      },
    );
  }
}
