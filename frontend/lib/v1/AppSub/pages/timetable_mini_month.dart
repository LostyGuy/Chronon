import 'package:flutter/material.dart';

import 'package:chronon/v1/AppSub/pages/timetable_phone.dart';
import 'package:chronon/v1/AppSub/theme/app_theme.dart';
import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:chronon/v1/Shared/theme/chronon_colors.dart';

/// Small month in the side panel, for jumping to a date. The arrows only
/// browse; the timetable moves when a day is picked.
class MiniMonth extends StatefulWidget {
  const MiniMonth({super.key, required this.selected, required this.onPick});

  final DateTime selected;
  final ValueChanged<DateTime> onPick;

  @override
  State<MiniMonth> createState() => _MiniMonthState();
}

class _MiniMonthState extends State<MiniMonth> {
  late DateTime _month = _monthOf(widget.selected);

  static DateTime _monthOf(DateTime date) => DateTime(date.year, date.month);

  @override
  void didUpdateWidget(MiniMonth oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      _month = _monthOf(widget.selected);
    }
  }

  void _browse(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  Widget _day(DateTime date) {
    final selected = DateUtils.isSameDay(date, widget.selected);
    final isToday = DateUtils.isSameDay(date, DateTime.now());
    final inMonth = date.month == _month.month;

    return Expanded(
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => widget.onPick(date),
        child: Container(
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? AppColors.primary : null,
          ),
          child: Text(
            '${date.day}',
            style: AppTheme.tabularTime.copyWith(
              fontSize: 12,
              height: 1.2,
              color: selected
                  ? Colors.white
                  : isToday
                      ? ChrononColors.cyanBright
                      : inMonth
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
              fontWeight:
                  selected || isToday ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Monday on or before the 1st.
    final first = DateTime(_month.year, _month.month, 2 - _month.weekday);

    return Column(
      children: [
        Row(
          children: [
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                monthTitle(_month),
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            IconButton(
              tooltip: tr('Poprzedni miesiąc', 'Previous month'),
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.chevron_left_rounded, size: 20),
              onPressed: () => _browse(-1),
            ),
            IconButton(
              tooltip: tr('Następny miesiąc', 'Next month'),
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.chevron_right_rounded, size: 20),
              onPressed: () => _browse(1),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final day in shortDays)
              Expanded(
                child: Text(
                  day,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var week = 0; week < 6; week++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                _day(DateTime(first.year, first.month, first.day + week * 7 + i)),
            ],
          ),
      ],
    );
  }
}
