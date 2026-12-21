import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';

/// Title block at the top of every tab.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ChrononSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ChrononTypography.pageTitle),
                if (subtitle != null) ...[
                  const SizedBox(height: ChrononSpacing.xs),
                  Text(subtitle!, style: ChrononTypography.body),
                ],
              ],
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(width: ChrononSpacing.md),
            ...actions,
          ],
        ],
      ),
    );
  }
}
