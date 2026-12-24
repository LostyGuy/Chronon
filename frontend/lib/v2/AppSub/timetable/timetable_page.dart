import 'package:flutter/material.dart';

import 'package:chronon/v2/Shared/theme/chronon_colors.dart';
import 'package:chronon/v2/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v2/Shared/theme/chronon_typography.dart';
import 'package:chronon/v2/Shared/widgets/chronon_button.dart';
import 'package:chronon/v2/AppSub/timetable/timetable_controller.dart';
import 'package:chronon/v2/AppSub/timetable/timetable_dialogs.dart';
import 'package:chronon/v2/AppSub/timetable/timetable_models.dart';

/// Weekly timetable: schedule picker, filters, grid and class inspector.
class TimetablePage extends StatefulWidget {
  const TimetablePage({super.key, required this.controller});

  final TimetableController controller;

  @override
  State<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  static const _dayNames = [
    'Poniedziałek', 'Wtorek', 'Środa', 'Czwartek', 'Piątek', 'Sobota',
    'Niedziela',
  ];

  ClassKind? _filter;
  bool _weekView = true;
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  int? _selectedId;

  TimetableController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _c.load());
  }

  // Calendar arithmetic (not Duration) so daylight saving cannot shift a day.
  DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
  DateTime get _monday => _addDays(_date, 1 - _date.weekday);
  bool get _canManage => _c.selected?.canManage ?? false;

  List<ClassEvent> _eventsOn(DateTime day) => _c.events
      .where((e) =>
          e.occursOn(day) && (_filter == null || e.kind == _filter))
      .toList()
    ..sort((a, b) => a.startHour.compareTo(b.startHour));

  List<DateTime> get _days {
    if (!_weekView) return [_date];
    final weekend = [5, 6].any((i) => _eventsOn(_addDays(_monday, i)).isNotEmpty);
    return [for (var i = 0; i < (weekend ? 7 : 5); i++) _addDays(_monday, i)];
  }

  void _move(int direction) =>
      setState(() => _date = _addDays(_date, direction * (_weekView ? 7 : 1)));

  Future<void> _newSchedule() async {
    final name = await askScheduleName(context);
    if (name != null) await _c.createSchedule(name);
  }

  Future<void> _deleteSchedule() async {
    if (await confirm(context,
        'Usunąć plan "${_c.selected!.name}" i wszystkie zajęcia?')) {
      await _c.deleteSchedule();
    }
  }

  Future<void> _edit([ClassEvent? event]) async {
    final result = await editEvent(context, event: event, day: _date);
    if (result == null) return;
    await _c.saveEvent(result);
    // Show the week the class was saved in.
    if (mounted && !result.weekly) {
      setState(() => _date = DateUtils.dateOnly(result.start));
    }
  }

  Future<void> _delete(ClassEvent event) async {
    final every = event.weekly ? ' Znikną wszystkie tygodnie.' : '';
    if (await confirm(context, 'Usunąć "${event.title}"?$every')) {
      await _c.deleteEvent(event);
    }
  }

  void _select(ClassEvent event, bool narrow) {
    setState(() => _selectedId = event.id);
    if (!narrow) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ChrononColors.navySurface,
      builder: (sheet) => _buildInspector(event,
          beforeAction: () => Navigator.pop(sheet)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final narrow = ChrononBreakpoints.isNarrow(context);

    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) {
        final selected =
            _c.events.where((e) => e.id == _selectedId).firstOrNull;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTopBar(),
            const SizedBox(height: ChrononSpacing.md),
            _buildFilterBar(),
            const SizedBox(height: ChrononSpacing.md),
            if (_c.busy) const LinearProgressIndicator(),
            if (_c.error != null)
              Text(_c.error!,
                  style: ChrononTypography.body
                      .copyWith(color: ChrononColors.alert)),
            Expanded(
              child: _c.selected == null
                  ? Center(
                      child: Text(
                        _c.busy || _c.error != null
                            ? ''
                            : 'Brak planów. Utwórz pierwszy.',
                        style: ChrononTypography.body,
                      ),
                    )
                  : narrow
                      ? _buildGrid(narrow)
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: _buildGrid(narrow)),
                            const SizedBox(width: ChrononSpacing.md),
                            SizedBox(
                                width: 280, child: _buildInspector(selected)),
                          ],
                        ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTopBar() {
    final days = _days;
    String f(DateTime d) => '${d.day}.${d.month.toString().padLeft(2, '0')}';
    return Wrap(
      spacing: ChrononSpacing.md,
      runSpacing: ChrononSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (_c.selected != null)
          DropdownButton<int>(
            value: _c.selected!.id,
            items: [
              for (final s in _c.schedules)
                DropdownMenuItem(value: s.id, child: Text(s.name)),
            ],
            onChanged: _c.busy
                ? null
                : (id) =>
                    _c.select(_c.schedules.firstWhere((s) => s.id == id)),
          ),
        ChrononButton(
          label: 'Nowy plan',
          onPressed: _c.busy ? null : _newSchedule,
        ),
        if (_canManage)
          IconButton(
            tooltip: 'Usuń plan',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _c.busy ? null : _deleteSchedule,
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Wstecz',
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: () => _move(-1),
            ),
            Text(
              _weekView
                  ? '${f(days.first)} – ${f(days.last)}.${days.last.year}'
                  : '${f(_date)}.${_date.year}',
              style: ChrononTypography.label,
            ),
            IconButton(
              tooltip: 'Dalej',
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: () => _move(1),
            ),
          ],
        ),
        TextButton(
          onPressed: () =>
              setState(() => _date = DateUtils.dateOnly(DateTime.now())),
          child: const Text('Dziś'),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return Wrap(
      spacing: ChrononSpacing.sm,
      runSpacing: ChrononSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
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
        _FilterPill(
          label: 'Wszystkie',
          selected: _filter == null,
          onTap: () => setState(() => _filter = null),
        ),
        for (final k in ClassKind.values)
          _FilterPill(
            label: k.label,
            selected: _filter == k,
            onTap: () => setState(() => _filter = k),
          ),
        if (_canManage)
          ChrononButton(
            label: '+ Dodaj zajęcia',
            onPressed: _c.busy ? null : _edit,
          ),
      ],
    );
  }

  /// Puts overlapping classes side by side.
  List<Widget> _placeDay(DateTime day, double width, double firstHour,
      double hourHeight, bool narrow) {
    final events = _eventsOn(day);
    final laneEnds = <double>[];
    final lanes = <ClassEvent, int>{};
    for (final e in events) {
      var lane = laneEnds.indexWhere((end) => end <= e.startHour);
      if (lane < 0) {
        lane = laneEnds.length;
        laneEnds.add(e.endHour);
      } else {
        laneEnds[lane] = e.endHour;
      }
      lanes[e] = lane;
    }
    final laneWidth =
        (width - 8) / (laneEnds.isEmpty ? 1 : laneEnds.length);
    return [
      for (final e in events)
        Positioned(
          top: (e.startHour - firstHour) * hourHeight,
          left: 4 + lanes[e]! * laneWidth,
          width: laneWidth - 2,
          height: ((e.endHour - e.startHour) * hourHeight - 4)
              .clamp(28.0, double.infinity),
          child: _ClassCard(
            entry: e,
            selected: e.id == _selectedId,
            onTap: () => _select(e, narrow),
          ),
        ),
    ];
  }

  Widget _buildGrid(bool narrow) {
    const hourHeight = 80.0;
    final days = _days;
    var first = 8;
    var last = 16;
    for (final day in days) {
      for (final e in _eventsOn(day)) {
        if (e.start.hour < first) first = e.start.hour;
        if (e.endHour.ceil() > last) last = e.endHour.ceil();
      }
    }

    final grid = Container(
      decoration: BoxDecoration(
        color: ChrononColors.abyss,
        borderRadius: BorderRadius.circular(ChrononRadius.lg),
        border: Border.all(color: ChrononColors.navyBorder),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                const SizedBox(width: 56),
                for (final d in days)
                  Expanded(
                    child: Column(
                      children: [
                        Text(_dayNames[d.weekday - 1],
                            style: ChrononTypography.label),
                        Text('${d.day}.${d.month}',
                            style: ChrononTypography.caption),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: SizedBox(
                height: (last - first) * hourHeight + 16,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 56,
                      child: Stack(
                        children: [
                          for (var h = first; h <= last; h++)
                            Positioned(
                              top: (h - first) * hourHeight,
                              right: 8,
                              child: Text(
                                '${h.toString().padLeft(2, '0')}:00',
                                style: ChrononTypography.caption,
                              ),
                            ),
                        ],
                      ),
                    ),
                    for (final d in days)
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, box) => Stack(
                            children: [
                              for (var h = 0; h <= last - first; h++)
                                Positioned(
                                  top: h * hourHeight,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    height: 1,
                                    color: ChrononColors.navyBorder,
                                  ),
                                ),
                              ..._placeDay(d, box.maxWidth, first.toDouble(),
                                  hourHeight, narrow),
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

    // On phones the week scrolls sideways rather than squeezing the columns.
    if (!narrow || !_weekView) return grid;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(width: 56 + days.length * 140, child: grid),
    );
  }

  Widget _buildInspector(ClassEvent? e, {VoidCallback? beforeAction}) {
    return Container(
      padding: const EdgeInsets.all(ChrononSpacing.lg),
      decoration: BoxDecoration(
        color: ChrononColors.navySurface,
        borderRadius: BorderRadius.circular(ChrononRadius.lg),
        border: Border.all(color: ChrononColors.navyBorder),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Szczegóły zajęć', style: ChrononTypography.title),
            const SizedBox(height: ChrononSpacing.lg),
            if (e == null)
              const Text('Wybierz zajęcia.', style: ChrononTypography.body)
            else ...[
              Text('${e.title} (${e.kind.label})',
                  style: ChrononTypography.label),
              const SizedBox(height: ChrononSpacing.md),
              _InspectorRow(
                  icon: Icons.access_time_rounded, text: e.timeRange),
              const SizedBox(height: ChrononSpacing.sm),
              _InspectorRow(icon: Icons.meeting_room_outlined, text: e.room),
              if (e.lecturer.isNotEmpty) ...[
                const SizedBox(height: ChrononSpacing.sm),
                _InspectorRow(
                    icon: Icons.person_outline_rounded, text: e.lecturer),
              ],
              if (_canManage) ...[
                const SizedBox(height: ChrononSpacing.lg),
                Wrap(
                  spacing: ChrononSpacing.sm,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edytuj'),
                      onPressed: () {
                        beforeAction?.call();
                        _edit(e);
                      },
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Usuń'),
                      onPressed: () {
                        beforeAction?.call();
                        _delete(e);
                      },
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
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

  final ClassEvent entry;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeColor = switch (entry.kind) {
      ClassKind.lecture => ChrononColors.cyanAccent,
      ClassKind.lab1 || ClassKind.lab2 => ChrononColors.success,
      ClassKind.exercise => ChrononColors.textMuted,
      ClassKind.seminar => const Color(0xFF8B5CF6),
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
          // Short classes clip their content instead of overflowing.
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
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
                  entry.kind.label,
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
            ],
          ),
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
