import 'package:flutter/material.dart';

import 'package:chronon/v1/AppSub/data/app_state.dart';
import 'package:chronon/v1/AppSub/data/schedule_models.dart';
import 'package:chronon/v1/AppSub/theme/app_theme.dart';

class TimetablePage extends StatefulWidget {
  const TimetablePage({super.key, required this.appState});

  final AppState appState;

  @override
  State<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  late DateTime _weekStart;
  late int _selectedDayIndex; // 0 = Mon .. 6 = Sun
  bool? _forceWeekView;
  String? _selectedEventId;
  ScheduleEvent? get _selectedEvent {
    if (_selectedEventId == null) return null;
    for (final e in _events) {
      if (e.id == _selectedEventId) return e;
    }
    return null;
  }
  List<ScheduleGroup> _groups = [];
  List<ScheduleEvent> _events = [];
  bool _loading = true;
  String? _loadedGroupId;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _weekStart = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    _selectedDayIndex = now.weekday - 1;
    widget.appState.addListener(_onAppStateChanged);
    _loadData();
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onAppStateChanged);
    super.dispose();
  }

  void _onAppStateChanged() {
    if (widget.appState.activeGroupId != _loadedGroupId) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    _loadedGroupId = widget.appState.activeGroupId;
    setState(() => _loading = true);
    try {
      final groups = await widget.appState.repository.fetchGroups();
      final List<ScheduleEvent> events;
      if (widget.appState.activeGroupId == '__all__') {
        final perGroup = await Future.wait(
          groups.map(
            (g) => widget.appState.repository.fetchEvents(g.id, _weekStart),
          ),
        );
        events = perGroup.expand((e) => e).toList();
      } else {
        events = await widget.appState.repository.fetchEvents(
          widget.appState.activeGroupId,
          _weekStart,
        );
      }
      if (!mounted) return;
      setState(() {
        _groups = groups;
        _events = events;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool get _canEdit =>
      widget.appState.role == UserRole.moderator ||
      widget.appState.role == UserRole.admin;

  List<ScheduleEvent> get _filteredEvents {
    final sub = widget.appState.selectedSubgroup;
    if (sub == 'Wszystkie' || sub == 'All') return _events;
    return _events.where((e) => e.subgroup == sub).toList();
  }

  String _formatWeekRange() {
    final end = _weekStart.add(const Duration(days: 6));
    const monthsPl = [
      'sty',
      'lut',
      'mar',
      'kwi',
      'maj',
      'cze',
      'lip',
      'sie',
      'wrz',
      'paź',
      'lis',
      'gru',
    ];
    final m = monthsPl[end.month - 1];
    return '${_weekStart.day}–${end.day} $m';
  }

  void _openInspector(BuildContext context, ScheduleEvent event, bool isPhone) {
    if (isPhone) {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (_) => Padding(
          padding: const EdgeInsets.all(20),
          child: _EventInspector(
            appState: widget.appState,
            event: event,
            canEdit: _canEdit,
            onUpdated: (updated) {
              setState(() {
                final idx = _events.indexWhere((e) => e.id == updated.id);
                if (idx != -1) _events[idx] = updated;
              });
              Navigator.of(context).pop();
            },
          ),
        ),
      );
    } else {
      setState(() => _selectedEventId = event.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState.strings;
    final width = MediaQuery.sizeOf(context).width;
    final isPhone = width < 600;
    final isWeekView = _forceWeekView ?? !isPhone;

    final activeGroup = _groups.isEmpty
        ? null
        : _groups.firstWhere(
            (g) => g.id == widget.appState.activeGroupId,
            orElse: () => _groups.first,
          );

    return Scaffold(
      floatingActionButton: _canEdit
          ? FloatingActionButton.extended(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${s.addClass} (Starosta)')),
                );
              },
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(s.addClass),
            )
          : null,
      body: Column(
        children: [
          // Top Controls
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.card,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (activeGroup != null)
                      SizedBox(
                        width: isPhone ? double.infinity : 240,
                        child: DropdownButtonFormField<String>(
                          initialValue: activeGroup.id,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: '__all__',
                              child: Text(
                                s.allSubgroups,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            for (final g in _groups)
                              DropdownMenuItem(
                                value: g.id,
                                child: Text(
                                  g.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (id) {
                            if (id != null) {
                              widget.appState.setActiveGroup(id);
                            }
                          },
                        ),
                      ),
                    // Schedule & Event actions
                    OutlinedButton.icon(
                      onPressed: () => _showCreateScheduleDialog(context),
                      icon: const Icon(Icons.playlist_add_rounded, size: 18),
                      label: const Text('Dodaj plan'),
                    ),
                    if (widget.appState.activeGroupId != '__all__')
                      OutlinedButton.icon(
                        onPressed: () => _confirmLeaveSchedule(
                          context,
                          widget.appState.activeGroupId,
                        ),
                        icon: const Icon(Icons.exit_to_app_rounded, size: 18),
                        label: const Text('Opuść plan'),
                      ),
                    if (_canEdit)
                      FilledButton.icon(
                        onPressed: () => _showCreateEventDialog(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Dodaj zajęcia'),
                      ),
                    // Week navigator
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left_rounded),
                          onPressed: () {
                            setState(() {
                              _weekStart =
                                  _weekStart.subtract(const Duration(days: 7));
                            });
                            _loadData();
                          },
                        ),
                        Text(
                          _formatWeekRange(),
                          style: AppTheme.tabularTime.copyWith(fontSize: 14),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right_rounded),
                          onPressed: () {
                            setState(() {
                              _weekStart =
                                  _weekStart.add(const Duration(days: 7));
                            });
                            _loadData();
                          },
                        ),
                        OutlinedButton(
                onPressed: () async {
                  final titleCtrl = TextEditingController(text: ev.title);
                  final roomCtrl = TextEditingController(text: ev.room);
                  final buildingCtrl = TextEditingController(text: ev.building);
                  final instructorCtrl =
                      TextEditingController(text: ev.instructor);
                  final subgroupCtrl = TextEditingController(text: ev.subgroup);
                  final notesCtrl = TextEditingController(text: ev.notes);
                  var selectedType = ev.type;
                  var selectedStatus = ev.changeStatus;

                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => StatefulBuilder(
                      builder: (ctx, setDialogState) => AlertDialog(
                        title: const Text('Edytuj zajęcia'),
                        content: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextField(
                                controller: titleCtrl,
                                autofocus: true,
                                decoration:
                                    const InputDecoration(labelText: 'Tytuł'),
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<ClassType>(
                                initialValue: selectedType,
                                decoration:
                                    const InputDecoration(labelText: 'Typ'),
                                items: ClassType.values
                                    .map(
                                      (t) => DropdownMenuItem(
                                        value: t,
                                        child: Text(t.name),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setDialogState(() => selectedType = v);
                                  }
                                },
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<ClassChangeStatus>(
                                initialValue: selectedStatus,
                                decoration:
                                    const InputDecoration(labelText: 'Status'),
                                items: ClassChangeStatus.values
                                    .map(
                                      (st) => DropdownMenuItem(
                                        value: st,
                                        child: Text(st.name),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setDialogState(() => selectedStatus = v);
                                  }
                                },
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: roomCtrl,
                                decoration:
                                    const InputDecoration(labelText: 'Sala'),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: buildingCtrl,
                                decoration:
                                    const InputDecoration(labelText: 'Budynek'),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: instructorCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Prowadzący',
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: subgroupCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Podgrupa',
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: notesCtrl,
                                decoration:
                                    const InputDecoration(labelText: 'Notatki'),
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: Text(
                              MaterialLocalizations.of(ctx).cancelButtonLabel,
                            ),
                          ),
                          FilledButton(
                            onPressed: () {
                              if (titleCtrl.text.trim().isNotEmpty) {
                                Navigator.of(ctx).pop(true);
                              }
                            },
                            child: Text(
                              MaterialLocalizations.of(ctx).okButtonLabel,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );

                  final title = titleCtrl.text.trim();
                  final room = roomCtrl.text.trim();
                  final building = buildingCtrl.text.trim();
                  final instructor = instructorCtrl.text.trim();
                  final subgroup = subgroupCtrl.text.trim();
                  final notes = notesCtrl.text.trim();
                  titleCtrl.dispose();
                  roomCtrl.dispose();
                  buildingCtrl.dispose();
                  instructorCtrl.dispose();
                  subgroupCtrl.dispose();
                  notesCtrl.dispose();
                  if (confirmed != true || title.isEmpty) return;

                  final updated = ev.copyWith(
                    title: title,
                    type: selectedType,
                    changeStatus: selectedStatus,
                    room: room,
                    building: building,
                    instructor: instructor,
                    subgroup: subgroup.isEmpty ? 'Wszystkie' : subgroup,
                    notes: notes,
                  );
                  await widget.appState.repository.updateEvent(
                    updated,
                    sendNotification: _sendPush,
                  );
                  widget.onUpdated(updated);
                },
                child: const Text('Edytuj'),
              ),
              OutlinedButton(
                          onPressed: () {
                            final now = DateTime.now();
                            setState(() {
                              _weekStart = DateTime(now.year, now.month, now.day)
                                  .subtract(Duration(days: now.weekday - 1));
                              _selectedDayIndex = now.weekday - 1;
                            });
                            _loadData();
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: Text(s.today),
                        ),
                      ],
                    ),
                    // Day / Week toggle
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(value: false, label: Text(s.dayView)),
                        ButtonSegment(value: true, label: Text(s.weekView)),
                      ],
                      selected: {isWeekView},
                      onSelectionChanged: (set) {
                        setState(() => _forceWeekView = set.first);
                      },
                    ),
                  ],
                ),
                if (activeGroup != null) ...[
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final sub in activeGroup.subgroups) ...[
                          ChoiceChip(
                            label: Text(sub),
                            selected: widget.appState.selectedSubgroup == sub,
                            onSelected: (_) {
                              widget.appState.setSelectedSubgroup(sub);
                              setState(() {});
                            },
                          ),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Main Content + Side Inspector
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : Row(
                    children: [
                      Expanded(
                        child: isWeekView
                            ? _WeekTimeGrid(
                                weekStart: _weekStart,
                                events: _filteredEvents,
                                isPl: s.isPl,
                                onTapEvent: (e) =>
                                    _openInspector(context, e, isPhone),
                              )
                            : _DayListView(
                                weekStart: _weekStart,
                                selectedDayIndex: _selectedDayIndex,
                                events: _filteredEvents,
                                isPl: s.isPl,
                                emptyLabel: s.noClassesToday,
                                onSelectDay: (i) =>
                                    setState(() => _selectedDayIndex = i),
                                onTapEvent: (e) =>
                                    _openInspector(context, e, isPhone),
                              ),
                      ),
                      if (!isPhone && _selectedEvent != null) ...[
                        const VerticalDivider(width: 1, thickness: 1),
                        SizedBox(
                          width: 320,
                          child: Container(
                            color: AppColors.card,
                            padding: const EdgeInsets.all(18),
                            child: SingleChildScrollView(
                              child: _EventInspector(
                                appState: widget.appState,
                                event: _selectedEvent!,
                                canEdit: _canEdit,
                                onClose: () =>
                                    setState(() => _selectedEventId = null),
                                onUpdated: (updated) {
                                  setState(() {
                                    final idx = _events.indexWhere(
                                      (e) => e.id == updated.id,
                                    );
                                    if (idx != -1) _events[idx] = updated;
                                    _selectedEventId = updated.id;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _DayListView extends StatelessWidget {
  const _DayListView({
    required this.weekStart,
    required this.selectedDayIndex,
    required this.events,
    required this.isPl,
    required this.emptyLabel,
    required this.onSelectDay,
    required this.onTapEvent,
  });

  final DateTime weekStart;
  final int selectedDayIndex;
  final List<ScheduleEvent> events;
  final bool isPl;
  final String emptyLabel;
  final ValueChanged<int> onSelectDay;
  final ValueChanged<ScheduleEvent> onTapEvent;

  @override
  Widget build(BuildContext context) {
    const daysPl = ['Pn', 'Wt', 'Śr', 'Cz', 'Pt', 'Sb', 'Nd'];
    const daysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final labels = isPl ? daysPl : daysEn;

    final targetDate = weekStart.add(Duration(days: selectedDayIndex));
    final dayEvents = events
        .where(
          (e) =>
              e.start.year == targetDate.year &&
              e.start.month == targetDate.month &&
              e.start.day == targetDate.day,
        )
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final d = weekStart.add(Duration(days: i));
              final selected = i == selectedDayIndex;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    onTap: () => onSelectDay(i),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color:
                              selected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            labels[i],
                            style: TextStyle(
                              fontSize: 11,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            '${d.day}',
                            style: AppTheme.tabularTime.copyWith(
                              fontSize: 14,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        Expanded(
          child: dayEvents.isEmpty
              ? Center(
                  child: Text(
                    emptyLabel,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: dayEvents.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _ClassCard(
                    event: dayEvents[index],
                    isPl: isPl,
                    onTap: () => onTapEvent(dayEvents[index]),
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _showCreateScheduleDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dodaj plan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Nazwa planu'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Opis / uczelnia'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
          ),
        ],
      ),
    );
    final name = nameCtrl.text.trim();
    final desc = descCtrl.text.trim();
    nameCtrl.dispose();
    descCtrl.dispose();
    if (confirmed != true || name.isEmpty) return;
    final created = await widget.appState.repository.createSchedule(name, desc);
    widget.appState.setActiveGroup(created.id);
    await _loadData();
  }

  Future<void> _confirmLeaveSchedule(
    BuildContext context,
    String groupId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Opuść plan'),
        content: const Text('Czy na pewno chcesz opuścić wybrany plan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.appState.repository.leaveSchedule(groupId);
    widget.appState.setActiveGroup('__all__');
    await _loadData();
  }

  Future<void> _showCreateEventDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final roomCtrl = TextEditingController();
    final buildingCtrl = TextEditingController();
    final instructorCtrl = TextEditingController();
    final subgroupCtrl = TextEditingController(text: 'Wszystkie');
    final notesCtrl = TextEditingController();
    var selectedType = ClassType.lecture;
    final targetGroupId = widget.appState.activeGroupId == '__all__'
        ? (_groups.isNotEmpty ? _groups.first.id : '')
        : widget.appState.activeGroupId;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Dodaj zajęcia'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Tytuł'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<ClassType>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(labelText: 'Typ'),
                  items: ClassType.values
                      .map((t) => DropdownMenuItem(value: t, child: Text(t.name)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedType = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: roomCtrl,
                  decoration: const InputDecoration(labelText: 'Sala'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: buildingCtrl,
                  decoration: const InputDecoration(labelText: 'Budynek'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: instructorCtrl,
                  decoration: const InputDecoration(labelText: 'Prowadzący'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: subgroupCtrl,
                  decoration: const InputDecoration(labelText: 'Podgrupa'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'Notatki'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isNotEmpty) {
                  Navigator.of(ctx).pop(true);
                }
              },
              child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
            ),
          ],
        ),
      ),
    );

    final title = titleCtrl.text.trim();
    final room = roomCtrl.text.trim();
    final building = buildingCtrl.text.trim();
    final instructor = instructorCtrl.text.trim();
    final subgroup = subgroupCtrl.text.trim();
    final notes = notesCtrl.text.trim();
    titleCtrl.dispose();
    roomCtrl.dispose();
    buildingCtrl.dispose();
    instructorCtrl.dispose();
    subgroupCtrl.dispose();
    notesCtrl.dispose();
    if (confirmed != true || title.isEmpty || targetGroupId.isEmpty) return;

    final start = _weekStart.add(Duration(days: _selectedDayIndex, hours: 8));
    final created = ScheduleEvent(
      id: 'ev-${DateTime.now().millisecondsSinceEpoch}',
      groupId: targetGroupId,
      title: title,
      type: selectedType,
      subgroup: subgroup.isEmpty ? 'Wszystkie' : subgroup,
      start: start,
      end: start.add(const Duration(minutes: 90)),
      room: room,
      building: building,
      instructor: instructor,
      notes: notes,
    );
    await widget.appState.repository.createEvent(
      created,
      sendNotification: widget.appState.pushEnabled,
    );
    await _loadData();
  }
}

class _WeekTimeGrid extends StatelessWidget {
  const _WeekTimeGrid({
    required this.weekStart,
    required this.events,
    required this.isPl,
    required this.onTapEvent,
  });

  final DateTime weekStart;
  final List<ScheduleEvent> events;
  final bool isPl;
  final ValueChanged<ScheduleEvent> onTapEvent;

  static const double _hourHeight = 60.0;
  static const int _startHour = 8;
  static const int _endHour = 20;

  @override
  Widget build(BuildContext context) {
    const daysPl = ['Pn', 'Wt', 'Śr', 'Cz', 'Pt'];
    const daysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    final labels = isPl ? daysPl : daysEn;
    final totalHeight = (_endHour - _startHour) * _hourHeight;
    final now = DateTime.now();
    final nowMinutes = (now.hour - _startHour) * 60 + now.minute;
    final showNowLine =
        now.hour >= _startHour && now.hour < _endHour && now.weekday <= 5;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 56),
              for (var i = 0; i < 5; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      '${labels[i]} ${weekStart.add(Duration(days: i)).day}',
                      textAlign: TextAlign.center,
                      style: AppTheme.tabularTime.copyWith(fontSize: 13),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(
            height: totalHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Time axis
                SizedBox(
                  width: 56,
                  child: Stack(
                    children: [
                      for (var h = _startHour; h < _endHour; h++)
                        Positioned(
                          top: (h - _startHour) * _hourHeight,
                          left: 0,
                          right: 8,
                          child: Text(
                            '${h.toString().padLeft(2, '0')}:00',
                            textAlign: TextAlign.right,
                            style: AppTheme.tabularTime.copyWith(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // 5-day columns
                for (var day = 0; day < 5; day++)
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        border: Border(
                          left: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Stack(
                        children: [
                          for (var h = _startHour; h < _endHour; h++)
                            Positioned(
                              top: (h - _startHour) * _hourHeight,
                              left: 0,
                              right: 0,
                              child: const Divider(height: 1, thickness: 1),
                            ),
                          for (final ev in events.where((e) {
                            final colDate = weekStart.add(Duration(days: day));
                            return e.start.year == colDate.year &&
                                e.start.month == colDate.month &&
                                e.start.day == colDate.day;
                          }))
                            Positioned(
                              top: ((ev.start.hour - _startHour) * 60 +
                                      ev.start.minute) *
                                  (_hourHeight / 60),
                              left: 4,
                              right: 4,
                              height: ev.end
                                      .difference(ev.start)
                                      .inMinutes
                                      .toDouble() *
                                  (_hourHeight / 60),
                              child: _ClassCard(
                                event: ev,
                                isPl: isPl,
                                compact: true,
                                onTap: () => onTapEvent(ev),
                              ),
                            ),
                          if (showNowLine && now.weekday - 1 == day)
                            Positioned(
                              top: nowMinutes * (_hourHeight / 60),
                              left: 0,
                              right: 0,
                              child: Container(
                                height: 2,
                                color: AppColors.danger,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard({
    required this.event,
    required this.isPl,
    required this.onTap,
    this.compact = false,
  });

  final ScheduleEvent event;
  final bool isPl;
  final VoidCallback onTap;
  final bool compact;

  String _fmt(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final pillColor = classTypeColor(event.type);
    final isCancelled = event.changeStatus == ClassChangeStatus.cancelled;
    final isRoomChanged = event.changeStatus == ClassChangeStatus.roomChanged;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: EdgeInsets.all(compact ? 8 : 14),
        decoration: BoxDecoration(
          color: AppColors.cardRaised,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isCancelled
                ? AppColors.danger
                : isRoomChanged
                    ? AppColors.warning
                    : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  '${_fmt(event.start)} – ${_fmt(event.end)}',
                  style: AppTheme.tabularTime.copyWith(
                    fontSize: compact ? 11 : 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: pillColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    classTypeLabel(event.type, isPl: isPl),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: pillColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              event.title,
              maxLines: compact ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: compact ? 12 : 15,
                decoration: isCancelled ? TextDecoration.lineThrough : null,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${event.room} • ${event.building}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 11 : 12,
                color: AppColors.textSecondary,
              ),
            ),
            if (isRoomChanged || isCancelled) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: (isCancelled ? AppColors.danger : AppColors.warning)
                      .withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isCancelled
                      ? (isPl ? 'Odwołane' : 'Cancelled')
                      : (isPl ? 'Zmiana sali' : 'Room changed'),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isCancelled ? AppColors.danger : AppColors.warning,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EventInspector extends StatefulWidget {
  const _EventInspector({
    required this.appState,
    required this.event,
    required this.canEdit,
    required this.onUpdated,
    this.onClose,
  });

  final AppState appState;
  final ScheduleEvent event;
  final bool canEdit;
  final ValueChanged<ScheduleEvent> onUpdated;
  final VoidCallback? onClose;

  @override
  State<_EventInspector> createState() => _EventInspectorState();
}

class _EventInspectorState extends State<_EventInspector> {
  bool _sendPush = true;

  @override
  Widget build(BuildContext context) {
    final s = widget.appState.strings;
    final ev = widget.event;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                ev.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            if (widget.onClose != null)
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: widget.onClose,
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${ev.room} • ${ev.building}',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        if (ev.instructor.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            ev.instructor,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
        if (ev.notes.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            s.notes,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(ev.notes, style: const TextStyle(color: AppColors.textSecondary)),
        ],
        if (ev.auditLog.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            s.auditLog,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 6),
          for (final entry in ev.auditLog)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '• ${entry.summary} (${entry.author})',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
        ],
        if (widget.canEdit) ...[
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(s.sendPushToggle, style: const TextStyle(fontSize: 13)),
            value: _sendPush,
            onChanged: (v) => setState(() => _sendPush = v),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () async {
                  final titleCtrl = TextEditingController(text: ev.title);
                  final roomCtrl = TextEditingController(text: ev.room);
                  final buildingCtrl = TextEditingController(text: ev.building);
                  final instructorCtrl =
                      TextEditingController(text: ev.instructor);
                  final subgroupCtrl = TextEditingController(text: ev.subgroup);
                  final notesCtrl = TextEditingController(text: ev.notes);
                  var selectedType = ev.type;
                  var selectedStatus = ev.changeStatus;

                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => StatefulBuilder(
                      builder: (ctx, setDialogState) => AlertDialog(
                        title: const Text('Edytuj zajęcia'),
                        content: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextField(
                                controller: titleCtrl,
                                autofocus: true,
                                decoration:
                                    const InputDecoration(labelText: 'Tytuł'),
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<ClassType>(
                                initialValue: selectedType,
                                decoration:
                                    const InputDecoration(labelText: 'Typ'),
                                items: ClassType.values
                                    .map(
                                      (t) => DropdownMenuItem(
                                        value: t,
                                        child: Text(t.name),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setDialogState(() => selectedType = v);
                                  }
                                },
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<ClassChangeStatus>(
                                initialValue: selectedStatus,
                                decoration:
                                    const InputDecoration(labelText: 'Status'),
                                items: ClassChangeStatus.values
                                    .map(
                                      (st) => DropdownMenuItem(
                                        value: st,
                                        child: Text(st.name),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setDialogState(() => selectedStatus = v);
                                  }
                                },
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: roomCtrl,
                                decoration:
                                    const InputDecoration(labelText: 'Sala'),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: buildingCtrl,
                                decoration:
                                    const InputDecoration(labelText: 'Budynek'),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: instructorCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Prowadzący',
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: subgroupCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Podgrupa',
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: notesCtrl,
                                decoration:
                                    const InputDecoration(labelText: 'Notatki'),
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: Text(
                              MaterialLocalizations.of(ctx).cancelButtonLabel,
                            ),
                          ),
                          FilledButton(
                            onPressed: () {
                              if (titleCtrl.text.trim().isNotEmpty) {
                                Navigator.of(ctx).pop(true);
                              }
                            },
                            child: Text(
                              MaterialLocalizations.of(ctx).okButtonLabel,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );

                  final title = titleCtrl.text.trim();
                  final room = roomCtrl.text.trim();
                  final building = buildingCtrl.text.trim();
                  final instructor = instructorCtrl.text.trim();
                  final subgroup = subgroupCtrl.text.trim();
                  final notes = notesCtrl.text.trim();
                  titleCtrl.dispose();
                  roomCtrl.dispose();
                  buildingCtrl.dispose();
                  instructorCtrl.dispose();
                  subgroupCtrl.dispose();
                  notesCtrl.dispose();
                  if (confirmed != true || title.isEmpty) return;

                  final updated = ev.copyWith(
                    title: title,
                    type: selectedType,
                    changeStatus: selectedStatus,
                    room: room,
                    building: building,
                    instructor: instructor,
                    subgroup: subgroup.isEmpty ? 'Wszystkie' : subgroup,
                    notes: notes,
                  );
                  await widget.appState.repository.updateEvent(
                    updated,
                    sendNotification: _sendPush,
                  );
                  widget.onUpdated(updated);
                },
                child: const Text('Edytuj'),
              ),
              OutlinedButton(
                onPressed: () async {
                  final controller = TextEditingController(text: ev.room);
                  final newRoom = await showDialog<String>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(s.changeRoom),
                      content: TextField(
                        controller: controller,
                        autofocus: true,
                        decoration: const InputDecoration(
                          labelText: 'Sala',
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
                        ),
                        FilledButton(
                          onPressed: () {
                            final trimmed = controller.text.trim();
                            if (trimmed.isNotEmpty) {
                              Navigator.of(ctx).pop(trimmed);
                            }
                          },
                          child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
                        ),
                      ],
                    ),
                  );
                  controller.dispose();
                  if (newRoom == null || newRoom.isEmpty) return;
                  final updated = ev.copyWith(
                    room: newRoom,
                    changeStatus: ClassChangeStatus.roomChanged,
                  );
                  await widget.appState.repository.updateEvent(
                    updated,
                    sendNotification: _sendPush,
                  );
                  widget.onUpdated(updated);
                },
                child: Text(s.changeRoom),
              ),
              OutlinedButton(
                onPressed: () async {
                  final titleCtrl = TextEditingController(text: ev.title);
                  final roomCtrl = TextEditingController(text: ev.room);
                  final buildingCtrl = TextEditingController(text: ev.building);
                  final instructorCtrl =
                      TextEditingController(text: ev.instructor);
                  final subgroupCtrl = TextEditingController(text: ev.subgroup);
                  final notesCtrl = TextEditingController(text: ev.notes);
                  var selectedType = ev.type;
                  var selectedStatus = ev.changeStatus;

                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => StatefulBuilder(
                      builder: (ctx, setDialogState) => AlertDialog(
                        title: const Text('Edytuj zajęcia'),
                        content: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextField(
                                controller: titleCtrl,
                                autofocus: true,
                                decoration:
                                    const InputDecoration(labelText: 'Tytuł'),
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<ClassType>(
                                initialValue: selectedType,
                                decoration:
                                    const InputDecoration(labelText: 'Typ'),
                                items: ClassType.values
                                    .map(
                                      (t) => DropdownMenuItem(
                                        value: t,
                                        child: Text(t.name),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setDialogState(() => selectedType = v);
                                  }
                                },
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<ClassChangeStatus>(
                                initialValue: selectedStatus,
                                decoration:
                                    const InputDecoration(labelText: 'Status'),
                                items: ClassChangeStatus.values
                                    .map(
                                      (st) => DropdownMenuItem(
                                        value: st,
                                        child: Text(st.name),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setDialogState(() => selectedStatus = v);
                                  }
                                },
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: roomCtrl,
                                decoration:
                                    const InputDecoration(labelText: 'Sala'),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: buildingCtrl,
                                decoration:
                                    const InputDecoration(labelText: 'Budynek'),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: instructorCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Prowadzący',
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: subgroupCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Podgrupa',
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: notesCtrl,
                                decoration:
                                    const InputDecoration(labelText: 'Notatki'),
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: Text(
                              MaterialLocalizations.of(ctx).cancelButtonLabel,
                            ),
                          ),
                          FilledButton(
                            onPressed: () {
                              if (titleCtrl.text.trim().isNotEmpty) {
                                Navigator.of(ctx).pop(true);
                              }
                            },
                            child: Text(
                              MaterialLocalizations.of(ctx).okButtonLabel,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );

                  final title = titleCtrl.text.trim();
                  final room = roomCtrl.text.trim();
                  final building = buildingCtrl.text.trim();
                  final instructor = instructorCtrl.text.trim();
                  final subgroup = subgroupCtrl.text.trim();
                  final notes = notesCtrl.text.trim();
                  titleCtrl.dispose();
                  roomCtrl.dispose();
                  buildingCtrl.dispose();
                  instructorCtrl.dispose();
                  subgroupCtrl.dispose();
                  notesCtrl.dispose();
                  if (confirmed != true || title.isEmpty) return;

                  final updated = ev.copyWith(
                    title: title,
                    type: selectedType,
                    changeStatus: selectedStatus,
                    room: room,
                    building: building,
                    instructor: instructor,
                    subgroup: subgroup.isEmpty ? 'Wszystkie' : subgroup,
                    notes: notes,
                  );
                  await widget.appState.repository.updateEvent(
                    updated,
                    sendNotification: _sendPush,
                  );
                  widget.onUpdated(updated);
                },
                child: const Text('Edytuj'),
              ),
              OutlinedButton(
                onPressed: () async {
                  final updated = ev.copyWith(
                    changeStatus: ClassChangeStatus.cancelled,
                  );
                  await widget.appState.repository.updateEvent(
                    updated,
                    sendNotification: _sendPush,
                  );
                  widget.onUpdated(updated);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger),
                ),
                child: Text(s.cancelClass),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _showCreateScheduleDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dodaj plan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Nazwa planu'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Opis / uczelnia'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
          ),
        ],
      ),
    );
    final name = nameCtrl.text.trim();
    final desc = descCtrl.text.trim();
    nameCtrl.dispose();
    descCtrl.dispose();
    if (confirmed != true || name.isEmpty) return;
    final created = await widget.appState.repository.createSchedule(name, desc);
    widget.appState.setActiveGroup(created.id);
    await _loadData();
  }

  Future<void> _confirmLeaveSchedule(
    BuildContext context,
    String groupId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Opuść plan'),
        content: const Text('Czy na pewno chcesz opuścić wybrany plan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.appState.repository.leaveSchedule(groupId);
    widget.appState.setActiveGroup('__all__');
    await _loadData();
  }

  Future<void> _showCreateEventDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final roomCtrl = TextEditingController();
    final buildingCtrl = TextEditingController();
    final instructorCtrl = TextEditingController();
    final subgroupCtrl = TextEditingController(text: 'Wszystkie');
    final notesCtrl = TextEditingController();
    var selectedType = ClassType.lecture;
    final targetGroupId = widget.appState.activeGroupId == '__all__'
        ? (_groups.isNotEmpty ? _groups.first.id : '')
        : widget.appState.activeGroupId;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Dodaj zajęcia'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Tytuł'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<ClassType>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(labelText: 'Typ'),
                  items: ClassType.values
                      .map((t) => DropdownMenuItem(value: t, child: Text(t.name)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedType = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: roomCtrl,
                  decoration: const InputDecoration(labelText: 'Sala'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: buildingCtrl,
                  decoration: const InputDecoration(labelText: 'Budynek'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: instructorCtrl,
                  decoration: const InputDecoration(labelText: 'Prowadzący'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: subgroupCtrl,
                  decoration: const InputDecoration(labelText: 'Podgrupa'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'Notatki'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isNotEmpty) {
                  Navigator.of(ctx).pop(true);
                }
              },
              child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
            ),
          ],
        ),
      ),
    );

    final title = titleCtrl.text.trim();
    final room = roomCtrl.text.trim();
    final building = buildingCtrl.text.trim();
    final instructor = instructorCtrl.text.trim();
    final subgroup = subgroupCtrl.text.trim();
    final notes = notesCtrl.text.trim();
    titleCtrl.dispose();
    roomCtrl.dispose();
    buildingCtrl.dispose();
    instructorCtrl.dispose();
    subgroupCtrl.dispose();
    notesCtrl.dispose();
    if (confirmed != true || title.isEmpty || targetGroupId.isEmpty) return;

    final start = _weekStart.add(Duration(days: _selectedDayIndex, hours: 8));
    final created = ScheduleEvent(
      id: 'ev-${DateTime.now().millisecondsSinceEpoch}',
      groupId: targetGroupId,
      title: title,
      type: selectedType,
      subgroup: subgroup.isEmpty ? 'Wszystkie' : subgroup,
      start: start,
      end: start.add(const Duration(minutes: 90)),
      room: room,
      building: building,
      instructor: instructor,
      notes: notes,
    );
    await widget.appState.repository.createEvent(
      created,
      sendNotification: widget.appState.pushEnabled,
    );
    await _loadData();
  }
}
