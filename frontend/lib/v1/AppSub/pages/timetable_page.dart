import 'package:flutter/material.dart';

import 'package:chronon/v1/AppSub/data/app_state.dart';
import 'package:chronon/v1/AppSub/data/recurrence.dart';
import 'package:chronon/v1/AppSub/data/schedule_cache.dart';
import 'package:chronon/v1/AppSub/data/schedule_models.dart';
import 'package:chronon/v1/AppSub/theme/app_theme.dart';

/// Group name shown under the logo in the sidebar.
final ValueNotifier<String> activeGroupName = ValueNotifier('');

BoxDecoration _box([Color color = AppColors.canvas]) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.border),
    );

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
    for (final e in _filteredEvents) {
      if (e.id == _selectedEventId) return e;
    }
    return null;
  }
  List<ScheduleGroup> _groups = [];
  List<ScheduleEvent> _events = [];
  Set<String> _visibleGroupIds = {};
  bool _loading = true;
  int _loadGeneration = 0;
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

  /// Shows the saved week at once, then refreshes it in the background. The
  /// grid stays on screen; only the events change.
  Future<void> _loadData() async {
    _loadedGroupId = widget.appState.activeGroupId;
    final week = _weekStart;
    final generation = ++_loadGeneration;
    bool stale() => !mounted || generation != _loadGeneration;

    setState(() => _loading = true);
    try {
      final cached = await ScheduleCache.read(week);
      if (stale()) return;
      if (cached != null) _show(cached);

      final fresh = await _fetchWeek(week);
      if (stale()) return;
      _show(fresh);
      await ScheduleCache.write(week, fresh.groups, fresh.events);
      if (stale()) return;
      setState(() => _loading = false);

      // Have the neighbouring weeks ready before they are asked for.
      for (final offset in const [7, -7]) {
        final other = DateTime(week.year, week.month, week.day + offset);
        if (await ScheduleCache.read(other) != null) continue;
        final data = await _fetchWeek(other);
        if (stale()) return;
        await ScheduleCache.write(other, data.groups, data.events);
      }
    } catch (_) {
      if (!stale()) setState(() => _loading = false);
    }
  }

  Future<CachedWeek> _fetchWeek(DateTime week) async {
    final repository = widget.appState.repository;
    final groups = await repository.fetchGroups();
    final events = await Future.wait(
      groups.map((g) => repository.fetchEvents(g.id, week)),
    );
    return CachedWeek(groups, [
      for (final e in events.expand((e) => e))
        if (e.repeatPattern.isEmpty)
          e
        else
          for (final date
              in Recurrence.datesInWeek(e.repeatPattern, e.start, week))
            e.copyWith(
              start: DateTime(date.year, date.month, date.day, e.start.hour,
                  e.start.minute),
              end: DateTime(date.year, date.month, date.day, e.start.hour,
                      e.start.minute)
                  .add(e.end.difference(e.start)),
            ),
    ]);
  }

  void _show(CachedWeek data) {
    setState(() {
      final validIds = data.groups.map((g) => g.id).toSet();
      final knownIds = _groups.map((g) => g.id).toSet();
      _visibleGroupIds = {
        ..._visibleGroupIds.intersection(validIds),
        ...validIds.difference(knownIds),
      };
      _groups = data.groups;
      _events = List.of(data.events);
    });
  }

  /// Saved weeks are outdated after a change.
  Future<void> _saveAfterChange() async {
    final week = _weekStart;
    final events = List.of(_events);
    // Stop a running refresh from writing the old data back.
    _loadGeneration++;
    if (_loading) setState(() => _loading = false);
    await ScheduleCache.clear();
    await ScheduleCache.write(week, _groups, events);
  }

  bool get _canEdit =>
      widget.appState.role == UserRole.moderator ||
      widget.appState.role == UserRole.admin;

  List<ScheduleEvent> get _filteredEvents {
    final sub = widget.appState.selectedSubgroup;
    return _events.where((e) {
      if (!_visibleGroupIds.contains(e.groupId)) return false;
      if (sub != 'Wszystkie' && sub != 'All' && e.subgroup != sub) return false;
      return true;
    }).toList();
  }

  void _removeEvent(String id) {
    if (!mounted) return;
    setState(() => _events.removeWhere((e) => e.id == id));
    _saveAfterChange();
  }

  void _shiftWeek(int days) {
    setState(() {
      _selectedEventId = null;
      _weekStart = DateTime(
          _weekStart.year, _weekStart.month, _weekStart.day + days);
    });
    _loadData();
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
    final startMonth = _weekStart.month == end.month
        ? ''
        : ' ${monthsPl[_weekStart.month - 1]}';
    return '${_weekStart.day}$startMonth – ${end.day} $m ${end.year}';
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
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Zamknij',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                _EventInspector(
            appState: widget.appState,
            event: event,
            canEdit: _canEdit,
            onDeleted: (id) {
              _removeEvent(id);
              Navigator.of(context).pop();
            },
            onUpdated: (updated) {
              setState(() {
                final idx = _events.indexWhere((e) => e.id == updated.id);
                if (idx != -1) _events[idx] = updated;
              });
              _saveAfterChange();
              Navigator.of(context).pop();
            },
          ),
              ],
            ),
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


    final shown =
        _groups.where((g) => _visibleGroupIds.contains(g.id)).toList();
    final groupName = shown.length == 1
        ? shown.first.name
        : 'Widoczne: ${shown.length}';
    if (activeGroupName.value != groupName) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => activeGroupName.value = groupName,
      );
    }

    return Scaffold(
      floatingActionButton: isPhone && _canEdit && _groups.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _showCreateEventDialog(context),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Dodaj wydarzenie'),
            )
          : null,
      body: Column(
        children: [
          // Top bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(32, 22, 32, 18),
            decoration: const BoxDecoration(
              color: AppColors.canvas,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Wrap(
              spacing: 24,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (_groups.isNotEmpty)
                  SizedBox(
                    width: isPhone ? double.infinity : 370,
                    height: 46,
                    child: OutlinedButton(
                      onPressed: () => _showVisibleCalendarsDialog(context),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Widoczne kalendarze '
                              '(${_visibleGroupIds.length}/${_groups.length})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(Icons.keyboard_arrow_down_rounded),
                        ],
                      ),
                    ),
                  ),
                Container(
                  height: 46,
                  decoration: _box(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left_rounded),
                        onPressed: () => _shiftWeek(-7),
                      ),
                      Text(
                        _formatWeekRange(),
                        style: AppTheme.tabularTime.copyWith(fontSize: 14),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right_rounded),
                        onPressed: () => _shiftWeek(7),
                      ),
                    ],
                  ),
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
                  child: Text(s.today),
                ),
                PopupMenuButton<VoidCallback>(
                  tooltip: 'Kalendarze',
                  icon: const Icon(Icons.more_horiz_rounded),
                  onSelected: (action) => action(),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: () => _showAddCalendarChoiceDialog(context),
                      child: const Text('Dodaj kalendarz'),
                    ),
                    if (_canEdit && _groups.isNotEmpty)
                      PopupMenuItem(
                        value: () => _showInviteCodeDialog(context),
                        child: const Text('Kod zaproszenia'),
                      ),
                    if (widget.appState.activeGroupId != '__all__' &&
                        _groups.isNotEmpty)
                      PopupMenuItem(
                        value: () async {
                          final group = await _pickGroup('Który plan opuścić?');
                          if (group != null && context.mounted) {
                            await _confirmLeaveSchedule(context, group.id);
                          }
                        },
                        child: const Text('Opuść kalendarz'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 20, 32, 20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            SegmentedButton<bool>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment(
                                    value: false, label: Text(s.dayView)),
                                ButtonSegment(
                                    value: true, label: Text(s.weekView)),
                              ],
                              selected: {isWeekView},
                              onSelectionChanged: (set) {
                                setState(() => _forceWeekView = set.first);
                              },
                            ),
                            const SizedBox(width: 20),
                            for (final sub in {
                              for (final g in _groups)
                                if (_visibleGroupIds.contains(g.id))
                                  ...g.subgroups,
                            }) ...[
                              ChoiceChip(
                                label: Text(sub),
                                selected:
                                    widget.appState.selectedSubgroup == sub,
                                onSelected: (_) {
                                  widget.appState.setSelectedSubgroup(sub);
                                  setState(() {});
                                },
                              ),
                              const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (!isPhone && _canEdit && _groups.isNotEmpty)
                      FilledButton.icon(
                        onPressed: () => _showCreateEventDialog(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Dodaj zajęcia'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            height: 2,
            child: _loading ? const LinearProgressIndicator() : null,
          ),
          // Calendar, with the details sliding in over its right side
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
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
                          emptyLabel: _loading ? '' : s.noClassesToday,
                          onSelectDay: (i) =>
                              setState(() => _selectedDayIndex = i),
                          onTapEvent: (e) =>
                              _openInspector(context, e, isPhone),
                        ),
                ),
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: 0,
                  width: 340,
                  child: ClipRect(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, animation) => SlideTransition(
                        position: Tween(
                          begin: const Offset(1, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                      child: isPhone || _selectedEvent == null
                          ? const SizedBox.shrink()
                          : _detailsPanel(_selectedEvent!),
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

  Widget _detailsPanel(ScheduleEvent event) {
    return Material(
      key: const ValueKey('details-panel'),
      color: AppColors.canvasAlt,
      elevation: 16,
      shape: const Border(left: BorderSide(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Szczegóły zajęć',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: 'Zamknij',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => setState(() => _selectedEventId = null),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _EventInspector(
                key: ValueKey(event.id),
                appState: widget.appState,
                event: event,
                canEdit: _canEdit,
                onDeleted: _removeEvent,
                onUpdated: (updated) {
                  setState(() {
                    final idx = _events.indexWhere((e) => e.id == updated.id);
                    if (idx != -1) _events[idx] = updated;
                    _selectedEventId = updated.id;
                  });
                  _saveAfterChange();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showInviteCodeDialog(BuildContext context) async {
    final activeGroup = await _pickGroup('Kod dla którego planu?');
    if (activeGroup == null) return;
    try {
      final code =
          await widget.appState.repository.generateInviteCode(activeGroup.id);
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Kod zaproszenia — ${activeGroup.name}'),
          content: SelectableText(
            code,
            style: AppTheme.tabularTime.copyWith(fontSize: 20),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nie udało się wygenerować kodu: $e')),
      );
    }
  }

  Future<void> _showAddCalendarChoiceDialog(BuildContext context) async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dodaj kalendarz'),
        content: const Text(
          'Czy chcesz utworzyć nowy kalendarz, czy dołączyć za pomocą kodu zaproszenia?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(ctx).pop('invite'),
            icon: const Icon(Icons.vpn_key_rounded, size: 18),
            label: const Text('Kod zaproszenia'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(ctx).pop('create'),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('UtwAlrz kalendarz'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (choice == 'create') {
      await _showCreateScheduleDialog(context);
    } else if (choice == 'invite') {
      await _showJoinByInviteCodeDialog(context);
    }
  }

  Future<void> _showJoinByInviteCodeDialog(BuildContext context) async {
    final codeCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dołącz kodem zaproszenia'),
        content: TextField(
          controller: codeCtrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Kod zaproszenia',
            hintText: 'np. INF-2026',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () {
              if (codeCtrl.text.trim().isNotEmpty) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: const Text('Dołącz'),
          ),
        ],
      ),
    );
    final code = codeCtrl.text.trim();
    codeCtrl.dispose();
    if (confirmed != true || code.isEmpty || !context.mounted) return;
    try {
      final joined = await widget.appState.repository.joinSchedule(code);
      if (!mounted) return;
      _visibleGroupIds.add(joined.id);
      widget.appState.setActiveGroup(joined.id);
      await ScheduleCache.clear();
      await _loadData();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nie udało się dołączyć: $e')),
      );
    }
  }

  /// The only visible calendar, or the one chosen from a list.
  Future<ScheduleGroup?> _pickGroup(String title) async {
    final visible =
        _groups.where((g) => _visibleGroupIds.contains(g.id)).toList();
    if (visible.length == 1) return visible.first;
    return showDialog<ScheduleGroup>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(title),
        children: [
          for (final g in visible.isEmpty ? _groups : visible)
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(g),
              child: Text(g.name),
            ),
        ],
      ),
    );
  }

  Future<void> _showVisibleCalendarsDialog(BuildContext context) async {
    final tempSelected = Set<String>.from(_visibleGroupIds);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Widoczne kalendarze'),
          content: SizedBox(
            width: 340,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final g in _groups)
                    CheckboxListTile(
                      value: tempSelected.contains(g.id),
                      title: Text(g.name),
                      subtitle:
                          g.university.isNotEmpty ? Text(g.university) : null,
                      onChanged: (checked) {
                        setDialogState(() {
                          if (checked == true) {
                            tempSelected.add(g.id);
                          } else {
                            tempSelected.remove(g.id);
                          }
                        });
                      },
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => setDialogState(() {
                if (tempSelected.length == _groups.length) {
                  tempSelected.clear();
                } else {
                  tempSelected
                    ..clear()
                    ..addAll(_groups.map((g) => g.id));
                }
              }),
              child: Text(
                tempSelected.length == _groups.length
                    ? 'Odznacz wszystkie'
                    : 'Zaznacz wszystkie',
              ),
            ),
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
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => _visibleGroupIds = tempSelected);
      widget.appState.setSelectedSubgroup('Wszystkie');
      // Keep the "active" calendar among the visible ones.
      if (tempSelected.isNotEmpty &&
          !tempSelected.contains(widget.appState.activeGroupId)) {
        widget.appState.setActiveGroup(tempSelected.first);
      }
    }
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
    await ScheduleCache.clear();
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
    await ScheduleCache.clear();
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
    var selectedDate = _weekStart.add(Duration(days: _selectedDayIndex));
    var startTime = const TimeOfDay(hour: 8, minute: 0);
    var endTime = const TimeOfDay(hour: 9, minute: 30);
    var recurrence = 'none';
    var targetGroupId =
        _groups.any((g) => g.id == widget.appState.activeGroupId)
            ? widget.appState.activeGroupId
            : (_groups.isNotEmpty ? _groups.first.id : '');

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
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (picked != null) {
                            setDialogState(() => selectedDate = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_today_rounded, size: 16),
                        label: Text(
                          '${selectedDate.day.toString().padLeft(2, '0')}.${selectedDate.month.toString().padLeft(2, '0')}.${selectedDate.year}',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: startTime,
                          );
                          if (picked != null) {
                            setDialogState(() => startTime = picked);
                          }
                        },
                        icon: const Icon(Icons.access_time_rounded, size: 16),
                        label: Text('Od: ${startTime.format(ctx)}'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: endTime,
                          );
                          if (picked != null) {
                            setDialogState(() => endTime = picked);
                          }
                        },
                        icon: const Icon(Icons.access_time_rounded, size: 16),
                        label: Text('Do: ${endTime.format(ctx)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: recurrence,
                  decoration: const InputDecoration(labelText: 'Powtarzanie'),
                  items: const [
                    DropdownMenuItem(value: 'none', child: Text('Jednorazowo')),
                    DropdownMenuItem(value: 'weekly', child: Text('Co tydzień')),
                    DropdownMenuItem(
                        value: 'biweekly', child: Text('Co 2 tygodnie')),
                    DropdownMenuItem(value: 'monthly', child: Text('Co miesiąc')),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => recurrence = v);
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
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: targetGroupId.isEmpty ? null : targetGroupId,
                  isExpanded: true,
                  decoration:
                      const InputDecoration(labelText: 'Dodaj do planu'),
                  items: [
                    for (final g in _groups)
                      DropdownMenuItem(
                        value: g.id,
                        child: Text(g.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => targetGroupId = v);
                  },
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

    final start = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      startTime.hour,
      startTime.minute,
    );
    var end = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      endTime.hour,
      endTime.minute,
    );
    if (!end.isAfter(start)) {
      end = start.add(const Duration(minutes: 90));
    }
    final created = ScheduleEvent(
      id: 'ev-${DateTime.now().millisecondsSinceEpoch}',
      groupId: targetGroupId,
      title: title,
      type: selectedType,
      subgroup: subgroup.isEmpty ? 'Wszystkie' : subgroup,
      start: start,
      end: end,
      room: room,
      building: building,
      instructor: instructor,
      notes: notes,
      repeatPattern: recurrence == 'none' ? '' : recurrence,
    );
    await widget.appState.repository.createEvent(
      created,
      sendNotification: widget.appState.pushEnabled,
    );
    // Make sure the new class is visible if that calendar was hidden.
    _visibleGroupIds.add(targetGroupId);
    await ScheduleCache.clear();
    await _loadData();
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
}

class _WeekTimeGrid extends StatefulWidget {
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

  @override
  State<_WeekTimeGrid> createState() => _WeekTimeGridState();
}

class _WeekTimeGridState extends State<_WeekTimeGrid> {
  static const double _hourHeight = 96;
  static const double _axisWidth = 80;

  Widget _cell(Widget child) => Expanded(
        child: Container(
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: AppColors.border)),
          ),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) {
    const namesPl = [
      'Poniedziałek', 'Wtorek', 'Środa', 'Czwartek', 'Piątek', 'Sobota',
      'Niedziela',
    ];
    const namesEn = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
      'Sunday',
    ];
    final names = widget.isPl ? namesPl : namesEn;

    final start = widget.weekStart;
    DateTime date(int i) => DateTime(start.year, start.month, start.day + i);
    List<ScheduleEvent> on(int i) => widget.events
        .where((e) => DateUtils.isSameDay(e.start, date(i)))
        .toList();

    final days = [for (var i = 0; i < 7; i++) i];
    // 08:00-18:00, widened if a class falls outside.
    var first = 8;
    var last = 18;
    for (final e in widget.events) {
      if (e.start.hour < first) first = e.start.hour;
      if (e.end.hour + 1 > last) last = e.end.hour + 1;
    }
    if (last > 24) last = 24;

    return Container(
      margin: const EdgeInsets.fromLTRB(32, 16, 32, 0),
      clipBehavior: Clip.antiAlias,
      decoration: _box(),
      child: Column(
        children: [
          Container(
            height: 80,
            decoration: const BoxDecoration(
              color: AppColors.canvasAlt,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(width: _axisWidth),
                for (final i in days)
                  _cell(
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          names[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${date(i).day}.${date(i).month.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: SizedBox(
                height: (last - first) * _hourHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: _axisWidth,
                      child: Stack(
                        children: [
                          for (var h = first; h < last; h += 2)
                            Positioned(
                              top: (h - first) * _hourHeight,
                              left: 0,
                              right: 16,
                              child: Text(
                                '${h.toString().padLeft(2, '0')}:00',
                                textAlign: TextAlign.right,
                                style: AppTheme.tabularTime.copyWith(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    for (final i in days)
                      _cell(
                        Stack(
                          children: [
                            for (var h = first + 1; h < last; h++)
                              Positioned(
                                top: (h - first) * _hourHeight,
                                left: 0,
                                right: 0,
                                child: const Divider(height: 1),
                              ),
                            for (final ev in on(i))
                              Positioned(
                                top: (ev.start.hour - first +
                                        ev.start.minute / 60) *
                                    _hourHeight,
                                left: 4,
                                right: 4,
                                height: ev.end.difference(ev.start).inMinutes /
                                    60 *
                                    _hourHeight,
                                child: _ClassCard(
                                  event: ev,
                                  isPl: widget.isPl,
                                  compact: true,
                                  onTap: () => widget.onTapEvent(ev),
                                ),
                              ),
                          ],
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
          border: Border.all(color: AppColors.border),
        ),
        // Clips instead of overflowing on very short classes.
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${_fmt(event.start)}–${_fmt(event.end)}',
              overflow: TextOverflow.ellipsis,
              style: AppTheme.tabularTime.copyWith(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              event.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: compact ? 14 : 15,
                decoration: isCancelled ? TextDecoration.lineThrough : null,
              ),
            ),
            const SizedBox(height: 4),
            Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: pillColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      switch (event.type) {
                        ClassType.lecture => isPl ? 'Wykład' : 'Lecture',
                        ClassType.lab => [
                            isPl ? 'Laboratorium' : 'Lab',
                            if (event.subgroup.startsWith('Lab')) event.subgroup,
                          ].join(' — '),
                        ClassType.exercise => isPl ? 'Ćwiczenia' : 'Exercises',
                        ClassType.project => isPl ? 'Projekt' : 'Project',
                      },
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: pillColor,
                      ),
                    ),
                  ),
            const SizedBox(height: 2),
            Text(
              [event.room, event.building]
                  .where((v) => v.isNotEmpty)
                  .join(', '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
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
                      ? (isPl ? 'ODWOŁANE' : 'CANCELLED')
                      : (isPl ? 'ZMIANA SALI' : 'ROOM CHANGED'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isCancelled ? AppColors.danger : AppColors.warning,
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

class _EventInspector extends StatefulWidget {
  const _EventInspector({
    super.key,
    required this.appState,
    required this.event,
    required this.canEdit,
    required this.onUpdated,
    required this.onDeleted,
  });

  final AppState appState;
  final ScheduleEvent event;
  final bool canEdit;
  final ValueChanged<ScheduleEvent> onUpdated;
  final ValueChanged<String> onDeleted;

  @override
  State<_EventInspector> createState() => _EventInspectorState();
}

class _EventInspectorState extends State<_EventInspector> {
  bool _sendPush = true;

  String _hm(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';

  Widget _info(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );

  Future<void> _delete() async {
    final ev = widget.event;
    final repository = widget.appState.repository;
    final onDeleted = widget.onDeleted;
    final messenger = ScaffoldMessenger.of(context);
    final repeats = ev.repeatPattern.isNotEmpty;
    final danger = FilledButton.styleFrom(
      backgroundColor: AppColors.danger,
      foregroundColor: Colors.white,
    );

    // null = cancelled, false = only this date, true = the whole event.
    final everything = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Usuń zajęcia'),
        content: Text(
          repeats
              ? '„${ev.title}” się powtarza. Co chcesz usunąć?'
              : '„${ev.title}” zniknie z planu. Tej operacji nie można cofnąć.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          if (repeats)
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Tylko te zajęcia'),
            ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: danger,
            child: Text(repeats ? 'Całą serię' : 'Usuń'),
          ),
        ],
      ),
    );
    if (everything == null) return;
    try {
      if (everything) {
        await repository.deleteEvent(ev);
      } else {
        final pattern = Recurrence.exclude(ev.repeatPattern, ev.start);
        if (pattern.length > Recurrence.maxLength) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text('Ta seria ma już zbyt wiele wyjątków.'),
            ),
          );
          return;
        }
        await repository.updateEvent(
          ev.copyWith(repeatPattern: pattern),
          sendNotification: false,
        );
      }
      onDeleted(ev.id);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Nie udało się usunąć zajęć: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState.strings;
    final ev = widget.event;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${ev.title} (${classTypeLabel(ev.type, isPl: s.isPl)})',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        _info(
          Icons.schedule_rounded,
          '${_hm(ev.start)} – ${_hm(ev.end)}',
        ),
        _info(Icons.meeting_room_outlined, '${ev.room}, ${ev.building}'),
        if (ev.instructor.isNotEmpty)
          _info(Icons.group_outlined, ev.instructor),
        const SizedBox(height: 16),
        const Divider(height: 1),
        for (final entry in ev.auditLog)
          _info(Icons.event_outlined, '${entry.summary}\nprzez: ${entry.author}'),
        if (ev.notes.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            s.notes,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(ev.notes, style: const TextStyle(color: AppColors.textSecondary)),
        ],
        if (widget.canEdit) ...[
          const SizedBox(height: 16),
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.sendPushToggle, style: const TextStyle(fontSize: 13)),
              value: _sendPush,
              onChanged: (v) => setState(() => _sendPush = v),
            ),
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
              TextButton.icon(
                onPressed: _delete,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.danger,
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Usuń zajęcia'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
