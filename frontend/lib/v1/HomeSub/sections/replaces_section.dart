import 'package:chronon/v1/Shared/l10n/lang.dart';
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
            tr('Zmiany są ogłaszane. Tylko nie tam, gdzie da się je później znaleźć.', 'Changes get announced. Just not anywhere you can find them later.'),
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

  static List<(String, String)> get _items => [
    (tr('PDF z dziekanatu', 'A PDF from the dean’s office'), tr('Nieaktualny dzień po publikacji.', 'Out of date the day after it is published.')),
    (tr('Arkusz jednej osoby', 'A spreadsheet one person owns'), tr('Aktualny, dopóki ta osoba ma czas.', 'Right only while that person has time.')),
    (tr('Czat grupowy', 'A group chat'), tr('Szukana zmiana jest dwieście wiadomości wyżej.', 'The change you need is two hundred messages up.')),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tr('Gdzie dziś lądują zmiany', 'Where changes live today'), style: ChrononTypography.title),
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

  static List<String> get _points => [
    tr('Starosta edytuje plan tylko raz.', 'The class representative edits the timetable once.'),
    tr('Każda zmiana trafia do historii widocznej dla grupy.', 'Every change is recorded in a log anyone in the group can read.'),
    tr('Członkowie dostają powiadomienia o zmianach.', 'Members are notified when something moves.'),
  ];

  @override
  Widget build(BuildContext context) {
    return ChrononCard(
      highlighted: true,
      padding: const EdgeInsets.all(ChrononSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr('Z Chrononem', 'With Chronon'), style: ChrononTypography.title),
          const SizedBox(height: ChrononSpacing.sm),
          Text(
            tr('Jeden plan, edytowany przez osoby prowadzące grupę.', 'One schedule, edited by the people who run the group.'),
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
