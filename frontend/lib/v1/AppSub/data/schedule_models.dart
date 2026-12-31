import 'package:flutter/material.dart';

enum UserRole { viewer, moderator, admin }

enum ClassType { lecture, lab, exercise, project }

enum ClassChangeStatus { none, roomChanged, cancelled }

class AuditEntry {
  const AuditEntry({
    required this.timestamp,
    required this.author,
    required this.summary,
  });

  final DateTime timestamp;
  final String author;
  final String summary;
}

class ScheduleEvent {
  const ScheduleEvent({
    required this.id,
    required this.groupId,
    required this.title,
    required this.type,
    required this.subgroup,
    required this.start,
    required this.end,
    required this.room,
    required this.building,
    this.instructor = '',
    this.notes = '',
    this.repeatPattern = '',
    this.colorId = 0,
    this.changeStatus = ClassChangeStatus.none,
    this.auditLog = const [],
  });

  final String id;
  final String groupId;
  final String title;
  final ClassType type;
  final String subgroup;
  final DateTime start;
  final DateTime end;
  final String room;
  final String building;
  final String instructor;
  final String notes;

  /// See `Recurrence`. Empty for a one-off event.
  final String repeatPattern;

  /// Outline colour, see `eventColors`. 0 means none.
  final int colorId;
  final ClassChangeStatus changeStatus;
  final List<AuditEntry> auditLog;

  ScheduleEvent copyWith({
    String? title,
    ClassType? type,
    String? subgroup,
    DateTime? start,
    DateTime? end,
    String? room,
    String? building,
    String? instructor,
    String? notes,
    String? repeatPattern,
    int? colorId,
    ClassChangeStatus? changeStatus,
    List<AuditEntry>? auditLog,
  }) {
    return ScheduleEvent(
      id: id,
      groupId: groupId,
      title: title ?? this.title,
      type: type ?? this.type,
      subgroup: subgroup ?? this.subgroup,
      start: start ?? this.start,
      end: end ?? this.end,
      room: room ?? this.room,
      building: building ?? this.building,
      instructor: instructor ?? this.instructor,
      notes: notes ?? this.notes,
      repeatPattern: repeatPattern ?? this.repeatPattern,
      colorId: colorId ?? this.colorId,
      changeStatus: changeStatus ?? this.changeStatus,
      auditLog: auditLog ?? this.auditLog,
    );
  }
}

class ScheduleGroup {
  const ScheduleGroup({
    required this.id,
    required this.name,
    required this.university,
    required this.inviteCode,
    required this.subgroups,
    this.isCreator = false,
  });

  final String id;
  final String name;
  final String university;
  final String inviteCode;
  final List<String> subgroups;

  /// Whether the signed-in user created this calendar.
  final bool isCreator;
}

class InviteCode {
  const InviteCode({
    required this.id,
    required this.code,
    required this.maxUses,
    required this.currentUses,
    required this.expiresAt,
  });

  final int id;
  final String code;

  /// Null means unlimited.
  final int? maxUses;
  final int currentUses;
  final DateTime expiresAt;
}

class ScheduleAlert {
  const ScheduleAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.status,
    this.unread = true,
  });

  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final ClassChangeStatus status;
  final bool unread;

  ScheduleAlert copyWith({bool? unread}) => ScheduleAlert(
        id: id,
        title: title,
        message: message,
        timestamp: timestamp,
        status: status,
        unread: unread ?? this.unread,
      );
}

class GroupMember {
  const GroupMember({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
}

String classTypeLabel(ClassType type, {required bool isPl}) {
  return switch (type) {
    ClassType.lecture => isPl ? 'Wykład' : 'Lecture',
    ClassType.lab => 'Lab',
    ClassType.exercise => isPl ? 'Ćw.' : 'Ex.',
    ClassType.project => isPl ? 'Projekt' : 'Project',
  };
}

Color classTypeColor(ClassType type) {
  return switch (type) {
    ClassType.lecture => const Color(0xFF2563EB),
    ClassType.lab => const Color(0xFF10B981),
    ClassType.exercise => const Color(0xFFF59E0B),
    ClassType.project => const Color(0xFF8B5CF6),
  };
}
