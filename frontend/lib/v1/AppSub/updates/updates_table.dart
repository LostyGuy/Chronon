import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';
import 'package:chronon/v1/Shared/utils/chronon_dates.dart';
import 'package:chronon/v1/Shared/widgets/chronon_table.dart';
import 'package:chronon/v1/AppSub/updates/schedule_update.dart';

/// The updates table. Add a column here (and a cell in the row below) when
/// the feed grows a new field.
class UpdatesTable extends StatelessWidget {
  const UpdatesTable({super.key, required this.updates});

  final List<ScheduleUpdate> updates;

  static const TextStyle _muted = TextStyle(color: ChrononColors.textMuted);

  @override
  Widget build(BuildContext context) {
    return ChrononTable(
      columns: [
        ChrononTableColumn(label: tr('Kiedy', 'When'), flex: 3),
        ChrononTableColumn(label: tr('Zmiana', 'Update'), flex: 8),
        ChrononTableColumn(label: tr('Zajęcia', 'Event'), flex: 2, hideOnCompact: true),
        ChrononTableColumn(label: tr('Wysłano do', 'Sent to'), flex: 3, hideOnCompact: true),
      ],
      rows: [
        for (final update in updates)
          [
            Text(ChrononDates.relative(update.createdAt), style: _muted),
            Text(update.message),
            Text('#${update.eventId}', style: _muted),
            Text(update.audience, style: _muted),
          ],
      ],
      empty: const _EmptyUpdates(),
    );
  }
}

class _EmptyUpdates extends StatelessWidget {
  const _EmptyUpdates();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          Icons.notifications_none_rounded,
          size: 32,
          color: ChrononColors.textDim,
        ),
        SizedBox(height: ChrononSpacing.sm),
        Text(tr('Brak aktualizacji', 'No updates yet'), style: ChrononTypography.title),
        SizedBox(height: ChrononSpacing.xs),
        Text(
          tr('Tu pojawią się zmiany w planach Twoich grup.', 'Changes to your groups’ schedules will appear here as soon as they are made.'),
          textAlign: TextAlign.center,
          style: ChrononTypography.body,
        ),
      ],
    );
  }
}
