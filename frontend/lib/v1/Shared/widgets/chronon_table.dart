import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';

/// Describes one column of a [ChrononTable].
class ChrononTableColumn {
  const ChrononTableColumn({
    required this.label,
    this.flex = 1,
    this.hideOnCompact = false,
    this.alignment = Alignment.centerLeft,
  });

  final String label;

  /// Relative width.
  final int flex;

  /// Dropped when the table is narrower than [ChrononTable.compactBelow].
  final bool hideOnCompact;

  final AlignmentGeometry alignment;
}

/// Shared table surface. Used by the app's Updates tab and by the previews on
/// the public page, so both always look identical.
///
/// Rows are plain widgets, one per column. Rows are built eagerly, which is
/// right for feeds of up to a few hundred rows; add pagination before going
/// beyond that.
class ChrononTable extends StatelessWidget {
  ChrononTable({
    super.key,
    required this.columns,
    required this.rows,
    this.empty,
    this.compactBelow = ChrononBreakpoints.compact,
  }) : assert(
          rows.every((row) => row.length == columns.length),
          'Every row needs exactly one cell per column.',
        );

  final List<ChrononTableColumn> columns;
  final List<List<Widget>> rows;

  /// Shown under the header when [rows] is empty.
  final Widget? empty;

  final double compactBelow;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final compact = box.maxWidth < compactBelow;
        final visible = <int>[
          for (var i = 0; i < columns.length; i++)
            if (!(compact && columns[i].hideOnCompact)) i,
        ];

        final headerCells = <Widget>[
          for (final column in columns)
            Text(
              column.label,
              style: ChrononTypography.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: ChrononColors.textMuted,
              ),
            ),
        ];

        return DecoratedBox(
          decoration: BoxDecoration(
            color: ChrononColors.cardBg,
            borderRadius: BorderRadius.circular(ChrononRadius.lg),
            border: Border.all(color: ChrononColors.navyBorder),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(ChrononRadius.lg - 1),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TableRow(
                  columns: columns,
                  visible: visible,
                  cells: headerCells,
                  header: true,
                ),
                DefaultTextStyle(
                  style: ChrononTypography.body.copyWith(
                    fontSize: 15,
                    height: 1.4,
                    color: ChrononColors.textMain,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (rows.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: ChrononSpacing.md,
                            vertical: ChrononSpacing.xl,
                          ),
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(color: ChrononColors.navyBorder),
                            ),
                          ),
                          child: empty ?? const SizedBox.shrink(),
                        )
                      else
                        for (final row in rows)
                          _TableRow(
                            columns: columns,
                            visible: visible,
                            cells: row,
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({
    required this.columns,
    required this.visible,
    required this.cells,
    this.header = false,
  });

  final List<ChrononTableColumn> columns;
  final List<int> visible;
  final List<Widget> cells;
  final bool header;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ChrononSpacing.md,
        vertical: header ? 12 : 14,
      ),
      decoration: BoxDecoration(
        color: header ? ChrononColors.navySurface : null,
        border: header
            ? null
            : const Border(top: BorderSide(color: ChrononColors.navyBorder)),
      ),
      child: Row(
        children: [
          for (final i in visible)
            Expanded(
              flex: columns[i].flex,
              child: Align(
                alignment: columns[i].alignment,
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i == visible.last ? 0 : ChrononSpacing.md,
                  ),
                  child: cells[i],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
