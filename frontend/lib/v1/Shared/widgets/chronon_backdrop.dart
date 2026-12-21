import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_colors.dart';

/// The ambient navy/cyan glow behind public pages, login and splash.
class ChrononBackdrop extends StatelessWidget {
  const ChrononBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: ChrononColors.ambientPrimary),
            ),
          ),
        ),
        const Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: ChrononColors.ambientSecondary,
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
