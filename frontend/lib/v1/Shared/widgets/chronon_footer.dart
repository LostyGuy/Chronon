import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/config/chronon_config.dart';
import 'package:chronon/v1/Shared/navigation/chronon_links.dart';
import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';
import 'package:chronon/v1/Shared/widgets/chronon_logo.dart';

/// THE footer. Used by www. and collab.; edit this file and both change.
class ChrononFooter extends StatelessWidget {
  const ChrononFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final stacked = ChrononBreakpoints.isCompact(context);

    final brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ChrononLogo(size: 32),
        const SizedBox(height: ChrononSpacing.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            tr('Jeden aktualny plan dla każdej grupy, prowadzony przez jej organizatorów.', 'One live timetable for every university group, kept up to date by the people who run it.'),
            style: ChrononTypography.caption.copyWith(
              color: ChrononColors.textMuted,
            ),
          ),
        ),
      ],
    );

    final pages = _FooterColumn(
      title: 'Chronon',
      links: [
        _FooterLink(
          label: tr('Strona główna', 'Home'),
          onTap: () => ChrononLinks.open(ChrononConfig.wwwUrl),
        ),
        _FooterLink(
          label: tr('Współpraca', 'Collaboration'),
          onTap: () => ChrononLinks.open(ChrononConfig.collabUrl),
        ),
        _FooterLink(
          label: tr('Otwórz aplikację', 'Open the app'),
          onTap: () => ChrononLinks.open(ChrononConfig.appUrl),
        ),
        _FooterLink(
          label: tr('Kod źródłowy', 'Source code'),
          onTap: () => ChrononLinks.open(ChrononConfig.repoUrl, newTab: true),
        ),
      ],
    );

    final contact = _FooterColumn(
      title: tr('Kontakt', 'Contact'),
      links: [
        _FooterLink(
          label: ChrononConfig.contactEmail,
          onTap: () => ChrononLinks.mail(ChrononConfig.contactEmail),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: stacked ? ChrononSpacing.md : ChrononSpacing.lg,
        vertical: ChrononSpacing.xl,
      ),
      decoration: const BoxDecoration(
        color: ChrononColors.abyss,
        border: Border(top: BorderSide(color: ChrononColors.navyBorder)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ChrononLayout.contentMaxWidth,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (stacked)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    brand,
                    const SizedBox(height: ChrononSpacing.lg),
                    pages,
                    const SizedBox(height: ChrononSpacing.lg),
                    contact,
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: brand),
                    Expanded(flex: 2, child: pages),
                    Expanded(flex: 2, child: contact),
                  ],
                ),
              const SizedBox(height: ChrononSpacing.xl),
              const Divider(),
              const SizedBox(height: ChrononSpacing.md),
              const Text(ChrononConfig.copyright, style: ChrononTypography.caption),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({required this.title, required this.links});

  final String title;
  final List<Widget> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: ChrononTypography.label),
        const SizedBox(height: ChrononSpacing.sm),
        ...links,
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: ChrononColors.textMuted,
        padding: const EdgeInsets.symmetric(vertical: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        alignment: Alignment.centerLeft,
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );
  }
}
