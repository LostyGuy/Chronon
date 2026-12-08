import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';
import 'package:chronon/v1/Shared/widgets/chronon_button.dart';

enum ChrononNoticeTone { error, warning, info }

/// Inline message banner with an optional action ("Retry").
class ChrononNotice extends StatelessWidget {
  const ChrononNotice({
    super.key,
    required this.message,
    this.tone = ChrononNoticeTone.error,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final ChrononNoticeTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final (color, soft, icon) = switch (tone) {
      ChrononNoticeTone.error => (
          ChrononColors.alert,
          ChrononColors.alertSoft,
          Icons.error_outline_rounded,
        ),
      ChrononNoticeTone.warning => (
          ChrononColors.warning,
          ChrononColors.warningSoft,
          Icons.warning_amber_rounded,
        ),
      ChrononNoticeTone.info => (
          ChrononColors.cyanBright,
          ChrononColors.cyanSoft,
          Icons.info_outline_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: ChrononSpacing.md,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(ChrononRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: ChrononSpacing.sm + 2),
          Expanded(
            child: Text(
              message,
              style: ChrononTypography.label.copyWith(
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(width: ChrononSpacing.sm),
            ChrononButton(
              label: actionLabel!,
              variant: ChrononButtonVariant.ghost,
              dense: true,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
