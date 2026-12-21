import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';

/// The Chronon mark and wordmark. Pass [onTap] to make it a link.
class ChrononLogo extends StatelessWidget {
  const ChrononLogo({
    super.key,
    this.size = 36,
    this.showWordmark = true,
    this.onTap,
  });

  final double size;
  final bool showWordmark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.26);

    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: ChrononColors.brandGradient,
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: ChrononColors.glow,
            blurRadius: 14,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        Icons.calendar_month_rounded,
        color: ChrononColors.textMain,
        size: size * 0.55,
      ),
    );

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        if (showWordmark) ...[
          SizedBox(width: size * 0.3),
          Text(
            'Chronon',
            style: ChrononTypography.title.copyWith(
              fontSize: size * 0.6,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ],
    );

    return Semantics(
      label: 'Chronon',
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, borderRadius: radius, child: content),
    );
  }
}
