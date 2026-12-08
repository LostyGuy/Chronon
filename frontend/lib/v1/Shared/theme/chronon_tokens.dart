import 'package:flutter/widgets.dart';

/// Spacing scale (logical pixels).
class ChrononSpacing {
  ChrononSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 40;
  static const double xxl = 64;
  static const double xxxl = 96;
}

/// Corner radii. Three steps, so hierarchy is visible.
class ChrononRadius {
  ChrononRadius._();

  static const double sm = 6;
  static const double md = 10;
  static const double lg = 14;
  static const double pill = 999;
}

/// Width breakpoints shared by every responsive decision.
class ChrononBreakpoints {
  ChrononBreakpoints._();

  /// Below this: phone layout (bottom navigation, stacked content).
  static const double compact = 700;

  /// Below this: two-column layouts collapse to one.
  static const double medium = 1000;

  /// From this: the app navigation rail shows labels.
  static const double wide = 1280;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compact;

  static bool isNarrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width < medium;
}

/// Content widths.
class ChrononLayout {
  ChrononLayout._();

  static const double contentMaxWidth = 1200;
  static const double readableMaxWidth = 600;
  static const double appContentMaxWidth = 1100;
}
