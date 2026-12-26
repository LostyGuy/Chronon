import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/config/chronon_config.dart';
import 'package:chronon/v1/Shared/navigation/chronon_links.dart';
import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/widgets/chronon_button.dart';
import 'package:chronon/v1/Shared/widgets/chronon_logo.dart';

/// Top bar of the public sites (www. and collab.). Collapses into a menu on
/// phones. [current] marks the page the visitor is on.
class ChrononNavBar extends StatelessWidget {
  const ChrononNavBar({super.key, required this.current});

  final ChrononSite current;

  static const List<(ChrononSite, String)> _siteLinks = [
    (ChrononSite.www, 'Strona główna'),
    (ChrononSite.collab, 'Współpraca'),
  ];

  void _openSite(ChrononSite site) =>
      ChrononLinks.open(ChrononConfig.urlFor(site));

  @override
  Widget build(BuildContext context) {
    final compact = ChrononBreakpoints.isCompact(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? ChrononSpacing.md : ChrononSpacing.lg,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: ChrononColors.abyss.withValues(alpha: 0.88),
        border: const Border(
          bottom: BorderSide(color: ChrononColors.navyBorder),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ChrononLayout.contentMaxWidth,
          ),
          child: Row(
            children: [
              ChrononLogo(
                onTap: current == ChrononSite.www
                    ? null
                    : () => _openSite(ChrononSite.www),
              ),
              const Spacer(),
              if (compact)
                const _CompactMenu()
              else ...[
                for (final (site, label) in _siteLinks)
                  _NavLink(
                    label: label,
                    isCurrent: site == current,
                    onTap: () => _openSite(site),
                  ),
                _NavLink(
                  label: 'Kod źródłowy',
                  isCurrent: false,
                  onTap: () =>
                      ChrononLinks.open(ChrononConfig.repoUrl, newTab: true),
                ),
                const SizedBox(width: ChrononSpacing.md),
                _NavLink(
                  label: 'Zaloguj się',
                  isCurrent: false,
                  onTap: () => _openSite(ChrononSite.app),
                ),
                const SizedBox(width: ChrononSpacing.sm),
                ChrononButton(
                  label: 'Otwórz aplikację',
                  dense: true,
                  onPressed: () => _openSite(ChrononSite.app),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.isCurrent,
    required this.onTap,
  });

  final String label;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: isCurrent ? () {} : onTap,
      style: TextButton.styleFrom(
        foregroundColor:
            isCurrent ? ChrononColors.textMain : ChrononColors.textMuted,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

class _CompactMenu extends StatelessWidget {
  const _CompactMenu();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Menu',
      icon: const Icon(Icons.menu_rounded, color: ChrononColors.textMain),
      onSelected: (url) =>
          ChrononLinks.open(url, newTab: url == ChrononConfig.repoUrl),
      itemBuilder: (context) => [
        PopupMenuItem(value: ChrononConfig.wwwUrl, child: const Text('Home')),
        PopupMenuItem(
          value: ChrononConfig.collabUrl,
          child: const Text('Collaboration'),
        ),
        PopupMenuItem(
          value: ChrononConfig.repoUrl,
          child: const Text('Source code'),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: ChrononConfig.appUrl,
          child: const Text('Open app'),
        ),
      ],
    );
  }
}
