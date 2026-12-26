import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';

/// The one [ThemeData] for every site. Built only from tokens.
class ChrononTheme {
  ChrononTheme._();

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: ChrononColors.cyanAccent,
      onPrimary: ChrononColors.onAccent,
      secondary: ChrononColors.cobalt,
      onSecondary: ChrononColors.textMain,
      error: ChrononColors.alert,
      onError: ChrononColors.abyss,
      surface: ChrononColors.navySurface,
      onSurface: ChrononColors.textMain,
      onSurfaceVariant: ChrononColors.textMuted,
      outline: ChrononColors.navyBorder,
      outlineVariant: ChrononColors.navyBorder,
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(ChrononRadius.md),
    );
    const buttonPadding = WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 20),
    );
    const buttonHeight = WidgetStatePropertyAll(Size(0, 48));

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(ChrononRadius.md),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: ChrononColors.abyss,
      canvasColor: ChrononColors.abyss,
      fontFamily: ChrononTypography.fontFamily,
      fontFamilyFallback: ChrononTypography.fontFamilyFallback,
      textTheme: ChrononTypography.textTheme,

      dividerTheme: const DividerThemeData(
        color: ChrononColors.navyBorder,
        thickness: 1,
        space: 1,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: ChrononColors.abyss,
        foregroundColor: ChrononColors.textMain,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),

      // Primary: cyan fill, dark text.
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: buttonHeight,
          padding: buttonPadding,
          shape: WidgetStatePropertyAll(shape),
          textStyle: const WidgetStatePropertyAll(ChrononTypography.label),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return ChrononColors.navyBorder;
            }
            if (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused)) {
              return ChrononColors.cyanBright;
            }
            return ChrononColors.cyanAccent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.disabled)
                ? ChrononColors.textDim
                : ChrononColors.onAccent;
          }),
        ),
      ),

      // Secondary: outlined on navy.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: buttonHeight,
          padding: buttonPadding,
          shape: WidgetStatePropertyAll(shape),
          textStyle: const WidgetStatePropertyAll(ChrononTypography.label),
          foregroundColor: const WidgetStatePropertyAll(ChrononColors.textMain),
          backgroundColor: const WidgetStatePropertyAll(
            ChrononColors.navySurface,
          ),
          side: WidgetStateProperty.resolveWith((states) {
            final active = states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused);
            return BorderSide(
              color: active ? ChrononColors.cyanLine : ChrononColors.navyBorder,
            );
          }),
        ),
      ),

      // Ghost: text only.
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          shape: WidgetStatePropertyAll(shape),
          textStyle: const WidgetStatePropertyAll(ChrononTypography.label),
          foregroundColor: const WidgetStatePropertyAll(
            ChrononColors.cyanBright,
          ),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: const WidgetStatePropertyAll(
            ChrononColors.textMuted,
          ),
          shape: WidgetStatePropertyAll(shape),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ChrononColors.abyss,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: ChrononSpacing.md,
          vertical: 14,
        ),
        labelStyle: const TextStyle(color: ChrononColors.textMuted),
        floatingLabelStyle: const TextStyle(color: ChrononColors.cyanBright),
        hintStyle: const TextStyle(color: ChrononColors.textDim),
        errorStyle: const TextStyle(color: ChrononColors.alert),
        border: inputBorder(ChrononColors.navyBorder),
        enabledBorder: inputBorder(ChrononColors.navyBorder),
        focusedBorder: inputBorder(ChrononColors.cyanAccent, 2),
        errorBorder: inputBorder(ChrononColors.alert),
        focusedErrorBorder: inputBorder(ChrononColors.alert, 2),
      ),

      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: ChrononColors.abyss,
        indicatorColor: ChrononColors.cyanSoft,
        selectedIconTheme: const IconThemeData(color: ChrononColors.cyanBright),
        unselectedIconTheme: const IconThemeData(color: ChrononColors.textMuted),
        selectedLabelTextStyle: ChrononTypography.label.copyWith(
          color: ChrononColors.cyanBright,
        ),
        unselectedLabelTextStyle: ChrononTypography.label.copyWith(
          color: ChrononColors.textMuted,
          fontWeight: FontWeight.w500,
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ChrononColors.navySurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: ChrononColors.cyanSoft,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return ChrononTypography.caption.copyWith(
            fontWeight: FontWeight.w600,
            color:
                selected ? ChrononColors.cyanBright : ChrononColors.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color:
                selected ? ChrononColors.cyanBright : ChrononColors.textMuted,
          );
        }),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: ChrononColors.navySurface,
        surfaceTintColor: Colors.transparent,
        textStyle: ChrononTypography.label,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ChrononRadius.md),
          side: const BorderSide(color: ChrononColors.navyBorder),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ChrononColors.navyRaised,
        contentTextStyle: ChrononTypography.label,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ChrononRadius.md),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: ChrononColors.abyss,
        selectedColor: ChrononColors.cyanSoft,
        showCheckmark: false,
        labelStyle: ChrononTypography.label,
        shape: shape,
        side: WidgetStateBorderSide.resolveWith((states) => BorderSide(
              color: states.contains(WidgetState.selected)
                  ? ChrononColors.cyanAccent
                  : ChrononColors.navyBorder,
            )),
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(shape),
          side: const WidgetStatePropertyAll(
            BorderSide(color: ChrononColors.navyBorder),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? ChrononColors.navyRaised
                  : ChrononColors.abyss),
          foregroundColor:
              const WidgetStatePropertyAll(ChrononColors.textMain),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: ChrononColors.cardBg,
        surfaceTintColor: Colors.transparent,
        shape: shape,
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: ChrononColors.cyanAccent,
        foregroundColor: ChrononColors.onAccent,
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: ChrononColors.cyanAccent,
        linearTrackColor: ChrononColors.navyBorder,
      ),

      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: ChrononColors.cyanBright,
        selectionColor: ChrononColors.cyanLine,
      ),
    );
  }
}
