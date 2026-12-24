class Schedule {
  Schedule.fromJson(Map<String, dynamic> json)
      : id = json['schedule_id'] as int,
        name = json['name'] as String,
        canManage = json['can_manage'] as bool;

  final int id;
  final String name;
  final bool canManage;
}

/// Order of the filter pills. Stored as the English name, shown in Polish.
enum ClassKind {
  lecture('Wykład'),
  lab1('Lab 1'),
  lab2('Lab 2'),
  exercise('Ćwiczenia'),
  seminar('Seminarium');

  const ClassKind(this.label);
  final String label;
}

class ClassEvent {
  ClassEvent({
    this.id,
    required this.title,
    required this.kind,
    required this.room,
    required this.lecturer,
    required this.start,
    required this.end,
    required this.weekly,
  });

  /// The backend has no kind/room/lecturer columns, so all three are packed
  /// into `description` as "kind|room|lecturer".
  factory ClassEvent.fromJson(Map<String, dynamic> json) {
    final parts = (json['description'] as String? ?? '').split('|');
    final packed = parts.length == 3;
    return ClassEvent(
      id: json['event_id'] as int,
      title: json['title'] as String,
      kind: ClassKind.values.asNameMap()[packed ? parts[0] : ''] ??
          ClassKind.lecture,
      room: packed ? parts[1] : parts.join(' '),
      lecturer: packed ? parts[2] : '',
      start: DateTime.parse(json['start_at'] as String).toLocal(),
      end: DateTime.parse(json['end_at'] as String).toLocal(),
      weekly: json['is_repeating'] as bool,
    );
  }

  /// Null until the server has saved it.
  final int? id;
  final String title;
  final ClassKind kind;
  final String room;
  final String lecturer;
  final DateTime start;
  final DateTime end;
  final bool weekly;

  String get description => '${kind.name}|$room|$lecturer';

  double get startHour => start.hour + start.minute / 60;
  double get endHour => end.hour + end.minute / 60;

  String get timeRange {
    String f(DateTime d) =>
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    return '${f(start)}–${f(end)}';
  }

  bool occursOn(DateTime day) {
    final date = DateTime(day.year, day.month, day.day);
    final first = DateTime(start.year, start.month, start.day);
    if (date == first) return true;
    return weekly && date.isAfter(first) && date.weekday == first.weekday;
  }
}
