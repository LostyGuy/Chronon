import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';

/// Centred, width-limited block with the standard page gutters. Every
/// section of a public page is wrapped in one, so margins change in one place.
class ChrononSection extends StatelessWidget {
  const ChrononSection({
    super.key,
    required this.child,
    this.maxWidth = ChrononLayout.contentMaxWidth,
    this.verticalPadding,
  });

  final Widget child;
  final double maxWidth;
  final double? verticalPadding;

  @override
  Widget build(BuildContext context) {
    final compact = ChrononBreakpoints.isCompact(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? ChrononSpacing.md : ChrononSpacing.lg,
        vertical: verticalPadding ??
            (compact ? ChrononSpacing.xl : ChrononSpacing.xxl),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}
