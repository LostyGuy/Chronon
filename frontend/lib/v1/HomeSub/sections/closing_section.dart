import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/config/chronon_config.dart';
import 'package:chronon/v1/Shared/navigation/chronon_links.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';
import 'package:chronon/v1/Shared/widgets/chronon_button.dart';
import 'package:chronon/v1/Shared/widgets/chronon_card.dart';
import 'package:chronon/v1/Shared/widgets/chronon_section.dart';

/// Last call to action: open the app, read the code, or write to us.
class ClosingSection extends StatelessWidget {
  const ClosingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ChrononSection(
      maxWidth: 860,
      child: ChrononCard(
        padding: const EdgeInsets.all(ChrononSpacing.xl),
        child: Column(
          children: [
            Text(
              tr('Chronon jest otwartoźródłowy i w wersji beta.', 'Chronon is open-source and in beta.'),
              textAlign: TextAlign.center,
              style: ChrononTypography.headlineFor(context),
            ),
            const SizedBox(height: ChrononSpacing.md),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Text(
                tr('Wypróbuj aplikację, przejrzyj kod lub napisz do nas o wdrożeniu na Twoim wydziale.', 'Try the app, read the code, or write to us about bringing it to your faculty.'),
                textAlign: TextAlign.center,
                style: ChrononTypography.body,
              ),
            ),
            const SizedBox(height: ChrononSpacing.lg),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: ChrononSpacing.md,
              runSpacing: ChrononSpacing.md,
              children: [
                ChrononButton(
                  label: tr('Otwórz Chronon', 'Open Chronon'),
                  onPressed: () => ChrononLinks.open(ChrononConfig.appUrl),
                ),
                ChrononButton(
                  label: tr('Zobacz kod', 'View the source'),
                  variant: ChrononButtonVariant.secondary,
                  onPressed: () =>
                      ChrononLinks.open(ChrononConfig.repoUrl, newTab: true),
                ),
              ],
            ),
            const SizedBox(height: ChrononSpacing.md),
            ChrononButton(
              label: ChrononConfig.contactEmail,
              variant: ChrononButtonVariant.ghost,
              onPressed: () => ChrononLinks.mail(ChrononConfig.contactEmail),
            ),
          ],
        ),
      ),
    );
  }
}
