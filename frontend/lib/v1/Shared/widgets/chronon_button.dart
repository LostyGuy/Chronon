import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';

enum ChrononButtonVariant {
  /// Cyan fill. One per view.
  primary,

  /// Outlined on navy.
  secondary,

  /// Text only.
  ghost,
}

/// The only button used in the product. Styling comes from [ChrononTheme].
class ChrononButton extends StatelessWidget {
  const ChrononButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ChrononButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.dense = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final ChrononButtonVariant variant;
  final IconData? icon;

  /// Shows a spinner and ignores taps, without switching to the disabled look.
  final bool loading;

  /// Fill the available width.
  final bool expand;

  /// 40px tall instead of 48px (toolbars, navigation).
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final spinnerColor = variant == ChrononButtonVariant.primary
        ? ChrononColors.onAccent
        : ChrononColors.textMain;

    final text = Text(label, overflow: TextOverflow.ellipsis);

    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: spinnerColor,
            ),
          )
        else if (icon != null)
          Icon(icon, size: 18),
        if (loading || icon != null) const SizedBox(width: ChrononSpacing.sm),
        // Flexible needs a bounded width, which only [expand] guarantees.
        if (expand) Flexible(child: text) else text,
      ],
    );

    final VoidCallback? handler = loading ? () {} : onPressed;
    final style = dense
        ? const ButtonStyle(
            minimumSize: WidgetStatePropertyAll(Size(0, 40)),
          )
        : null;

    final button = switch (variant) {
      ChrononButtonVariant.primary =>
        FilledButton(onPressed: handler, style: style, child: child),
      ChrononButtonVariant.secondary =>
        OutlinedButton(onPressed: handler, style: style, child: child),
      ChrononButtonVariant.ghost =>
        TextButton(onPressed: handler, style: style, child: child),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
