import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/config/chronon_config.dart';
import 'package:chronon/v1/Shared/navigation/chronon_links.dart';
import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';
import 'package:chronon/v1/Shared/widgets/chronon_button.dart';
import 'package:chronon/v1/Shared/widgets/chronon_section.dart';
import 'package:chronon/v1/Shared/utils/testers_count.dart';
import 'package:chronon/v1/HomeSub/sections/hero_preview_carousel.dart';
import 'package:chronon/v1/HomeSub/sections/tester_enrollment_dialog.dart';

/// Headline, the two calls to action, and a preview of the feed the product
/// is really about: schedule changes, newest first.
class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 900;

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('22 testerów beta • 8 uczelni • 4 miasta', '22 beta testers • 8 universities • 4 cities'),
          style: ChrononTypography.caption.copyWith(
            color: ChrononColors.textMuted,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: ChrononSpacing.sm),
        Text(
          tr('Jeden plan.\nZawsze aktualny.', 'One timetable.\nAlways the current one.'),
          style: ChrononTypography.displayFor(context).copyWith(
            fontFamily: 'Instrument Serif',
            fontFamilyFallback: const ['Georgia', 'serif'],
            fontWeight: FontWeight.w400,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: ChrononSpacing.lg),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            tr('Chronon zastępuje PDF, arkusz i poprawki na czacie jednym planem, który aktualizuje starosta. Reszta po prostu go otwiera.', 'Chronon replaces the PDF, the spreadsheet and the group-chat corrections with a single schedule kept up to date by your class representative. Everyone else just opens it.'),
            style: ChrononTypography.body.copyWith(fontSize: 18),
          ),
        ),
        const SizedBox(height: ChrononSpacing.lg + ChrononSpacing.sm),
        Wrap(
          spacing: ChrononSpacing.md,
          runSpacing: ChrononSpacing.md,
          children: [
            ChrononButton(
              label: tr('Dołącz do bety', 'Join the beta'),
              variant: ChrononButtonVariant.primary,
              onPressed: () => showTesterEnrollmentDialog(context),
            ),
            ChrononButton(
              label: tr('Otwórz aplikację →', 'Open the app →'),
              variant: ChrononButtonVariant.ghost,
              onPressed: () => ChrononLinks.open(ChrononConfig.appUrl),
            ),
            const _RegisteredTestersButton(),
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
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: HeroPreviewCarousel(),
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: copy),
                const SizedBox(width: ChrononSpacing.xxl),
                const Expanded(flex: 6, child: HeroPreviewCarousel()),
              ],
            ),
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
        ? tr('Zarejestrowani testerzy', 'Registered Testers')
        : tr('Zarejestrowani testerzy: $_count', 'Registered Testers: $_count');

    return ChrononButton(
      label: label,
      variant: ChrononButtonVariant.secondary,
      loading: _loading,
      onPressed: _loadCount,
    );
  }
}
