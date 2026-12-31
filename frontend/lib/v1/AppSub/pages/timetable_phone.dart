import 'package:flutter/material.dart';

import 'package:chronon/v1/AppSub/data/event_colors.dart';
import 'package:chronon/v1/AppSub/data/schedule_models.dart';
import 'package:chronon/v1/AppSub/theme/app_theme.dart';
import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:chronon/v1/Shared/theme/chronon_colors.dart';

/// Free space under scrolled content, so the add button never covers it.
const double fabClearance = 88;

List<String> get shortDays => isPolish
    ? const ['Pn', 'Wt', 'Śr', 'Cz', 'Pt', 'Sb', 'Nd']
    : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

List<String> get longDays => isPolish
    ? const [
        'Poniedziałek', 'Wtorek', 'Środa', 'Czwartek', 'Piątek', 'Sobota',
        'Niedziela',
      ]
    : const [
        'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
        'Sunday',
      ];

/// "Grudzień", or "Styczeń 2027" outside the current year.
String monthTitle(DateTime date) {
  final name = (isPolish
      ? const [
          'Styczeń', 'Luty', 'Marzec', 'Kwiecień', 'Maj', 'Czerwiec', 'Lipiec',
          'Sierpień', 'Wrzesień', 'Październik', 'Listopad', 'Grudzień',
        ]
      : const [
          'January', 'February', 'March', 'April', 'May', 'June', 'July',
          'August', 'September', 'October', 'November', 'December',
        ])[date.month - 1];
  return date.year == DateTime.now().year ? name : '$name ${date.year}';
}

/// "31 grudnia" / "31 December".
String _dayAndMonth(DateTime date) {
  final month = (isPolish
      ? const [
          'stycznia', 'lutego', 'marca', 'kwietnia', 'maja', 'czerwca', 'lipca',
          'sierpnia', 'września', 'października', 'listopada', 'grudnia',
        ]
      : const [
          'January', 'February', 'March', 'April', 'May', 'June', 'July',
          'August', 'September', 'October', 'November', 'December',
        ])[date.month - 1];
  return '${date.day} $month';
}

DateTime _dayOf(DateTime weekStart, int index) =>
    DateTime(weekStart.year, weekStart.month, weekStart.day + index);

List<ScheduleEvent> _eventsOn(List<ScheduleEvent> events, DateTime day) =>
    events.where((e) => DateUtils.isSameDay(e.start, day)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));

/// Reports horizontal swipes: 1 forward, -1 back.
class SwipeArea extends StatelessWidget {
  const SwipeArea({super.key, required this.onSwipe, required this.child});

  final ValueChanged<int> onSwipe;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity.abs() > 200) onSwipe(velocity < 0 ? 1 : -1);
      },
      child: child,
    );
  }
}

/// The week as one line of dates. Swiping or the arrows change the week.
class PhoneDayStrip extends StatelessWidget {
  const PhoneDayStrip({
    super.key,
    required this.weekStart,
    required this.selectedDayIndex,
    required this.events,
    required this.onSelectDay,
    required this.onShiftWeek,
  });

  final DateTime weekStart;
  final int selectedDayIndex;
  final List<ScheduleEvent> events;
  final ValueChanged<int> onSelectDay;

  /// 1 for the next week, -1 for the previous one.
  final ValueChanged<int> onShiftWeek;

  Widget _arrow(IconData icon, String label, int by) => SizedBox(
        width: 28,
        child: IconButton(
          tooltip: label,
          padding: EdgeInsets.zero,
          icon: Icon(icon, size: 22),
          onPressed: () => onShiftWeek(by),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SwipeArea(
      onSwipe: onShiftWeek,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
        child: Row(
          children: [
            _arrow(
              Icons.chevron_left_rounded,
              tr('Poprzedni tydzień', 'Previous week'),
              -1,
            ),
            for (var i = 0; i < 7; i++) Expanded(child: _day(i)),
            _arrow(
              Icons.chevron_right_rounded,
              tr('Następny tydzień', 'Next week'),
              1,
            ),
          ],
        ),
      ),
    );
  }

  Widget _day(int index) {
    final date = _dayOf(weekStart, index);
    final selected = index == selectedDayIndex;
    final isToday = DateUtils.isSameDay(date, DateTime.now());
    // One dot per type of class that day.
    final types = {for (final e in _eventsOn(events, date)) e.type};

    return InkWell(
      onTap: () => onSelectDay(index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            Text(
              shortDays[index],
              style: TextStyle(
                fontSize: 12,
                height: 1.3,
                fontWeight: FontWeight.w500,
                color: isToday
                    ? ChrononColors.cyanBright
                    : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.primary : null,
              ),
              child: Text(
                '${date.day}',
                style: AppTheme.tabularTime.copyWith(
                  fontSize: 17,
                  height: 1.2,
                  color: selected
                      ? Colors.white
                      : isToday
                          ? ChrononColors.cyanBright
                          : AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 5,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final type in types)
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: classTypeColor(type),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The selected day followed by the rest of the week.
class PhoneAgenda extends StatelessWidget {
  const PhoneAgenda({
    super.key,
    required this.weekStart,
    required this.selectedDayIndex,
    required this.events,
    required this.loading,
    required this.onSwipe,
    required this.onNextWeek,
    required this.onTapEvent,
  });

  final DateTime weekStart;
  final int selectedDayIndex;
  final List<ScheduleEvent> events;
  final bool loading;

  /// 1 for the next day, -1 for the previous one.
  final ValueChanged<int> onSwipe;
  final VoidCallback onNextWeek;
  final ValueChanged<ScheduleEvent> onTapEvent;

  @override
  Widget build(BuildContext context) {
    final days = [
      for (var i = selectedDayIndex; i < 7; i++)
        (index: i, events: _eventsOn(events, _dayOf(weekStart, i))),
    ];
    final isFree = days.every((d) => d.events.isEmpty);

    return SwipeArea(
      onSwipe: onSwipe,
      child: isFree
          ? (loading ? const SizedBox.expand() : _freeWeek())
          : ListView(
              // A new day starts at the top again.
              key: ValueKey(_dayOf(weekStart, selectedDayIndex)),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, fabClearance),
              children: [
                for (final day in days)
                  if (day.events.isNotEmpty ||
                      day.index == selectedDayIndex) ...[
                    _dayTitle(day.index),
                    if (day.events.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          loading ? '' : tr('Brak zajęć', 'No classes'),
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    for (final event in day.events)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _AgendaCard(
                          event: event,
                          onTap: () => onTapEvent(event),
                        ),
                      ),
                  ],
              ],
            ),
    );
  }

  Widget _dayTitle(int index) {
    final date = _dayOf(weekStart, index);
    final now = DateTime.now();
    final isToday = DateUtils.isSameDay(date, now);
    final isTomorrow = DateUtils.isSameDay(
        date, DateTime(now.year, now.month, now.day + 1));
    final name = isToday
        ? tr('Dziś', 'Today')
        : isTomorrow
            ? tr('Jutro', 'Tomorrow')
            : longDays[index];

    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 10),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: name,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: isToday
                    ? ChrononColors.cyanBright
                    : AppColors.textPrimary,
              ),
            ),
            TextSpan(
              text: '  ${_dayAndMonth(date)}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
        style: const TextStyle(fontSize: 15, height: 1.3),
      ),
    );
  }

  Widget _freeWeek() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, fabClearance),
        child: Column(
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primarySoft,
              ),
              child: const Icon(
                Icons.event_available_rounded,
                size: 40,
                color: ChrononColors.cyanBright,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              tr('Wolne do końca tygodnia', 'Free for the rest of the week'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              tr('Nie masz żadnych zaplanowanych zajęć.',
                  'You have no classes planned.'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onNextWeek,
              child: Text(tr('Zobacz następny tydzień', 'See next week')),
            ),
          ],
        ),
      ),
    );
  }
}

class _AgendaCard extends StatelessWidget {
  const _AgendaCard({required this.event, required this.onTap});

  final ScheduleEvent event;
  final VoidCallback onTap;

  String _hm(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final isCancelled = event.changeStatus == ClassChangeStatus.cancelled;
    final isRoomChanged = event.changeStatus == ClassChangeStatus.roomChanged;
    final outline = eventColor(event.colorId);
    final place =
        [event.room, event.building].where((v) => v.isNotEmpty).join(', ');
    final type = classTypeLabel(event.type, isPl: isPolish);
    final statusColor = isCancelled ? AppColors.danger : AppColors.warning;
    const detail = TextStyle(
      fontSize: 14,
      height: 1.35,
      color: AppColors.textSecondary,
    );

    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: outline == null
            ? BorderSide.none
            : BorderSide(color: outline, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 46,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _hm(event.start),
                        style: AppTheme.tabularTime.copyWith(
                          fontSize: 15,
                          height: 1.35,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        _hm(event.end),
                        style: AppTheme.tabularTime.copyWith(
                          fontSize: 14,
                          height: 1.35,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 4,
                  margin: const EdgeInsets.only(left: 6, right: 12),
                  decoration: BoxDecoration(
                    color: classTypeColor(event.type)
                        .withValues(alpha: isCancelled ? 0.4 : 1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                          color: isCancelled
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                          decoration:
                              isCancelled ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        event.subgroup == 'Wszystkie' || event.subgroup == type
                            ? type
                            : '$type · ${event.subgroup}',
                        style: detail,
                      ),
                      if (place.isNotEmpty)
                        Text(
                          place,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: detail,
                        ),
                      if (isCancelled || isRoomChanged)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(
                            children: [
                              Icon(
                                isCancelled
                                    ? Icons.cancel_outlined
                                    : Icons.swap_horiz_rounded,
                                size: 16,
                                color: statusColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isCancelled
                                    ? tr('Odwołane', 'Cancelled')
                                    : tr('Zmiana sali', 'Room changed'),
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.3,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                ),
                              ),
                            ],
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
    );
  }
}
