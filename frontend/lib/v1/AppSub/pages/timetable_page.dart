import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter/material.dart';

import 'package:chronon/v1/AppSub/data/app_state.dart';
import 'package:chronon/v1/AppSub/data/event_colors.dart';
import 'package:chronon/v1/AppSub/data/recurrence.dart';
import 'package:chronon/v1/AppSub/data/schedule_cache.dart';
import 'package:chronon/v1/AppSub/data/schedule_models.dart';
import 'package:chronon/v1/AppSub/pages/invite_codes_dialog.dart';
import 'package:chronon/v1/AppSub/pages/timetable_phone.dart';
import 'package:chronon/v1/AppSub/theme/app_theme.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';

/// Group name shown under the logo in the sidebar.
final ValueNotifier<String> activeGroupName = ValueNotifier('');

BoxDecoration _box([Color color = AppColors.canvas]) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.border),
    );

String _date(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

String _clock(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Time picker that always uses the 24-hour clock.
Future<TimeOfDay?> _pickTime(BuildContext context, TimeOfDay initial) =>
    showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );

/// Phones have all three; wider screens switch between day and week.
enum _View { agenda, day, week }

class TimetablePage extends StatefulWidget {
  const TimetablePage({super.key, required this.appState, this.onSignOut});

  final AppState appState;

  /// Shown in the phone menu, where this page replaces the app bar.
  final VoidCallback? onSignOut;

  @override
  State<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  late DateTime _weekStart;
  late int _selectedDayIndex; // 0 = Mon .. 6 = Sun
  _View? _view;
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
  bool _groupsLoaded = false;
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
      _groupsLoaded = true;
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
      if (sub != 'Wszystkie' && sub != 'All' && e.subgroup != sub &&
          e.subgroup != 'Wszystkie') {
        return false;
      }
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

  /// Next or previous day, moving to the neighbouring week when needed.
  void _shiftDay(int by) {
    final index = _selectedDayIndex + by;
    if (index >= 0 && index < 7) {
      setState(() => _selectedDayIndex = index);
      return;
    }
    setState(() => _selectedDayIndex = index < 0 ? 6 : 0);
    _shiftWeek(by * 7);
  }

  void _goToToday() {
    final now = DateTime.now();
    setState(() {
      _weekStart = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: now.weekday - 1));
      _selectedDayIndex = now.weekday - 1;
    });
    _loadData();
  }

  String _formatWeekRange() {
    final end = _weekStart.add(const Duration(days: 6));
    final monthsPl = isPolish
        ? ['sty',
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
      'gru']
        : ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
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
        showDragHandle: true,
        useSafeArea: true,
        backgroundColor: AppColors.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (_) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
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
    final isPhone = ChrononBreakpoints.isCompact(context);
    final isWeekView = (_view ?? _View.week) == _View.week;

    final shown =
        _groups.where((g) => _visibleGroupIds.contains(g.id)).toList();
    final groupName = shown.length == 1
        ? shown.first.name
        : tr('Widoczne: ${shown.length}', 'Visible: ${shown.length}');
    if (activeGroupName.value != groupName) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => activeGroupName.value = groupName,
      );
    }

    if (isPhone) return _phonePage(context);

    return Scaffold(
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
                    width: 370,
                    height: 46,
                    child: OutlinedButton(
                      onPressed: () => _showVisibleCalendarsDialog(context),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              tr('Widoczne kalendarze (${_visibleGroupIds.length}/${_groups.length})', 'Visible calendars (${_visibleGroupIds.length}/${_groups.length})'),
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
                  onPressed: _goToToday,
                  child: Text(s.today),
                ),
                _calendarButton(
                  context,
                  Icons.add_rounded,
                  tr('Dodaj kalendarz', 'Add calendar'),
                  () => _showAddCalendarChoiceDialog(context),
                ),
                if (_groups.any((g) => g.isCreator))
                  _calendarButton(
                    context,
                    Icons.vpn_key_rounded,
                    tr('Kody zaproszenia', 'Invite codes'),
                    () => _showInviteCodeDialog(context),
                  ),
                if (_groups.isNotEmpty)
                  _calendarButton(
                    context,
                    Icons.logout_rounded,
                    tr('Opuść kalendarz', 'Leave calendar'),
                    () => _leaveCalendar(context),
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
                            _viewSwitch(isWeekView),
                            const SizedBox(width: 20),
                            ..._subgroupChips(),
                          ],
                        ),
                      ),
                    ),
                    if (_canEdit && _groups.isNotEmpty)
                      FilledButton.icon(
                        onPressed: () => _showCreateEventDialog(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(tr('Dodaj zajęcia', 'Add class')),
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
                  child: _groupsLoaded && _groups.isEmpty
                      ? _noCalendars(context)
                      : isWeekView
                      ? _WeekTimeGrid(
                          weekStart: _weekStart,
                          events: _filteredEvents,
                          isPl: s.isPl,
                          isPhone: false,
                          onSwipe: (by) => _shiftWeek(by * 7),
                          onSelectDay: (i) =>
                              setState(() => _selectedDayIndex = i),
                          onTapEvent: (e) =>
                              _openInspector(context, e, false),
                        )
                      : _DayListView(
                          weekStart: _weekStart,
                          selectedDayIndex: _selectedDayIndex,
                          events: _filteredEvents,
                          isPl: s.isPl,
                          emptyLabel: _loading ? '' : s.noClassesToday,
                          onSelectDay: (i) =>
                              setState(() => _selectedDayIndex = i),
                          onSwipe: _shiftDay,
                          onTapEvent: (e) =>
                              _openInspector(context, e, false),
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
                      child: _selectedEvent == null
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

  Widget _viewSwitch(bool isWeekView) {
    final s = widget.appState.strings;
    return SegmentedButton<bool>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: false, label: Text(s.dayView)),
        ButtonSegment(value: true, label: Text(s.weekView)),
      ],
      selected: {isWeekView},
      onSelectionChanged: (set) => setState(
          () => _view = set.first ? _View.week : _View.day),
    );
  }

  Set<String> get _subgroups => {
        for (final g in _groups)
          if (_visibleGroupIds.contains(g.id)) ...g.subgroups,
      };

  List<Widget> _subgroupChips([VoidCallback? onChanged]) => [
        for (final sub in _subgroups) ...[
          ChoiceChip(
            label: Text(sub == 'Wszystkie' ? tr('Wszystkie', 'All') : sub),
            selected: widget.appState.selectedSubgroup == sub,
            onSelected: (_) {
              widget.appState.setSelectedSubgroup(sub);
              setState(() {});
              onChanged?.call();
            },
          ),
          const SizedBox(width: 8),
        ],
      ];

  Widget _phonePage(BuildContext context) {
    final view = _view ?? _View.agenda;
    void open(ScheduleEvent e) => _openInspector(context, e, true);

    return Scaffold(
      floatingActionButton: _canEdit && _groups.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => _showCreateEventDialog(context),
              tooltip: tr('Dodaj zajęcia', 'Add class'),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add_rounded, size: 28),
            )
          : null,
      body: Column(
        children: [
          _phoneTopBar(context, view),
          if (view == _View.week)
            _phoneWeekBar()
          else
            PhoneDayStrip(
              weekStart: _weekStart,
              selectedDayIndex: _selectedDayIndex,
              events: _filteredEvents,
              onSelectDay: (i) => setState(() => _selectedDayIndex = i),
              onShiftWeek: (by) => _shiftWeek(by * 7),
            ),
          SizedBox(
            height: 2,
            child: _loading ? const LinearProgressIndicator() : null,
          ),
          Expanded(
            child: _groupsLoaded && _groups.isEmpty
                ? _noCalendars(context)
                : view == _View.agenda
                    ? PhoneAgenda(
                        weekStart: _weekStart,
                        selectedDayIndex: _selectedDayIndex,
                        events: _filteredEvents,
                        loading: _loading,
                        onSwipe: _shiftDay,
                        onNextWeek: () {
                          setState(() => _selectedDayIndex = 0);
                          _shiftWeek(7);
                        },
                        onTapEvent: open,
                      )
                    : _WeekTimeGrid(
                        weekStart: _weekStart,
                        events: _filteredEvents,
                        isPl: isPolish,
                        isPhone: true,
                        onlyDay: view == _View.day ? _selectedDayIndex : null,
                        onSwipe: view == _View.day
                            ? _shiftDay
                            : (by) => _shiftWeek(by * 7),
                        onSelectDay: (i) => setState(() {
                          _selectedDayIndex = i;
                          _view = _View.day;
                        }),
                        onTapEvent: open,
                      ),
          ),
        ],
      ),
    );
  }

  /// The month (opens a date picker), today, the view and the menu.
  Widget _phoneTopBar(BuildContext context, _View view) {
    final selected = DateTime(_weekStart.year, _weekStart.month,
        _weekStart.day + _selectedDayIndex);
    final isFiltered = _visibleGroupIds.length < _groups.length ||
        !const {'Wszystkie', 'All'}.contains(widget.appState.selectedSubgroup);
    const views = [
      (_View.agenda, Icons.view_agenda_outlined, 'Agenda', 'Agenda'),
      (_View.day, Icons.calendar_view_day_outlined, 'Dzień', 'Day'),
      (_View.week, Icons.calendar_view_week_outlined, 'Tydzień', 'Week'),
    ];

    return SizedBox(
      height: 56,
      child: Row(
        children: [
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _pickDate(context, selected),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          monthTitle(selected),
                          style: const TextStyle(
                            fontSize: 22,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_drop_down_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: widget.appState.strings.today,
            icon: const Icon(Icons.today_rounded),
            onPressed: _goToToday,
          ),
          PopupMenuButton<_View>(
            tooltip: tr('Zmień widok', 'Change view'),
            iconColor: AppColors.textSecondary,
            icon: Icon(views.firstWhere((v) => v.$1 == view).$2),
            initialValue: view,
            onSelected: (v) => setState(() => _view = v),
            itemBuilder: (_) => [
              for (final (value, icon, pl, en) in views)
                PopupMenuItem(
                  value: value,
                  child: Row(
                    children: [
                      Icon(icon, size: 20, color: AppColors.textSecondary),
                      const SizedBox(width: 14),
                      Text(tr(pl, en)),
                    ],
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: tr('Kalendarze i opcje', 'Calendars and options'),
            // The dot says that some classes are filtered out.
            icon: Badge(
              isLabelVisible: isFiltered,
              smallSize: 8,
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.menu_rounded),
            ),
            onPressed: () => _showPhoneMenu(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _phoneWeekBar() {
    return Row(
      children: [
        IconButton(
          tooltip: tr('Poprzedni tydzień', 'Previous week'),
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: () => _shiftWeek(-7),
        ),
        Expanded(
          child: Text(
            _formatWeekRange(),
            textAlign: TextAlign.center,
            style: AppTheme.tabularTime.copyWith(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        IconButton(
          tooltip: tr('Następny tydzień', 'Next week'),
          icon: const Icon(Icons.chevron_right_rounded),
          onPressed: () => _shiftWeek(7),
        ),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context, DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _weekStart =
          DateTime(picked.year, picked.month, picked.day - picked.weekday + 1);
      _selectedDayIndex = picked.weekday - 1;
    });
    _loadData();
  }

  /// Everything that is not needed every day: which calendars are shown, the
  /// subgroup, managing calendars, the language and signing out.
  Future<void> _showPhoneMenu(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      // Leaves some of the page visible, so a tap there closes the menu.
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final allVisible = _visibleGroupIds.length == _groups.length;

          Widget heading(String text) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              );

          Widget action(IconData icon, String label, VoidCallback onTap) =>
              ListTile(
                visualDensity: VisualDensity.compact,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                leading: Icon(icon, color: AppColors.textSecondary),
                title: Text(label),
                onTap: () {
                  Navigator.of(ctx).pop();
                  onTap();
                },
              );

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_groups.isNotEmpty) ...[
                  Row(
                    children: [
                      Expanded(
                        child: heading(tr('Kalendarze', 'Calendars')),
                      ),
                      if (_groups.length > 1)
                        TextButton(
                          onPressed: () => setSheetState(() {
                            _setVisible(allVisible
                                ? {}
                                : {for (final g in _groups) g.id});
                          }),
                          child: Text(allVisible
                              ? tr('Odznacz wszystkie', 'Deselect all')
                              : tr('Zaznacz wszystkie', 'Select all')),
                        ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  for (final g in _groups)
                    CheckboxListTile(
                      visualDensity: VisualDensity.compact,
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 20),
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _visibleGroupIds.contains(g.id),
                      title: Text(g.name),
                      subtitle:
                          g.university.isNotEmpty ? Text(g.university) : null,
                      onChanged: (checked) => setSheetState(() {
                        _setVisible(checked == true
                            ? {..._visibleGroupIds, g.id}
                            : ({..._visibleGroupIds}..remove(g.id)));
                      }),
                    ),
                ],
                if (_subgroups.length > 1) ...[
                  heading(tr('Podgrupa', 'Subgroup')),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Wrap(
                      children: _subgroupChips(() => setSheetState(() {})),
                    ),
                  ),
                ],
                if (_groups.isNotEmpty) const Divider(height: 24),
                action(
                  Icons.add_rounded,
                  tr('Utwórz kalendarz', 'Create calendar'),
                  () => _showCreateScheduleDialog(context),
                ),
                action(
                  Icons.group_add_outlined,
                  tr('Dołącz kodem zaproszenia', 'Join with invite code'),
                  () => _showJoinByInviteCodeDialog(context),
                ),
                if (_groups.any((g) => g.isCreator))
                  action(
                    Icons.vpn_key_outlined,
                    tr('Kody zaproszenia', 'Invite codes'),
                    () => _showInviteCodeDialog(context),
                  ),
                if (_groups.isNotEmpty)
                  action(
                    Icons.event_busy_outlined,
                    tr('Opuść kalendarz', 'Leave calendar'),
                    () => _leaveCalendar(context),
                  ),
                const Divider(height: 24),
                ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
                  leading: const Icon(
                    Icons.language_rounded,
                    color: AppColors.textSecondary,
                  ),
                  title: Text(tr('Język', 'Language')),
                  trailing: const LanguageButton(),
                ),
                if (widget.onSignOut != null)
                  action(
                    Icons.logout_rounded,
                    tr('Wyloguj się', 'Sign out'),
                    widget.onSignOut!,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _setVisible(Set<String> ids) {
    setState(() => _visibleGroupIds = ids);
    widget.appState.setSelectedSubgroup('Wszystkie');
    // Keep the "active" calendar among the visible ones.
    if (ids.isNotEmpty && !ids.contains(widget.appState.activeGroupId)) {
      widget.appState.setActiveGroup(ids.first);
    }
  }

  /// Shown to new users instead of an empty grid.
  Widget _noCalendars(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.calendar_month_outlined,
              size: 40,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 16),
            Text(
              tr('Nie masz jeszcze żadnego kalendarza',
                  'You have no calendars yet'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tr('Utwórz własny albo dołącz kodem od starosty.',
                  'Create your own or join with a code from your class rep.'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => _showAddCalendarChoiceDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(tr('Dodaj kalendarz', 'Add calendar')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _leaveCalendar(BuildContext context) async {
    final group =
        await _pickGroup(tr('Który plan opuścić?', 'Leave which calendar?'));
    if (group != null && context.mounted) {
      await _confirmLeaveSchedule(context, group);
    }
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
                Expanded(
                  child: Text(
                    tr('Szczegóły zajęć', 'Class details'),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: tr('Zamknij', 'Close'),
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

  /// A labelled button on wide screens, an icon button on phones.
  Widget _calendarButton(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onPressed,
  ) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: MediaQuery.sizeOf(context).width < 900
          ? IconButton.outlined(
              tooltip: label, onPressed: onPressed, icon: Icon(icon, size: 18))
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label),
            ),
    );
  }

  Future<void> _showInviteCodeDialog(BuildContext context) async {
    final group = await _pickGroup(
      tr('Kody którego planu?', 'Codes for which calendar?'),
      from: _groups.where((g) => g.isCreator).toList(),
    );
    if (group == null || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => InviteCodesDialog(
        repository: widget.appState.repository,
        group: group,
      ),
    );
  }

  Future<void> _showAddCalendarChoiceDialog(BuildContext context) async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Dodaj kalendarz', 'Add calendar')),
        content: Text(
          tr('Czy chcesz utworzyć nowy kalendarz, czy dołączyć za pomocą kodu zaproszenia?', 'Create a new calendar or join with an invite code?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(tr('Anuluj', 'Cancel')),
          ),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(ctx).pop('invite'),
            icon: const Icon(Icons.vpn_key_rounded, size: 18),
            label: Text(tr('Kod zaproszenia', 'Invite code')),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(ctx).pop('create'),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(tr('Utwórz kalendarz', 'Create calendar')),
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
        title: Text(tr('Dołącz kodem zaproszenia', 'Join with invite code')),
        content: TextField(
          controller: codeCtrl,
          autofocus: true,
          decoration: InputDecoration(
            labelText: tr('Kod zaproszenia', 'Invite code'),
            hintText: tr('np. INF-2026', 'e.g. INF-2026'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(tr('Anuluj', 'Cancel')),
          ),
          FilledButton(
            onPressed: () {
              if (codeCtrl.text.trim().isNotEmpty) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: Text(tr('Dołącz', 'Join')),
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
        SnackBar(content: Text(tr('Nie udało się dołączyć: $e', 'Could not join: $e'))),
      );
    }
  }

  /// The only visible calendar, or the one chosen from a list.
  Future<ScheduleGroup?> _pickGroup(
    String title, {
    List<ScheduleGroup>? from,
  }) async {
    final all = from ?? _groups;
    final visible =
        all.where((g) => _visibleGroupIds.contains(g.id)).toList();
    if (visible.length == 1) return visible.first;
    return showDialog<ScheduleGroup>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(title),
        children: [
          for (final g in visible.isEmpty ? all : visible)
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
          title: Text(tr('Widoczne kalendarze', 'Visible calendars')),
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
                    ? tr('Odznacz wszystkie', 'Deselect all')
                    : tr('Zaznacz wszystkie', 'Select all'),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(tr('Anuluj', 'Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(tr('Zapisz', 'Save')),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true && mounted) _setVisible(tempSelected);
  }

  Future<void> _showCreateScheduleDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Dodaj plan', 'Add calendar')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: InputDecoration(labelText: tr('Nazwa planu', 'Calendar name')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              decoration: InputDecoration(labelText: tr('Opis / uczelnia', 'Description / university')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(tr('Anuluj', 'Cancel')),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: Text(tr('Zapisz', 'Save')),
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
    ScheduleGroup group,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Opuścić „${group.name}”?', 'Leave “${group.name}”?')),
        content: Text(
          group.isCreator
              ? tr('To Twój kalendarz. Po opuszczeniu stracisz możliwość zarządzania kodami, dopóki nie dołączysz ponownie.',
                  'You created this calendar. After leaving you can’t manage its codes unless you join again.')
              : tr('Aby wrócić, będziesz potrzebować kodu zaproszenia.',
                  'You will need an invite code to come back.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(tr('Anuluj', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: Text(tr('Opuść', 'Leave')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.appState.repository.leaveSchedule(group.id);
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text(tr('Nie udało się opuścić: $e', 'Could not leave: $e')),
      ));
      return;
    }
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
    DateTime? repeatUntil; // null = no end
    var colorId = 0;
    var targetGroupId =
        _groups.any((g) => g.id == widget.appState.activeGroupId)
            ? widget.appState.activeGroupId
            : (_groups.isNotEmpty ? _groups.first.id : '');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          insetPadding: const EdgeInsets.all(16),
          title: Text(tr('Dodaj zajęcia', 'Add class')),
          content: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  decoration: InputDecoration(labelText: tr('Tytuł', 'Title')),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<ClassType>(
                  initialValue: selectedType,
                  decoration: InputDecoration(labelText: tr('Typ', 'Type')),
                  items: ClassType.values
                      .map((t) => DropdownMenuItem(
                          value: t, child: Text(classTypeLabel(t, isPl: isPolish))))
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
                            setDialogState(() {
                              selectedDate = picked;
                              // A series can't end before it starts.
                              if (repeatUntil?.isBefore(picked) ?? false) {
                                repeatUntil = null;
                              }
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_today_rounded, size: 16),
                        label: Text(
                          _date(selectedDate),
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
                        style: const ButtonStyle(
                          padding: WidgetStatePropertyAll(
                            EdgeInsets.symmetric(horizontal: 8),
                          ),
                        ),
                        onPressed: () async {
                          final picked = await _pickTime(ctx, startTime);
                          if (picked != null) {
                            setDialogState(() => startTime = picked);
                          }
                        },
                        icon: const Icon(Icons.access_time_rounded, size: 16),
                        label: Text(tr('Od: ${_clock(startTime)}', 'From: ${_clock(startTime)}')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: const ButtonStyle(
                          padding: WidgetStatePropertyAll(
                            EdgeInsets.symmetric(horizontal: 8),
                          ),
                        ),
                        onPressed: () async {
                          final picked = await _pickTime(ctx, endTime);
                          if (picked != null) {
                            setDialogState(() => endTime = picked);
                          }
                        },
                        icon: const Icon(Icons.access_time_rounded, size: 16),
                        label: Text(tr('Do: ${_clock(endTime)}', 'To: ${_clock(endTime)}')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: recurrence,
                  decoration: InputDecoration(labelText: tr('Powtarzanie', 'Repeat')),
                  items: [
                    DropdownMenuItem(value: 'none', child: Text(tr('Jednorazowo', 'Once'))),
                    DropdownMenuItem(value: 'weekly', child: Text(tr('Co tydzień', 'Weekly'))),
                    DropdownMenuItem(
                        value: 'biweekly', child: Text(tr('Co 2 tygodnie', 'Every 2 weeks'))),
                    DropdownMenuItem(value: 'monthly', child: Text(tr('Co miesiąc', 'Monthly'))),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => recurrence = v);
                  },
                ),
                if (recurrence != 'none') ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: repeatUntil ?? selectedDate,
                              firstDate: selectedDate,
                              lastDate: DateTime(2035),
                            );
                            if (picked != null) {
                              setDialogState(() => repeatUntil = picked);
                            }
                          },
                          icon: const Icon(Icons.event_busy_rounded, size: 16),
                          label: Text(
                            repeatUntil == null
                                ? tr('Koniec: bez końca', 'Ends: never')
                                : tr('Koniec: ${_date(repeatUntil!)}',
                                    'Ends: ${_date(repeatUntil!)}'),
                          ),
                        ),
                      ),
                      if (repeatUntil != null)
                        IconButton(
                          tooltip: tr('Usuń datę końcową', 'Remove end date'),
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () =>
                              setDialogState(() => repeatUntil = null),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                TextField(
                  controller: roomCtrl,
                  decoration: InputDecoration(labelText: tr('Sala', 'Room')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: buildingCtrl,
                  decoration: InputDecoration(labelText: tr('Budynek', 'Building')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: instructorCtrl,
                  decoration: InputDecoration(labelText: tr('Prowadzący', 'Instructor')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: subgroupCtrl,
                  decoration: InputDecoration(labelText: tr('Podgrupa', 'Subgroup')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: notesCtrl,
                  decoration: InputDecoration(labelText: tr('Notatki', 'Notes')),
                ),
                const SizedBox(height: 8),
                EventColorPicker(
                  value: colorId,
                  onChanged: (v) => setDialogState(() => colorId = v),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: targetGroupId.isEmpty ? null : targetGroupId,
                  isExpanded: true,
                  decoration:
                      InputDecoration(labelText: tr('Dodaj do planu', 'Add to calendar')),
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
              child: Text(tr('Anuluj', 'Cancel')),
            ),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isNotEmpty) {
                  Navigator.of(ctx).pop(true);
                }
              },
              child: Text(tr('Zapisz', 'Save')),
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
      repeatPattern: recurrence == 'none'
          ? ''
          : repeatUntil == null
              ? recurrence
              : Recurrence.endOn(recurrence, repeatUntil!),
      colorId: colorId,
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
    required this.onSwipe,
    required this.onTapEvent,
  });

  final DateTime weekStart;
  final int selectedDayIndex;
  final List<ScheduleEvent> events;
  final bool isPl;
  final String emptyLabel;
  final ValueChanged<int> onSelectDay;

  /// 1 for the next day, -1 for the previous one.
  final ValueChanged<int> onSwipe;
  final ValueChanged<ScheduleEvent> onTapEvent;

  @override
  Widget build(BuildContext context) {
    final labels = shortDays;
    final now = DateTime.now();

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

    return SwipeArea(
      onSwipe: onSwipe,
      child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final d = weekStart.add(Duration(days: i));
              final selected = i == selectedDayIndex;
              final isToday = DateUtils.isSameDay(d, now);
              final hasClasses =
                  events.any((e) => DateUtils.isSameDay(e.start, d));
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    onTap: () => onSelectDay(i),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 60,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color:
                              selected || isToday
                                  ? AppColors.primary
                                  : AppColors.border,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            labels[i],
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.3,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            '${d.day}',
                            style: AppTheme.tabularTime.copyWith(
                              fontSize: 16,
                              height: 1.3,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          // A dot under days that have classes.
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: !hasClasses
                                  ? Colors.transparent
                                  : selected
                                      ? Colors.white
                                      : AppColors.textMuted,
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
                  padding:
                      const EdgeInsets.fromLTRB(12, 4, 12, fabClearance),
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
      ),
    );
  }
}

typedef _PlacedEvent = ({ScheduleEvent event, int lane, int lanes});

/// Puts classes that overlap next to each other instead of on top.
List<_PlacedEvent> _sideBySide(List<ScheduleEvent> events) {
  final sorted = List.of(events)..sort((a, b) => a.start.compareTo(b.start));
  final placed = <_PlacedEvent>[];
  var cluster = <(ScheduleEvent, int)>[];
  var laneEnds = <DateTime>[];

  void closeCluster() {
    for (final (event, lane) in cluster) {
      placed.add((event: event, lane: lane, lanes: laneEnds.length));
    }
    cluster = [];
    laneEnds = [];
  }

  for (final e in sorted) {
    if (laneEnds.every((end) => !end.isAfter(e.start))) closeCluster();
    var lane = laneEnds.indexWhere((end) => !end.isAfter(e.start));
    if (lane == -1) {
      lane = laneEnds.length;
      laneEnds.add(e.end);
    } else {
      laneEnds[lane] = e.end;
    }
    cluster.add((e, lane));
  }
  closeCluster();
  return placed;
}

class _WeekTimeGrid extends StatefulWidget {
  const _WeekTimeGrid({
    required this.weekStart,
    required this.events,
    required this.isPl,
    required this.isPhone,
    this.onlyDay,
    required this.onSwipe,
    required this.onSelectDay,
    required this.onTapEvent,
  });

  final DateTime weekStart;
  final List<ScheduleEvent> events;
  final bool isPl;
  final bool isPhone;

  /// Shows a single day (0 = Mon) without the header.
  final int? onlyDay;

  /// 1 for the next week, -1 for the previous one.
  final ValueChanged<int> onSwipe;

  /// A tapped day header on phones.
  final ValueChanged<int> onSelectDay;
  final ValueChanged<ScheduleEvent> onTapEvent;

  @override
  State<_WeekTimeGrid> createState() => _WeekTimeGridState();
}

class _WeekTimeGridState extends State<_WeekTimeGrid> {
  double get _hourHeight => widget.isPhone ? 64 : 96;
  double get _axisWidth => widget.isPhone ? 42 : 80;

  Widget _phoneDayHeader(int index, DateTime date) {
    final isToday = DateUtils.isSameDay(date, DateTime.now());
    return InkWell(
      onTap: () => widget.onSelectDay(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            shortDays[index],
            style: const TextStyle(
              fontSize: 12,
              height: 1.3,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isToday ? AppColors.primary : null,
            ),
            child: Text(
              '${date.day}',
              style: AppTheme.tabularTime.copyWith(
                fontSize: 15,
                height: 1.2,
                color: isToday ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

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
    final names = longDays;

    final start = widget.weekStart;
    DateTime date(int i) => DateTime(start.year, start.month, start.day + i);
    List<ScheduleEvent> on(int i) => widget.events
        .where((e) => DateUtils.isSameDay(e.start, date(i)))
        .toList();

    // Phones skip free weekend days, so the other columns get wider.
    final days = [
      if (widget.onlyDay != null)
        widget.onlyDay!
      else
        for (var i = 0; i < 7; i++)
          if (!widget.isPhone || i < 5 || on(i).isNotEmpty) i,
    ];
    // 07:00-20:00, widened if a class falls outside.
    var first = 7;
    var last = 20;
    for (final e in widget.events) {
      if (e.start.hour < first) first = e.start.hour;
      if (e.end.hour + 1 > last) last = e.end.hour + 1;
    }
    if (last > 24) last = 24;

    final grid = Container(
      margin: widget.isPhone
          ? EdgeInsets.zero
          : const EdgeInsets.fromLTRB(32, 16, 32, 0),
      clipBehavior: widget.isPhone ? Clip.none : Clip.antiAlias,
      decoration: widget.isPhone ? null : _box(),
      child: Column(
        children: [
          if (widget.onlyDay == null) Container(
            height: widget.isPhone ? 60 : 80,
            decoration: BoxDecoration(
              color: widget.isPhone ? null : AppColors.canvasAlt,
              border: const Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: _axisWidth),
                for (final i in days)
                  _cell(
                    widget.isPhone ? _phoneDayHeader(i, date(i)) : Column(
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
              padding: EdgeInsets.only(
                bottom: widget.isPhone ? fabClearance : 0,
              ),
              child: SizedBox(
                height: (last - first) * _hourHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: _axisWidth,
                      child: Stack(
                        children: [
                          for (var h = first; h < last; h++)
                            Positioned(
                              top: (h - first) * _hourHeight,
                              left: 0,
                              right: widget.isPhone ? 6 : 16,
                              child: Text(
                                '${h.toString().padLeft(2, '0')}:00',
                                textAlign: TextAlign.right,
                                style: AppTheme.tabularTime.copyWith(
                                  fontSize: widget.isPhone ? 11 : 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    for (final i in days)
                      _cell(
                        LayoutBuilder(builder: (context, box) {
                          final gap = widget.isPhone ? 1.0 : 4.0;
                          return Stack(
                          children: [
                            for (var h = first + 1; h < last; h++)
                              Positioned(
                                top: (h - first) * _hourHeight,
                                left: 0,
                                right: 0,
                                child: const Divider(height: 1),
                              ),
                            for (final (event: ev, :lane, :lanes)
                                in _sideBySide(on(i)))
                              Positioned(
                                top: (ev.start.hour - first +
                                        ev.start.minute / 60) *
                                    _hourHeight,
                                left: box.maxWidth / lanes * lane + gap,
                                width: box.maxWidth / lanes - 2 * gap,
                                height: ev.end.difference(ev.start).inMinutes /
                                    60 *
                                    _hourHeight,
                                child: widget.isPhone
                                    ? _PhoneBlock(
                                        event: ev,
                                        wide: widget.onlyDay != null,
                                        onTap: () => widget.onTapEvent(ev),
                                      )
                                    : _ClassCard(
                                        event: ev,
                                        isPl: widget.isPl,
                                        compact: true,
                                        onTap: () => widget.onTapEvent(ev),
                                      ),
                              ),
                          ],
                          );
                        }),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return widget.isPhone
        ? SwipeArea(onSwipe: widget.onSwipe, child: grid)
        : grid;
  }
}

/// A class in the phone grids: in a week only the title and room fit. The colour
/// tells the type; a tap opens the details.
class _PhoneBlock extends StatelessWidget {
  const _PhoneBlock({
    required this.event,
    required this.onTap,
    this.wide = false,
  });

  final ScheduleEvent event;

  /// The only day on screen, so the text can be bigger.
  final bool wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = classTypeColor(event.type);
    final outline = eventColor(event.colorId);
    final isCancelled = event.changeStatus == ClassChangeStatus.cancelled;
    final isRoomChanged = event.changeStatus == ClassChangeStatus.roomChanged;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: wide
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
            : const EdgeInsets.all(4),
        decoration: BoxDecoration(
          // Opaque, so the hour lines don't show through.
          color: Color.alphaBlend(
            color.withValues(alpha: isCancelled ? 0.12 : 0.36),
            AppColors.canvas,
          ),
          borderRadius: BorderRadius.circular(6),
          border:
              outline == null ? null : Border.all(color: outline, width: 2),
        ),
        // Clips instead of overflowing on very short classes.
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                maxLines: wide ? 2 : 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: wide ? 16 : 11,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: isCancelled
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                  decoration: isCancelled ? TextDecoration.lineThrough : null,
                ),
              ),
              if (event.room.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  event.room,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: wide ? 14 : 11,
                    height: 1.2,
                    color: isRoomChanged
                        ? AppColors.warning
                        : AppColors.textPrimary.withValues(alpha: 0.75),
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
            color: eventColor(event.colorId) ?? AppColors.border,
            width: eventColor(event.colorId) == null ? 1 : 2,
          ),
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
                fontSize: compact ? 12 : 14,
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
                fontSize: compact ? 14 : 17,
                color: isCancelled
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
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
                fontSize: compact ? 12 : 14,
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
        title: Text(tr('Usuń zajęcia', 'Delete class')),
        content: Text(
          repeats
              ? tr('„${ev.title}” się powtarza. Co chcesz usunąć?', '“${ev.title}” repeats. What do you want to delete?')
              : tr('„${ev.title}” zniknie z planu. Tej operacji nie można cofnąć.', '“${ev.title}” will be removed. This cannot be undone.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(tr('Anuluj', 'Cancel')),
          ),
          if (repeats)
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(tr('Tylko te zajęcia', 'Only this class')),
            ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: danger,
            child: Text(repeats ? tr('Całą serię', 'Whole series') : tr('Usuń', 'Delete')),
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
            SnackBar(
              content: Text(tr('Ta seria ma już zbyt wiele wyjątków.', 'This series already has too many exceptions.')),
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
        SnackBar(content: Text(tr('Nie udało się usunąć zajęć: $e', 'Could not delete the class: $e'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState.strings;
    final ev = widget.event;
    final repeatUntil = Recurrence.until(ev.repeatPattern);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${ev.title} (${classTypeLabel(ev.type, isPl: s.isPl)})',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        _info(
          Icons.schedule_rounded,
          '${_hm(ev.start)} – ${_hm(ev.end)}',
        ),
        if (repeatUntil != null)
          _info(
            Icons.repeat_rounded,
            tr('Powtarza się do ${_date(repeatUntil)}',
                'Repeats until ${_date(repeatUntil)}'),
          ),
        if (ev.room.isNotEmpty || ev.building.isNotEmpty)
          _info(
            Icons.meeting_room_outlined,
            [ev.room, ev.building].where((t) => t.isNotEmpty).join(', '),
          ),
        if (ev.instructor.isNotEmpty)
          _info(Icons.person_outline_rounded, ev.instructor),
        _info(
          Icons.group_outlined,
          '${tr('Podgrupa', 'Subgroup')}: ${ev.subgroup}',
        ),
        if (ev.changeStatus == ClassChangeStatus.cancelled)
          _info(Icons.cancel_outlined, tr('Odwołane', 'Cancelled')),
        if (ev.changeStatus == ClassChangeStatus.roomChanged)
          _info(Icons.swap_horiz_rounded, tr('Zmiana sali', 'Room changed')),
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
                  var colorId = ev.colorId;

                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => StatefulBuilder(
                      builder: (ctx, setDialogState) => AlertDialog(
                        insetPadding: const EdgeInsets.all(16),
                        title: Text(tr('Edytuj zajęcia', 'Edit class')),
                        content: SingleChildScrollView(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextField(
                                controller: titleCtrl,
                                autofocus: true,
                                decoration:
                                    InputDecoration(labelText: tr('Tytuł', 'Title')),
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<ClassType>(
                                initialValue: selectedType,
                                decoration:
                                    InputDecoration(labelText: tr('Typ', 'Type')),
                                items: ClassType.values
                                    .map(
                                      (t) => DropdownMenuItem(
                                        value: t,
                                        child: Text(classTypeLabel(t, isPl: isPolish)),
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
                                    InputDecoration(labelText: tr('Status', 'Status')),
                                items: ClassChangeStatus.values
                                    .map(
                                      (st) => DropdownMenuItem(
                                        value: st,
                                        child: Text(switch (st) {
                                          ClassChangeStatus.none =>
                                            tr('Bez zmian', 'No change'),
                                          ClassChangeStatus.roomChanged =>
                                            s.roomChanged,
                                          ClassChangeStatus.cancelled =>
                                            s.cancelled,
                                        }),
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
                              EventColorPicker(
                                value: colorId,
                                onChanged: (v) =>
                                    setDialogState(() => colorId = v),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: roomCtrl,
                                decoration:
                                    InputDecoration(labelText: tr('Sala', 'Room')),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: buildingCtrl,
                                decoration:
                                    InputDecoration(labelText: tr('Budynek', 'Building')),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: instructorCtrl,
                                decoration: InputDecoration(
                                  labelText: tr('Prowadzący', 'Instructor'),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: subgroupCtrl,
                                decoration: InputDecoration(
                                  labelText: tr('Podgrupa', 'Subgroup'),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: notesCtrl,
                                decoration:
                                    InputDecoration(labelText: tr('Notatki', 'Notes')),
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: Text(
                              tr('Anuluj', 'Cancel'),
                            ),
                          ),
                          FilledButton(
                            onPressed: () {
                              if (titleCtrl.text.trim().isNotEmpty) {
                                Navigator.of(ctx).pop(true);
                              }
                            },
                            child: Text(
                              tr('Zapisz', 'Save'),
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
                      colorId: colorId,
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
                child: Text(tr('Edytuj', 'Edit')),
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
                        decoration: InputDecoration(
                          labelText: tr('Sala', 'Room'),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: Text(tr('Anuluj', 'Cancel')),
                        ),
                        FilledButton(
                          onPressed: () {
                            final trimmed = controller.text.trim();
                            if (trimmed.isNotEmpty) {
                              Navigator.of(ctx).pop(trimmed);
                            }
                          },
                          child: Text(tr('Zapisz', 'Save')),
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
                label: Text(tr('Usuń zajęcia', 'Delete class')),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
