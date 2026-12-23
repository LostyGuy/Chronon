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
                const _PhotoGallery(),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: copy),
                const SizedBox(width: ChrononSpacing.xxl),
                const Expanded(flex: 6, child: _PhotoGallery()),
              ],
            ),
    );
  }
}

/// Interactive photo gallery showcasing Chronon's key screens.
class _PhotoGallery extends StatefulWidget {
  const _PhotoGallery();

  @override
  State<_PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<_PhotoGallery> {
  final _controller = PageController();
  int _index = 0;

  static const List<({String image, String title, String subtitle})> _slides = [
    (
      image: 'lib/photos/timetable.png',
      title: 'Weekly Timetable',
      subtitle: 'Filter by lab group, lecture or exercise in one click.',
    ),
    (
      image: 'lib/photos/timetable.png',
      title: 'Instant Schedule Updates',
      subtitle: 'Room changes and cancellations highlighted in real time.',
    ),
    (
      image: 'lib/photos/timetable.png',
      title: 'Class Details Inspector',
      subtitle: 'Lecturer, room history and notification reach at a glance.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int next) {
    final target = next.clamp(0, _slides.length - 1);
    _controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ChrononColors.navySurface,
        borderRadius: BorderRadius.circular(ChrononRadius.lg),
        border: Border.all(color: ChrononColors.navyBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final slide = _slides[i];
                    return ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(ChrononRadius.lg),
                      ),
                      child: Image.asset(
                        slide.image,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        errorBuilder: (context, _, _) => Padding(
                          padding: const EdgeInsets.all(ChrononSpacing.xl),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                slide.title,
                                textAlign: TextAlign.center,
                                style: ChrononTypography.title,
                              ),
                              const SizedBox(height: ChrononSpacing.xs),
                              Text(
                                slide.subtitle,
                                textAlign: TextAlign.center,
                                style: ChrononTypography.body,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  left: 12,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: IconButton(
                      onPressed: _index > 0 ? () => _goTo(_index - 1) : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: ChrononColors.navyRaised,
                        foregroundColor: ChrononColors.textMain,
                        disabledForegroundColor: ChrononColors.textDim,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: IconButton(
                      onPressed: _index < _slides.length - 1
                          ? () => _goTo(_index + 1)
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: ChrononColors.navyRaised,
                        foregroundColor: ChrononColors.textMain,
                        disabledForegroundColor: ChrononColors.textDim,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: ChrononColors.navyBorder),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _slides.length; i++)
                  GestureDetector(
                    onTap: () => _goTo(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _index ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? ChrononColors.cyanAccent
                            : ChrononColors.navyBorder,
                        borderRadius: BorderRadius.circular(ChrononRadius.pill),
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
