import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';
import 'package:chronon/v1/Shared/widgets/chronon_card.dart';
import 'package:chronon/v1/Shared/widgets/chronon_section.dart';

/// Where timetable changes live today, set against Chronon.
class ReplacesSection extends StatelessWidget {
  const ReplacesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final narrow = ChrononBreakpoints.isNarrow(context);

    return ChrononSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Changes get announced. Just not anywhere you can find them later.',
            style: ChrononTypography.headlineFor(context),
          ),
          const SizedBox(height: ChrononSpacing.xl),
          if (narrow)
            const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TodayPane(),
                SizedBox(height: ChrononSpacing.lg),
                _ChrononPane(),
              ],
            )
          else
            const IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _TodayPane()),
                  SizedBox(width: ChrononSpacing.lg),
                  Expanded(child: _ChrononPane()),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TodayPane extends StatelessWidget {
  const _TodayPane();

  static const List<(String, String)> _items = [
    ('A PDF from the dean’s office', 'Out of date the day after it is published.'),
    ('A spreadsheet one person owns', 'Right only while that person has time.'),
    ('A group chat', 'The change you need is two hundred messages up.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Where changes live today', style: ChrononTypography.title),
        const SizedBox(height: ChrononSpacing.md),
        for (var i = 0; i < _items.length; i++) ...[
          if (i > 0) const Divider(height: ChrononSpacing.lg + 8),
          Text(_items[i].$1, style: ChrononTypography.bodyStrong),
          const SizedBox(height: 2),
          Text(_items[i].$2, style: ChrononTypography.body),
        ],
      ],
    );
  }
}

class _ChrononPane extends StatelessWidget {
  const _ChrononPane();

  static const List<String> _points = [
    'The class representative edits the timetable once.',
    'Every change is recorded in a log anyone in the group can read.',
    'Members are notified when something moves.',
  ];

  @override
  Widget build(BuildContext context) {
    return ChrononCard(
      highlighted: true,
      padding: const EdgeInsets.all(ChrononSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('With Chronon', style: ChrononTypography.title),
          const SizedBox(height: ChrononSpacing.sm),
          const Text(
            'One schedule, edited by the people who run the group.',
            style: ChrononTypography.body,
          ),
          const SizedBox(height: ChrononSpacing.md),
          for (final point in _points)
            Padding(
              padding: const EdgeInsets.only(top: ChrononSpacing.sm + 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 20,
                      color: ChrononColors.success,
                    ),
                  ),
                  const SizedBox(width: ChrononSpacing.sm + 2),
                  Expanded(
                    child: Text(
                      point,
                      style: ChrononTypography.bodyStrong.copyWith(
                        fontWeight: FontWeight.w500,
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
