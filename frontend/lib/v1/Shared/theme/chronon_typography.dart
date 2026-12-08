import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';

/// The type scale. Change the family here and the whole product follows.
///
/// To ship a bundled typeface, declare it under `flutter: fonts:` in
/// pubspec.yaml and put its name in [fontFamily].
class ChrononTypography {
  ChrononTypography._();

  static const String fontFamily = 'Segoe UI';
  static const List<String> fontFamilyFallback = [
    'Inter',
    'SF Pro Text',
    'Roboto',
    'Helvetica Neue',
    'Arial',
  ];

  static const TextStyle display = TextStyle(
    fontSize: 60,
    height: 1.04,
    fontWeight: FontWeight.w800,
    letterSpacing: -2,
    color: ChrononColors.textMain,
  );
  static const TextStyle displayCompact = TextStyle(
    fontSize: 38,
    height: 1.08,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.2,
    color: ChrononColors.textMain,
  );

  static const TextStyle headline = TextStyle(
    fontSize: 34,
    height: 1.15,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    color: ChrononColors.textMain,
  );
  static const TextStyle headlineCompact = TextStyle(
    fontSize: 26,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: ChrononColors.textMain,
  );

  /// In-app page titles ("Updates", "Groups", ...).
  static const TextStyle pageTitle = TextStyle(
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    color: ChrononColors.textMain,
  );

  static const TextStyle title = TextStyle(
    fontSize: 20,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: ChrononColors.textMain,
  );

  static const TextStyle body = TextStyle(
    fontSize: 16,
    height: 1.6,
    fontWeight: FontWeight.w400,
    color: ChrononColors.textMuted,
  );
  static const TextStyle bodyStrong = TextStyle(
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w600,
    color: ChrononColors.textMain,
  );

  static const TextStyle label = TextStyle(
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: ChrononColors.textMain,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: ChrononColors.textDim,
  );

  // ── Responsive helpers ───────────────────────────────────────────────────
  static TextStyle displayFor(BuildContext context) =>
      ChrononBreakpoints.isCompact(context) ? displayCompact : display;

  static TextStyle headlineFor(BuildContext context) =>
      ChrononBreakpoints.isCompact(context) ? headlineCompact : headline;

  /// Material text theme built from the scale above.
  static const TextTheme textTheme = TextTheme(
    displayLarge: display,
    displayMedium: displayCompact,
    headlineLarge: headline,
    headlineMedium: headlineCompact,
    headlineSmall: pageTitle,
    titleLarge: title,
    titleMedium: bodyStrong,
    titleSmall: label,
    bodyLarge: body,
    bodyMedium: body,
    bodySmall: caption,
    labelLarge: label,
    labelMedium: label,
    labelSmall: caption,
  );
}
