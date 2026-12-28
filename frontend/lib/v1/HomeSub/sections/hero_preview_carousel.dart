import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';
import 'package:chronon/v1/Shared/widgets/chronon_table.dart';

/// Swipeable, phone-friendly app preview gallery for the Hero section.
///
/// Renders 4 slides:
/// 1. Desktop Week Grid
/// 2. Mobile Day View
/// 3. Class Rep Editor (Starosta)
/// 4. Alerts / Changelog
///
/// Each slide attempts to load `assets/images/preview_<n>.png` with
/// `BoxFit.contain` and falls back to a live Flutter mini-UI preview if the
/// asset is not present yet.
class HeroPreviewCarousel extends StatefulWidget {
  const HeroPreviewCarousel({super.key});

  @override
  State<HeroPreviewCarousel> createState() => _HeroPreviewCarouselState();
}

class _HeroPreviewCarouselState extends State<HeroPreviewCarousel> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  static List<_PreviewSlideData> get _slides => <_PreviewSlideData>[
    _PreviewSlideData(
      assetPath: 'assets/images/preview_1.png',
      title: tr('Widok tygodnia', 'Desktop Week Grid'),
      subtitle: tr('Filtry podgrup i panel szczegółów po prawej', 'Subgroup filters & right-side class detail inspector'),
      kind: _PreviewSlideKind.desktopWeekGrid,
    ),
    _PreviewSlideData(
      assetPath: 'assets/images/preview_2.png',
      title: tr('Widok dnia na telefonie', 'Mobile Day View'),
      subtitle: tr('Przejrzysty plan dnia do szybkiego sprawdzenia', 'Clean single-day schedule built for quick phone checks'),
      kind: _PreviewSlideKind.mobileDayView,
    ),
    _PreviewSlideData(
      assetPath: 'assets/images/preview_3.png',
      title: tr('Edytor starosty', 'Class Rep Editor (Starosta)'),
      subtitle: tr('Szybka zmiana sali i odwołanie z powiadomieniem', 'Quick room-change & cancel modal with push notification'),
      kind: _PreviewSlideKind.classRepEditor,
    ),
    _PreviewSlideData(
      assetPath: 'assets/images/preview_4.png',
      title: tr('Powiadomienia / historia zmian', 'Alerts / Changelog'),
      subtitle: tr('Ostatnie zmiany w planie, od najnowszych', 'Recent schedule updates feed, newest first'),
      kind: _PreviewSlideKind.alertsChangelog,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    final target = index.clamp(0, _slides.length - 1);
    _controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isNarrowPhone = width < 380;
    final isMobile = width < 900;
    final aspectRatio = isMobile ? 4 / 3 : 16 / 10;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Framed gallery container: flat #1A1A1D, 1px #2A2A2E border,
        // 14px radius, zero shadows/glows.
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1D),
            borderRadius: BorderRadius.circular(ChrononRadius.lg),
            border: Border.all(color: const Color(0xFF2A2A2E), width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: AspectRatio(
            aspectRatio: aspectRatio,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Image.asset(
                      slide.assetPath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: 640,
                          height: 380,
                          child: _FallbackPreviewCard(slide: slide),
                        ),
                      ),
                    );
                  },
                ),
                if (!isNarrowPhone) ...[
                  // Left overlay arrow (44x44dp minimum tap target)
                  Positioned(
                    left: 8,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _CarouselArrowButton(
                        icon: Icons.chevron_left_rounded,
                        tooltip: tr('Poprzedni slajd', 'Previous slide'),
                        enabled: _currentPage > 0,
                        onPressed: () => _goToPage(_currentPage - 1),
                      ),
                    ),
                  ),
                  // Right overlay arrow (44x44dp minimum tap target)
                  Positioned(
                    right: 8,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _CarouselArrowButton(
                        icon: Icons.chevron_right_rounded,
                        tooltip: tr('Następny slajd', 'Next slide'),
                        enabled: _currentPage < _slides.length - 1,
                        onPressed: () => _goToPage(_currentPage + 1),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Pagination dots centered directly below the frame
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_slides.length, (index) {
            final isActive = index == _currentPage;
            return GestureDetector(
              onTap: () => _goToPage(index),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: isActive ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFF2563EB)
                        : const Color(0xFF3F3F46),
                    borderRadius: BorderRadius.circular(ChrononRadius.pill),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _CarouselArrowButton extends StatelessWidget {
  const _CarouselArrowButton({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          customBorder: const CircleBorder(),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xB31A1A1D),
              border: Border.all(
                color: enabled
                    ? const Color(0xFF3F3F46)
                    : const Color(0xFF27272A),
              ),
            ),
            child: Icon(
              icon,
              size: 24,
              color: enabled ? ChrononColors.textMain : ChrononColors.textDim,
            ),
          ),
        ),
      ),
    );
  }
}

enum _PreviewSlideKind {
  desktopWeekGrid,
  mobileDayView,
  classRepEditor,
  alertsChangelog,
}

class _PreviewSlideData {
  const _PreviewSlideData({
    required this.assetPath,
    required this.title,
    required this.subtitle,
    required this.kind,
  });

  final String assetPath;
  final String title;
  final String subtitle;
  final _PreviewSlideKind kind;
}

class _FallbackPreviewCard extends StatelessWidget {
  const _FallbackPreviewCard({required this.slide});

  final _PreviewSlideData slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slide.title,
                      style: ChrononTypography.title.copyWith(fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      slide.subtitle,
                      style: ChrononTypography.caption.copyWith(
                        color: ChrononColors.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0x262563EB),
                  borderRadius: BorderRadius.circular(ChrononRadius.pill),
                  border: Border.all(color: const Color(0x662563EB)),
                ),
                child: Text(
                  tr('Podgląd', 'Live preview'),
                  style: ChrononTypography.caption.copyWith(
                    color: const Color(0xFF60A5FA),
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: switch (slide.kind) {
              _PreviewSlideKind.desktopWeekGrid => const _DesktopWeekGridMock(),
              _PreviewSlideKind.mobileDayView => const _MobileDayViewMock(),
              _PreviewSlideKind.classRepEditor => const _ClassRepEditorMock(),
              _PreviewSlideKind.alertsChangelog => const _AlertsChangelogMock(),
            },
          ),
        ],
      ),
    );
  }
}

class _DesktopWeekGridMock extends StatelessWidget {
  const _DesktopWeekGridMock();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 7,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF111114),
              borderRadius: BorderRadius.circular(ChrononRadius.md),
              border: Border.all(color: const Color(0xFF2A2A2E)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _FilterChip(label: tr('Wszystkie', 'All'), active: false),
                    _FilterChip(label: 'CS-1', active: true),
                    _FilterChip(label: 'Lab B', active: true),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _MiniClassBlock(
                        time: '08:15 – 09:45',
                        title: tr('Analiza matematyczna', 'Mathematical Analysis'),
                        room: tr('Sala 112', 'Room 112'),
                        badge: tr('Zmiana sali', 'Room change'),
                        badgeColor: ChrononColors.warning,
                      ),
                      _MiniClassBlock(
                        time: '10:15 – 11:45',
                        title: tr('Algorytmy i struktury danych', 'Algorithms & Data Structures'),
                        room: tr('Sala 304', 'Room 304'),
                      ),
                      _MiniClassBlock(
                        time: '12:15 – 13:45',
                        title: tr('Laboratorium systemów operacyjnych', 'Operating Systems Lab'),
                        room: 'Lab 2B',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 4,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF111114),
              borderRadius: BorderRadius.circular(ChrononRadius.md),
              border: Border.all(color: const Color(0xFF2A2A2E)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('Zmiana sali', 'Room change'),
                  style: ChrononTypography.caption.copyWith(
                    color: ChrononColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tr('Analiza matematyczna', 'Mathematical Analysis'),
                  style: TextStyle(
                    color: ChrononColors.textMain,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  tr('Przeniesiono z 204 → 112\nZmienił starosta • 08:12', 'Moved from 204 → 112\nUpdated by Starosta • 08:12'),
                  style: ChrononTypography.caption.copyWith(
                    color: ChrononColors.textMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MobileDayViewMock extends StatelessWidget {
  const _MobileDayViewMock();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF111114),
          borderRadius: BorderRadius.circular(ChrononRadius.md),
          border: Border.all(color: const Color(0xFF2A2A2E)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(
              tr('Dziś • wtorek', 'Today • Tuesday'),
              style: TextStyle(
                color: ChrononColors.textMain,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            _MiniClassBlock(
              time: '08:15 – 09:45',
              title: tr('Analiza matematyczna', 'Mathematical Analysis'),
              room: tr('Sala 112 (była 204)', 'Room 112 (was 204)'),
              badge: tr('Zmieniono', 'Updated'),
              badgeColor: ChrononColors.warning,
            ),
            _MiniClassBlock(
              time: '10:15 – 11:45',
              title: tr('Wykład z programowania', 'Programming Lecture'),
              room: tr('Aula A', 'Auditorium A'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassRepEditorMock extends StatelessWidget {
  const _ClassRepEditorMock();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF111114),
          borderRadius: BorderRadius.circular(ChrononRadius.md),
          border: Border.all(color: const Color(0xFF2A2A2E)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr('Edycja zajęć • Starosta', 'Edit class • Starosta'),
              style: TextStyle(
                color: ChrononColors.textMain,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1D),
                      borderRadius: BorderRadius.circular(ChrononRadius.sm),
                      border: Border.all(color: const Color(0xFF2A2A2E)),
                    ),
                    child: Text(
                      tr('Sala: 204 → 112', 'Room: 204 → 112'),
                      style: ChrononTypography.caption.copyWith(
                        color: ChrononColors.textMain,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: ChrononColors.alertSoft,
                    borderRadius: BorderRadius.circular(ChrononRadius.sm),
                    border: Border.all(color: ChrononColors.alert),
                  ),
                  child: Text(
                    tr('Odwołaj zajęcia', 'Cancel class'),
                    style: ChrononTypography.caption.copyWith(
                      color: ChrononColors.alert,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Icon(
                  Icons.notifications_active_rounded,
                  size: 16,
                  color: Color(0xFF60A5FA),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    tr('Wyślij powiadomienie do CS-2', 'Send push notification to CS-2'),
                    style: ChrononTypography.caption.copyWith(
                      color: ChrononColors.textMuted,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  width: 30,
                  height: 16,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    borderRadius: BorderRadius.circular(ChrononRadius.pill),
                  ),
                  alignment: Alignment.centerRight,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertsChangelogMock extends StatelessWidget {
  const _AlertsChangelogMock();

  static const TextStyle _muted = TextStyle(color: ChrononColors.textMuted);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ChrononTable(
        columns: [
          ChrononTableColumn(label: tr('Kiedy', 'When'), flex: 3),
          ChrononTableColumn(label: tr('Zmiana', 'Update'), flex: 8),
          ChrononTableColumn(label: tr('Grupa', 'Group'), flex: 2, hideOnCompact: true),
        ],
        rows: [
          [
            Text(tr('Dziś, 08:12', 'Today, 08:12'), style: _muted),
            Text(tr('Analiza matematyczna przeniesiona do sali 112 (była 204)', 'Mathematical Analysis moves to room 112 (was 204)')),
            Text('CS-2', style: _muted),
          ],
          [
            Text(tr('Wczoraj, 17:40', 'Yesterday, 17:40'), style: _muted),
            Text(tr('Piątkowe laboratorium z fizyki odwołane', 'Friday’s physics lab is cancelled')),
            Text('CS-2', style: _muted),
          ],
          [
            Text(tr('Pon., 09:05', 'Mon, 09:05'), style: _muted),
            Text(tr('Wykład z programowania o 10:15 zamiast 9:45', 'Programming lecture starts at 10:15 instead of 9:45')),
            Text('CS-1', style: _muted),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: active ? const Color(0x332563EB) : const Color(0xFF1A1A1D),
        borderRadius: BorderRadius.circular(ChrononRadius.pill),
        border: Border.all(
          color: active ? const Color(0xFF2563EB) : const Color(0xFF2A2A2E),
        ),
      ),
      child: Text(
        label,
        style: ChrononTypography.caption.copyWith(
          color: active ? const Color(0xFF93C5FD) : ChrononColors.textMuted,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _MiniClassBlock extends StatelessWidget {
  const _MiniClassBlock({
    required this.time,
    required this.title,
    required this.room,
    this.badge,
    this.badgeColor,
  });

  final String time;
  final String title;
  final String room;
  final String? badge;
  final Color? badgeColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1D),
        borderRadius: BorderRadius.circular(ChrononRadius.sm),
        border: Border.all(color: const Color(0xFF2A2A2E)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$time • $room',
                  style: ChrononTypography.caption.copyWith(
                    color: ChrononColors.textMuted,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  title,
                  style: const TextStyle(
                    color: ChrononColors.textMain,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (badge != null) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: (badgeColor ?? ChrononColors.cyanAccent).withValues(
                  alpha: 0.16,
                ),
                borderRadius: BorderRadius.circular(ChrononRadius.pill),
              ),
              child: Text(
                badge!,
                style: ChrononTypography.caption.copyWith(
                  color: badgeColor ?? ChrononColors.cyanBright,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
