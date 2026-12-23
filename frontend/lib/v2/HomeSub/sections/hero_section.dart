import 'package:flutter/material.dart';

import 'package:chronon/v2/Shared/config/chronon_config.dart';
import 'package:chronon/v2/Shared/navigation/chronon_links.dart';
import 'package:chronon/v2/Shared/theme/chronon_colors.dart';
import 'package:chronon/v2/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v2/Shared/theme/chronon_typography.dart';
import 'package:chronon/v2/Shared/widgets/chronon_button.dart';
import 'package:chronon/v2/Shared/widgets/chronon_section.dart';
import 'package:chronon/v2/Shared/widgets/chronon_table.dart';
import 'package:chronon/v2/Shared/utils/testers_count.dart';
import 'package:chronon/v2/HomeSub/sections/tester_enrollment_dialog.dart';

/// Headline, the two calls to action, and a preview of the feed the product
/// is really about: schedule changes, newest first.
class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final narrow = ChrononBreakpoints.isNarrow(context);

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '22 testerów beta • 8 uczelni • 4 miasta',
          style: ChrononTypography.caption.copyWith(
            color: ChrononColors.textMuted,
          ),
        ),
        const SizedBox(height: ChrononSpacing.md),
        Text(
          'One timetable.\nAlways the current one.',
          style: ChrononTypography.displayFor(context),
        ),
        const SizedBox(height: ChrononSpacing.lg),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'Chronon replaces the PDF, the spreadsheet and the group-chat '
            'corrections with a single schedule kept up to date by your class '
            'representative. Everyone else just opens it.',
            style: ChrononTypography.body.copyWith(fontSize: 17),
          ),
        ),
        const SizedBox(height: ChrononSpacing.lg + ChrononSpacing.sm),
        Wrap(
          spacing: ChrononSpacing.md,
          runSpacing: ChrononSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChrononButton(
              label: 'Dołącz do bety',
              variant: ChrononButtonVariant.primary,
              onPressed: () => showTesterEnrollmentDialog(context),
            ),
            TextButton.icon(
              onPressed: () => ChrononLinks.open(ChrononConfig.appUrl),
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              iconAlignment: IconAlignment.end,
              label: const Text('Zobacz demo'),
              style: TextButton.styleFrom(
                foregroundColor: ChrononColors.textMain,
                textStyle: ChrononTypography.label,
              ),
            ),
          ],
        ),
      ],
    );

    return ChrononSection(
      verticalPadding: narrow
          ? ChrononSpacing.xl
          : ChrononSpacing.xxl + ChrononSpacing.lg,
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                copy,
                const SizedBox(height: ChrononSpacing.xl),
                const _UpdatesPreview(),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: copy),
                const SizedBox(width: ChrononSpacing.xxl),
                const Expanded(flex: 6, child: _UpdatesPreview()),
              ],
            ),
    );
  }
}

/// A static sample of the app's Updates tab, drawn with the same
/// [ChrononTable] the app uses.
class _UpdatesPreview extends StatelessWidget {
  const _UpdatesPreview();

  static const TextStyle _muted = TextStyle(color: ChrononColors.textMuted);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Text('Updates', style: ChrononTypography.title),
            const SizedBox(width: ChrononSpacing.sm + 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: ChrononColors.cyanSoft,
                borderRadius: BorderRadius.circular(ChrononRadius.pill),
                border: Border.all(color: ChrononColors.cyanLine),
              ),
              child: Text(
                'Sample data',
                style: ChrononTypography.caption.copyWith(
                  color: ChrononColors.cyanBright,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: ChrononSpacing.md - 4),
        ChrononTable(
          columns: const [
            ChrononTableColumn(label: 'When', flex: 3),
            ChrononTableColumn(label: 'Update', flex: 8),
            ChrononTableColumn(label: 'Group', flex: 2, hideOnCompact: true),
          ],
          rows: const [
            [
              Text('Today, 08:12', style: _muted),
              Text('Mathematical Analysis moves to room 112 (was 204)'),
              Text('CS-2', style: _muted),
            ],
            [
              Text('Yesterday, 17:40', style: _muted),
              Text('Friday’s physics lab is cancelled'),
              Text('CS-2', style: _muted),
            ],
            [
              Text('Mon, 09:05', style: _muted),
              Text('Programming lecture starts at 10:15 instead of 9:45'),
              Text('CS-1', style: _muted),
            ],
            [
              Text('Mon, 07:30', style: _muted),
              Text('Seminar swapped with Thursday’s, same room'),
              Text('CS-1', style: _muted),
            ],
          ],
        ),
      ],
    );
  }
}

class _RegisteredTestersButton extends StatefulWidget {
  const _RegisteredTestersButton();

  @override
  State<_RegisteredTestersButton> createState() =>
      _RegisteredTestersButtonState();
}

class _RegisteredTestersButtonState extends State<_RegisteredTestersButton> {
  int? _count;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadCount();
  }

  Future<void> _loadCount() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final count = await fetchRegisteredCount();
      if (mounted) setState(() => _count = count);
    } catch (_) {
      // Keep fallback label if the request fails.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = _count == null
        ? 'Registered Testers'
        : 'Registered Testers: $_count';

    return ChrononButton(
      label: label,
      variant: ChrononButtonVariant.secondary,
      loading: _loading,
      onPressed: _loadCount,
    );
  }
}
