import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';
import 'package:chronon/v1/Shared/widgets/chronon_card.dart';
import 'package:chronon/v1/AppSub/shell/app_page_header.dart';
import 'package:chronon/v1/AppSub/shell/app_tab.dart';

/// Stand-in for tabs that are not built yet. Replace the case in `AppShell`
/// with the real page when it exists.
class PlaceholderTabPage extends StatelessWidget {
  const PlaceholderTabPage({
    super.key,
    required this.tab,
    required this.description,
  });

  final AppTab tab;
  final String description;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        AppPageHeader(title: tab.label),
        ChrononCard(
          padding: const EdgeInsets.all(ChrononSpacing.xl),
          child: Column(
            children: [
              Icon(tab.icon, size: 36, color: ChrononColors.textDim),
              const SizedBox(height: ChrononSpacing.md),
              Text(
                tr('Wkrótce', 'Coming soon'),
                style: ChrononTypography.title,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: ChrononSpacing.xs),
              Text(
                description,
                style: ChrononTypography.body,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
