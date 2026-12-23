import 'package:flutter/material.dart';

import 'package:chronon/v2/Shared/theme/chronon_colors.dart';
import 'package:chronon/v2/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v2/Shared/theme/chronon_typography.dart';
import 'package:chronon/v2/Shared/widgets/chronon_button.dart';

enum _ClassKind { lecture, lab, exercise, seminar }

class _TimetableEntry {
  const _TimetableEntry({
    required this.dayIndex,
    required this.startHour,
    required this.durationHours,
    required this.timeRange,
    required this.title,
    required this.kindLabel,
    required this.kind,
    required this.room,
    required this.lecturer,
    this.statusBadge,
    this.isAlert = false,
    this.changeLog,
    this.notificationLog,
  });

  final int dayIndex; // 0 = Mon .. 4 = Fri
  final double startHour;
  final double durationHours;
  final String timeRange;
  final String title;
  final String kindLabel;
  final _ClassKind kind;
  final String room;
  final String lecturer;
  final String? statusBadge;
  final bool isAlert;
  final String? changeLog;
  final String? notificationLog;
}

const _sampleEntries = <_TimetableEntry>[
  _TimetableEntry(
    dayIndex: 0,
    startHour: 8.25,
    durationHours: 1.5,
    timeRange: '08:15–09:45',
    title: 'Analiza Matematyczna',
    kindLabel: 'Wykład',
    kind: _ClassKind.lecture,
    room: 'Sala 112',
    lecturer: 'dr hab. inż. A. Kowalski',
    statusBadge: 'ZMIANA SALI',
    changeLog: 'Zmieniono salę dzisiaj o 08:12\nprzez: Starosta (M. Knasiecki)',
    notificationLog: 'Powiadomiono 24 osoby przez\nPush/Email',
  ),
  _TimetableEntry(
    dayIndex: 0,
    startHour: 10.0,
    durationHours: 1.5,
    timeRange: '10:00–11:30',
    title: 'Algorytmy i Struktury Danych',
    kindLabel: 'Laboratorium — Lab 1',
    kind: _ClassKind.lab,
    room: 'Sala L04, Bud. A',
    lecturer: 'mgr inż. P. Nowak',
  ),
  _TimetableEntry(
    dayIndex: 1,
    startHour: 10.0,
    durationHours: 1.5,
    timeRange: '10:00–11:30',
    title: 'Fizyka',
    kindLabel: 'Ćwiczenia',
    kind: _ClassKind.exercise,
    room: 'Sala 302',
    lecturer: 'dr K. Wiśniewski',
    statusBadge: 'ODWOŁANE',
    isAlert: true,
    changeLog: 'Odwołano zajęcia dzisiaj o 07:45\nprzez: Starosta (M. Knasiecki)',
    notificationLog: 'Powiadomiono 24 osoby przez\nPush/Email',
  ),
  _TimetableEntry(
    dayIndex: 1,
    startHour: 11.75,
    durationHours: 1.5,
    timeRange: '11:45–13:15',
    title: 'Metody Numeryczne',
    kindLabel: 'Wykład',
    kind: _ClassKind.lecture,
    room: 'Aula 3',
    lecturer: 'prof. dr hab. J. Zieliński',
  ),
  _TimetableEntry(
    dayIndex: 2,
    startHour: 8.25,
    durationHours: 1.5,
    timeRange: '08:15–09:45',
    title: 'Programowanie Obiektowe',
    kindLabel: 'Laboratorium — Lab 2',
    kind: _ClassKind.lab,
    room: 'Sala L08, Bud. A',
    lecturer: 'mgr inż. M. Wójcik',
  ),
  _TimetableEntry(
    dayIndex: 2,
    startHour: 12.0,
    durationHours: 1.5,
    timeRange: '12:00–13:30',
    title: 'Bazy Danych',
    kindLabel: 'Wykład',
    kind: _ClassKind.lecture,
    room: 'Aula 1',
    lecturer: 'dr inż. T. Kamiński',
  ),
  _TimetableEntry(
    dayIndex: 3,
    startHour: 10.0,
    durationHours: 1.5,
    timeRange: '10:00–11:30',
    title: 'Systemy Operacyjne',
    kindLabel: 'Laboratorium — Lab 1',
    kind: _ClassKind.lab,
    room: 'Sala L12, Bud. A',
    lecturer: 'mgr inż. R. Lewandowski',
  ),
  _TimetableEntry(
    dayIndex: 3,
    startHour: 13.75,
    durationHours: 1.5,
    timeRange: '13:45–15:15',
    title: 'Architektura Komputerów',
    kindLabel: 'Wykład',
    kind: _ClassKind.lecture,
    room: 'Aula 2',
    lecturer: 'dr inż. S. Dąbrowski',
  ),
  _TimetableEntry(
    dayIndex: 4,
    startHour: 8.25,
    durationHours: 1.5,
    timeRange: '08:15–09:45',
    title: 'Seminarium Dyplomowe',
    kindLabel: 'Seminarium',
    kind: _ClassKind.seminar,
    room: 'Sala 211',
    lecturer: 'prof. dr hab. E. Szymańska',
  ),
];

/// Weekly timetable view with top controls, filter pills, 5-day grid, and
/// right-hand class details inspector.
class TimetablePage extends StatefulWidget {
  const TimetablePage({super.key});

  @override
  State<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  String _selectedFilter = 'Wszystkie';
  bool _weekView = true;
  _TimetableEntry _selected = _sampleEntries.first;

  static const _filters = ['Wszystkie', 'Lab 1', 'Lab 2', 'Ćw. A', 'Wykłady'];
  static const _days = [
    ('Poniedziałek', '12.10'),
    ('Wtorek', '13.10'),
    ('Środa', '14.10'),
    ('Czwartek', '15.10'),
    ('Piątek', '16.10'),
  ];

  List<_TimetableEntry> get _filteredEntries {
    if (_selectedFilter == 'Wszystkie') return _sampleEntries;
    if (_selectedFilter == 'Wykłady') {
      return _sampleEntries
          .where((e) => e.kind == _ClassKind.lecture)
          .toList();
    }
    if (_selectedFilter == 'Ćw. A') {
      return _sampleEntries
          .where((e) => e.kind == _ClassKind.exercise)
          .toList();
    }
    return _sampleEntries
        .where((e) => e.kindLabel.contains(_selectedFilter))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final narrow = ChrononBreakpoints.isNarrow(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTopBar(),
        const SizedBox(height: ChrononSpacing.md),
        _buildFilterBar(),
        const SizedBox(height: ChrononSpacing.md),
        Expanded(
          child: narrow
              ? _buildGrid()
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _buildGrid()),
                    const SizedBox(width: ChrononSpacing.md),
                    SizedBox(width: 280, child: _buildInspector()),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildTopBar() {
    return Wrap(
      spacing: ChrononSpacing.md,
      runSpacing: ChrononSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: ChrononColors.navySurface,
            borderRadius: BorderRadius.circular(ChrononRadius.md),
            border: Border.all(color: ChrononColors.navyBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Politechnika Poznańska — Informatyka Sem. 4',
                style: ChrononTypography.label.copyWith(
                  color: ChrononColors.textMain,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: ChrononColors.textMuted,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: ChrononColors.navySurface,
            borderRadius: BorderRadius.circular(ChrononRadius.md),
            border: Border.all(color: ChrononColors.navyBorder),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.chevron_left_rounded,
                size: 18,
                color: ChrononColors.textMuted,
              ),
              SizedBox(width: 10),
              Text('12 – 18 paź 2026', style: ChrononTypography.label),
              SizedBox(width: 10),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: ChrononColors.textMuted,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: ChrononColors.navySurface,
            borderRadius: BorderRadius.circular(ChrononRadius.md),
            border: Border.all(color: ChrononColors.navyBorder),
          ),
          child: const Text('Dziś', style: ChrononTypography.label),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: ChrononColors.navySurface,
            borderRadius: BorderRadius.circular(ChrononRadius.md),
            border: Border.all(color: ChrononColors.navyBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SegmentButton(
                label: 'Dzień',
                selected: !_weekView,
                onTap: () => setState(() => _weekView = false),
              ),
              _SegmentButton(
                label: 'Tydzień',
                selected: _weekView,
                onTap: () => setState(() => _weekView = true),
              ),
            ],
          ),
        ),
        const SizedBox(width: ChrononSpacing.md),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in _filters) ...[
                  _FilterPill(
                    label: f,
                    selected: _selectedFilter == f,
                    onTap: () => setState(() => _selectedFilter = f),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: ChrononSpacing.md),
        ChrononButton(
          label: '+ Dodaj zajęcia',
          variant: ChrononButtonVariant.primary,
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildGrid() {
    const startHour = 8.0;
    const hourHeight = 68.0;
    final entries = _filteredEntries;

    return Container(
      decoration: BoxDecoration(
        color: ChrononColors.abyss,
        borderRadius: BorderRadius.circular(ChrononRadius.lg),
        border: Border.all(color: ChrononColors.navyBorder),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: ChrononColors.navyBorder),
              ),
            ),
            child: Row(
              children: [
                const SizedBox(width: 56),
                for (final day in _days)
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          day.$1,
                          style: ChrononTypography.label.copyWith(
                            color: ChrononColors.textMain,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(day.$2, style: ChrononTypography.caption),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: SizedBox(
                height: 8 * hourHeight + 16,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 56,
                      child: Column(
                        children: [
                          for (var h = 8; h <= 16; h += 2)
                            SizedBox(
                              height: hourHeight * (h == 16 ? 0.5 : 2),
                              child: Align(
                                alignment: Alignment.topRight,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    right: 10,
                                    top: 4,
                                  ),
                                  child: Text(
                                    '${h.toString().padLeft(2, '0')}:00',
                                    style: ChrononTypography.caption,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    for (var d = 0; d < 5; d++)
                      Expanded(
                        child: Container(
                          decoration: const BoxDecoration(
                            border: Border(
                              left: BorderSide(color: ChrononColors.navyBorder),
                            ),
                          ),
                          child: Stack(
                            children: [
                              for (var h = 0; h < 8; h++)
                                Positioned(
                                  top: h * hourHeight,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    height: 1,
                                    color: ChrononColors.navyBorder.withValues(
                                      alpha: 0.45,
                                    ),
                                  ),
                                ),
                              for (final entry in entries.where(
                                (e) => e.dayIndex == d,
                              ))
                                Positioned(
                                  top: (entry.startHour - startHour) * hourHeight,
                                  left: 6,
                                  right: 6,
                                  height: entry.durationHours * hourHeight - 4,
                                  child: _ClassCard(
                                    entry: entry,
                                    selected: identical(entry, _selected),
                                    onTap: () =>
                                        setState(() => _selected = entry),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInspector() {
    final e = _selected;
    return Container(
      padding: const EdgeInsets.all(ChrononSpacing.lg),
      decoration: BoxDecoration(
        color: ChrononColors.navySurface,
        borderRadius: BorderRadius.circular(ChrononRadius.lg),
        border: Border.all(color: ChrononColors.navyBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Szczegóły zajęć', style: ChrononTypography.title),
          const SizedBox(height: ChrononSpacing.lg),
          Text(
            '${e.title} (${e.kindLabel})',
            style: ChrononTypography.label.copyWith(
              color: ChrononColors.textMain,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: ChrononSpacing.md),
          _InspectorRow(icon: Icons.access_time_rounded, text: e.timeRange),
          const SizedBox(height: ChrononSpacing.sm),
          _InspectorRow(icon: Icons.meeting_room_outlined, text: e.room),
          const SizedBox(height: ChrononSpacing.sm),
          _InspectorRow(icon: Icons.person_outline_rounded, text: e.lecturer),
          if (e.changeLog != null || e.notificationLog != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: ChrononSpacing.lg),
              child: Divider(),
            ),
          ],
          if (e.changeLog != null) ...[
            _InspectorRow(
              icon: Icons.edit_calendar_outlined,
              text: e.changeLog!,
            ),
            const SizedBox(height: ChrononSpacing.md),
          ],
          if (e.notificationLog != null)
            _InspectorRow(
              icon: Icons.notifications_none_rounded,
              text: e.notificationLog!,
            ),
        ],
      ),
    );
  }
}

class _InspectorRow extends StatelessWidget {
  const _InspectorRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: ChrononColors.textMuted),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: ChrononTypography.body.copyWith(fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard({
    required this.entry,
    required this.selected,
    required this.onTap,
  });

  final _TimetableEntry entry;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeColor = switch (entry.kind) {
      _ClassKind.lecture => ChrononColors.cyanAccent,
      _ClassKind.lab => ChrononColors.success,
      _ClassKind.exercise => ChrononColors.textMuted,
      _ClassKind.seminar => const Color(0xFF8B5CF6),
    };

    return Material(
      color: ChrononColors.navyRaised,
      borderRadius: BorderRadius.circular(ChrononRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ChrononRadius.md),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ChrononRadius.md),
            border: Border.all(
              color: selected
                  ? ChrononColors.cyanAccent
                  : ChrononColors.navyBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.timeRange,
                style: ChrononTypography.caption.copyWith(fontSize: 11),
              ),
              const SizedBox(height: 2),
              Text(
                entry.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: ChrononTypography.label.copyWith(
                  color: ChrononColors.textMain,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  entry.kindLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                entry.room,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ChrononTypography.caption.copyWith(fontSize: 11),
              ),
              if (entry.statusBadge != null) ...[
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: entry.isAlert
                        ? ChrononColors.alertSoft
                        : ChrononColors.warningSoft,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    entry.statusBadge!,
                    style: TextStyle(
                      color: entry.isAlert
                          ? ChrononColors.alert
                          : ChrononColors.warning,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(ChrononRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? ChrononColors.navyRaised : Colors.transparent,
          borderRadius: BorderRadius.circular(ChrononRadius.md),
        ),
        child: Text(
          label,
          style: ChrononTypography.label.copyWith(
            color: selected ? ChrononColors.textMain : ChrononColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(ChrononRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? ChrononColors.cyanSoft : ChrononColors.navySurface,
          borderRadius: BorderRadius.circular(ChrononRadius.md),
          border: Border.all(
            color: selected
                ? ChrononColors.cyanAccent
                : ChrononColors.navyBorder,
          ),
        ),
        child: Text(
          label,
          style: ChrononTypography.label.copyWith(
            color: selected ? ChrononColors.textMain : ChrononColors.textMuted,
          ),
        ),
      ),
    );
  }
}
