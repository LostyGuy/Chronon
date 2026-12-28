import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:chronon/v1/Shared/config/chronon_config.dart';
import 'package:chronon/v1/Shared/navigation/chronon_links.dart';
import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';
import 'package:chronon/v1/Shared/widgets/chronon_page.dart';

/// collab.chronon.com.pl: under construction, with the contact address in the
/// middle of the page.
class CollabPage extends StatelessWidget {
  const CollabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ChrononPage(
      site: ChrononSite.collab,
      centerBody: true,
      body: _UnderConstruction(),
    );
  }
}

class _UnderConstruction extends StatelessWidget {
  const _UnderConstruction();

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: ChrononConfig.contactEmail));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(tr('Skopiowano adres', 'Address copied'))));
  }

  @override
  Widget build(BuildContext context) {
    final compact = ChrononBreakpoints.isCompact(context);

    return Padding(
      padding: const EdgeInsets.all(ChrononSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: ChrononColors.warningSoft,
              borderRadius: BorderRadius.circular(ChrononRadius.lg),
            ),
            child: Icon(
              Icons.construction_rounded,
              size: 32,
              color: ChrononColors.warning,
              semanticLabel: tr('W budowie', 'Under construction'),
            ),
          ),
          const SizedBox(height: ChrononSpacing.lg),
          Text(
            tr('Portal współpracy jest w budowie', 'The collaboration portal is under construction'),
            textAlign: TextAlign.center,
            style: ChrononTypography.headlineFor(context),
          ),
          const SizedBox(height: ChrononSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ChrononLayout.readableMaxWidth,
            ),
            child: Text(
              tr('To miejsce dla uczelni i partnerów. Do czasu otwarcia napisz do nas.', 'This space is meant for universities and partners. Until it opens, write to us directly.'),
              textAlign: TextAlign.center,
              style: ChrononTypography.body,
            ),
          ),
          const SizedBox(height: ChrononSpacing.xl),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: InkWell(
                  onTap: () => ChrononLinks.mail(ChrononConfig.contactEmail),
                  borderRadius: BorderRadius.circular(ChrononRadius.sm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ChrononSpacing.sm,
                      vertical: ChrononSpacing.xs,
                    ),
                    child: Text(
                      ChrononConfig.contactEmail,
                      textAlign: TextAlign.center,
                      style: ChrononTypography.headline.copyWith(
                        fontSize: compact ? 20 : 30,
                        color: ChrononColors.cyanBright,
                        decoration: TextDecoration.underline,
                        decorationColor: ChrononColors.cyanLine,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: tr('Kopiuj adres', 'Copy address'),
                icon: const Icon(Icons.copy_rounded, size: 20),
                onPressed: () => _copy(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
