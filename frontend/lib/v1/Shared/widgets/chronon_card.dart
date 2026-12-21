import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';

/// The standard elevated surface. [highlighted] marks the one card in a view
/// that carries the product's point of view.
class ChrononCard extends StatelessWidget {
  const ChrononCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(ChrononSpacing.lg),
    this.highlighted = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: ChrononColors.cardBg,
        borderRadius: BorderRadius.circular(ChrononRadius.lg),
        border: Border.all(
          color: highlighted ? ChrononColors.cyanLine : ChrononColors.navyBorder,
        ),
      ),
      child: child,
    );
  }
}
